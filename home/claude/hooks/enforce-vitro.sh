#!/bin/bash
# PreToolUse hook: refuse a sandboxed Bash call that starts a vitro VM.
#
# sandbox.excludedCommands lists `vitro *`, but it only takes a call out of the
# sandbox when the whole call is that one command. With a `cd`, a pipe, a
# redirect, `;` or `&&` around it, the call stays sandboxed, qemu starts inside
# the sandbox, and the guest has no DNS: apt fails with "Could not resolve
# 'deb.debian.org'" and nothing can be installed in the VM.

set -euo pipefail

input=$(cat)

if ! command -v jq &>/dev/null; then
    exit 0
fi

tool_name=$(echo "$input" | jq -r '.tool_name // ""')
command=$(echo "$input" | jq -r '.tool_input.command // ""')
sandbox_off=$(echo "$input" | jq -r '.tool_input.dangerouslyDisableSandbox // false')

if [[ "$tool_name" != "Bash" ]] || [[ -z "$command" ]] || [[ "$sandbox_off" == "true" ]]; then
    exit 0
fi

CMD="$command" exec perl -e '
    use strict;
    use warnings;

    my $c = $ENV{CMD};

    # Unquoted text split at shell operators; a redirect marks the call too.
    my (@seg, $cur, $q, $redirect);
    $cur = ""; $q = ""; $redirect = 0;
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
        $redirect = 1 if $ch =~ /[<>]/;
        if ($ch =~ /[|&;()\n`]/) { push @seg, $cur; $cur = ""; next; }
        $cur .= $ch;
    }
    push @seg, $cur;
    @seg = grep { /\S/ } @seg;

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

    # The subcommands that start qemu; the rest talk to a VM already running.
    my %starts = map { $_ => 1 } qw(run test build restart setup);

    my $starting;
    for my $seg (@seg) {
        my @w = words($seg);
        shift @w while @w && $w[0] =~ /^(?:do|then|else)$/;
        shift @w while @w && $w[0] =~ /^\w+=/;
        shift @w while @w && $w[0] =~ /^(?:sudo|env|time|nice|nohup|command|builtin|exec|timeout|gtimeout)$/;
        shift @w while @w && $w[0] =~ /^\d+[smhd]?$/;
        next unless @w && $w[0] =~ m{(?:^|/)vitro$};
        my @v = @w[1 .. $#w];
        shift @v while @v && $v[0] =~ /^-/;
        if (@v && $starts{$v[0]}) { $starting = $v[0]; last; }
    }
    exit 0 unless defined $starting;

    my @first = words($seg[0]);
    exit 0 if @seg == 1 && !$redirect && @first && $first[0] eq "vitro";

    print STDERR "❌ `vitro $starting` starts a VM, and this call would start it inside the Bash sandbox.\n\n";
    print STDERR "sandbox.excludedCommands only takes a call out of the sandbox when the whole\n";
    print STDERR "call is one bare `vitro …` command. With a cd, pipe, redirect, `;` or `&&`\n";
    print STDERR "around it, qemu runs sandboxed and the guest cannot resolve any host\n";
    print STDERR "(apt: \"Could not resolve deb.debian.org\").\n\n";
    print STDERR "Run `vitro $starting …` alone in its own Bash call (cd in an earlier call; read\n";
    print STDERR "its output as it comes), or set dangerouslyDisableSandbox: true on this call.\n";
    exit 2;
'
