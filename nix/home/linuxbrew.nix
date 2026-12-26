# Homebrew formulae on Linux, applied with `brew bundle` on every activation —
# the Linux counterpart of nix/darwin/homebrew.nix.
#
# Homebrew itself is installed by hand: its installer needs sudo to create
# /home/linuxbrew, which home-manager (unprivileged) cannot do. Until it is
# there, activation only prints the install command.
{
  lib,
  pkgs,
  ...
}:
let
  prefix = "/home/linuxbrew/.linuxbrew";

  taps = [
    "akasha-app/tap"
  ];

  brews = [
    # Pulls in akasha-cortex, akasha-archive and akasha-gate.
    "akasha-app/tap/akasha"
    # Not nixpkgs: Homebrew ships new releases well before nixpkgs-unstable.
    "neovim"
  ];

  # The whole tap is trusted, not just the formula: Homebrew refuses to load a
  # dependency from an untrusted tap.
  brewfile = pkgs.writeText "Brewfile" (
    lib.concatMapStrings (name: ''
      tap "${name}", trusted: true
    '') taps
    + lib.concatMapStrings (name: ''
      brew "${name}"
    '') brews
  );
in
{
  home.activation.linuxbrewBundle = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x ${prefix}/bin/brew ]; then
      # Activation's PATH holds only a few Nix tools; brew needs the distro's
      # git and curl.
      run env PATH="${prefix}/bin:/usr/bin:/bin:$PATH" \
        ${prefix}/bin/brew bundle install --file=${brewfile} --verbose
    else
      warnEcho "Homebrew is not installed; skipping: ${lib.concatStringsSep " " brews}"
      warnEcho 'Install it with: /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    fi
  '';
}
