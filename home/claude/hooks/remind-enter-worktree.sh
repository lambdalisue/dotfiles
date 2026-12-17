#!/bin/bash
# PostToolUse hook: after `jj workspace add` succeeds, tell the agent to enter
# the new workspace with EnterWorktree before running anything in it.
#
# The Bash sandbox keeps <repo>/.git/worktrees read-only except for the
# worktree this session entered through EnterWorktree. A colocated jj
# workspace keeps its Git index there, so every jj command that touches the
# working copy (describe, new, st) fails on index.lock until the session has
# entered it. A plain `cd` into the directory does not count.

set -euo pipefail

input=$(cat)

if ! command -v jq &>/dev/null; then
    exit 0
fi

tool_name=$(echo "$input" | jq -r '.tool_name // ""')
command=$(echo "$input" | jq -r '.tool_input.command // ""')
cwd=$(echo "$input" | jq -r '.cwd // ""')

if [[ "$tool_name" != "Bash" ]] || [[ -z "$command" ]]; then
    exit 0
fi

CMD="$command" CWD="${cwd:-$PWD}" exec perl -e '
    use strict;
    use warnings;
    use File::Spec;

    my $c = $ENV{CMD};
    my $dir = $ENV{CWD};
    my @found;

    my (@seg, $cur, $q);
    $cur = ""; $q = "";
    my @ch = split //, $c;
    for (my $i = 0; $i < @ch; $i++) {
        my $ch = $ch[$i];
        if ($q ne "") {
            $cur .= $ch;
            if ($ch eq "\\" && $q eq chr(34)) { $cur .= ($ch[++$i] // ""); next; }
            $q = "" if $ch eq $q;
            next;
        }
        if ($ch eq chr(39) || $ch eq chr(34)) { $q = $ch; $cur .= $ch; next; }
        if ($ch eq "#" && ($cur eq "" || $cur =~ /\s$/)) {
            $i++ while $i + 1 < @ch && $ch[$i + 1] ne "\n";
            next;
        }
        if ($ch =~ /[|&;()\n`]/) { push @seg, $cur; $cur = ""; next; }
        $cur .= $ch;
    }
    push @seg, $cur;

    sub words {
        my $s = shift;
        my @w;
        while ($s =~ /\G\s*((?:\x27[^\x27]*\x27|"(?:\\.|[^"\\])*"|[^\s\x27"]+)+)/gc) {
            my $w = $1;
            $w =~ s/\x27([^\x27]*)\x27/$1/g;
            $w =~ s/"((?:\\.|[^"\\])*)"/$1/g;
            push @w, $w;
        }
        return @w;
    }

    for my $seg (@seg) {
        my @w = words($seg);
        shift @w while @w && $w[0] =~ /^(?:do|then|else)$/;
        shift @w while @w && $w[0] =~ /^\w+=/;
        shift @w while @w && $w[0] =~ /^(?:sudo|env|time|nice|nohup|command|builtin|exec)$/;
        next unless @w;

        if ($w[0] eq "cd" && @w >= 2) {
            $dir = File::Spec->rel2abs($w[1], $dir);
            next;
        }
        next unless $w[0] eq "jj";

        my @j = @w[1 .. $#w];
        my $repo = $dir;
        while (@j && $j[0] =~ /^-/) {
            my $o = shift @j;
            if ($o =~ /^(?:-R|--repository)$/) { $repo = File::Spec->rel2abs(shift(@j) // "", $dir); }
            elsif ($o =~ /^(?:--at-op|--at-operation|--config|--config-file|--color)$/) { shift @j; }
        }
        next unless @j >= 2 && $j[0] eq "workspace" && $j[1] eq "add";
        splice @j, 0, 2;

        my $path;
        while (@j) {
            my $a = shift @j;
            if ($a =~ /^(?:--name|-r|--revision|-m|--message|--sparse-patterns)$/) { shift @j; next; }
            next if $a =~ /^-/;
            $path = $a;
        }
        next unless defined $path;
        # jj resolves the destination against the process cwd, not -R.
        push @found, File::Spec->canonpath(File::Spec->rel2abs($path, $dir));
    }

    exit 0 unless @found;

    my $msg = join "", map {
        "A jj workspace was just added at $_. Before running anything in it, " .
        "enter it with EnterWorktree (path: \"$_\"); load the tool first with " .
        "ToolSearch \"select:EnterWorktree\" if it is deferred. Until the session " .
        "has entered it, the sandbox keeps its Git index under .git/worktrees " .
        "read-only and jj describe / new / st fail on index.lock. A cd into the " .
        "directory does not count.\n"
    } @found;
    $msg =~ s/\\/\\\\/g; $msg =~ s/"/\\"/g; $msg =~ s/\n/\\n/g;
    print "{\"hookSpecificOutput\":{\"hookEventName\":\"PostToolUse\",\"additionalContext\":\"$msg\"}}\n";
    exit 0;
'
