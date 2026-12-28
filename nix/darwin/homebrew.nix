{ ... }:
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      # NOTE: Change to "zap" once Nix-managed packages are confirmed working.
      # "none" is safest for first activation; switch to "zap" after verifying
      # that all Nix-managed packages are working correctly. Two things to check
      # first: "zap" makes nix-darwin pass `--cleanup --zap`, which Homebrew
      # rejects without `--force`/`--force-cleanup`/`$HOMEBREW_ASK`, and once
      # forced the cleanup rewrites trust.json from the Brewfile — which carries
      # no `trusted:` entries, so it empties the store until home-manager
      # re-seeds it (see nix/home/homebrew-trust.nix).
      cleanup = "none";
      upgrade = true;
      # Stream each formula/cask's install output (download progress,
      # "Installing ..." lines) during activation. Without this `brew bundle`
      # only prints a terse summary, hiding per-app progress on long installs.
      extraFlags = [ "--verbose" ];
    };

    # Shared with nix/home/homebrew-trust.nix so every tapped source is also
    # trusted; see nix/homebrew-taps.nix for why each tap is needed.
    taps = import ../homebrew-taps.nix;

    # Formulae that are macOS-specific or not available in nixpkgs
    brews = [
      # Pulls in akasha-cortex, akasha-archive and akasha-gate. Linux takes it
      # from Homebrew too (nix/home/linuxbrew.nix).
      "akasha-app/tap/akasha"
      "ccusage"
      # Fully qualified: cclens lives in lambdalisue/tap, not homebrew/core.
      "lambdalisue/tap/cclens"
      # Not the vitro flake: its Cargo.toml carries a 0.0.0 placeholder that
      # only the release workflow stamps from the tag, so a flake build reports
      # `vitro 0.0.0`. The tap ships the stamped release binaries and pulls in
      # the QEMU that vitro finds on PATH.
      "lambdalisue/tap/vitro"
      # vitro delegates macOS guests to lume; the formula only pulls in QEMU.
      "lume"
      # Kept on Homebrew (not Nix) for the g-prefixed GNU tools (gtimeout, etc.)
      # that scripts on this machine rely on; nixpkgs' coreutils ships unprefixed.
      "coreutils"
      # Fully qualified so Homebrew resolves it from k1low/tap (see taps). The
      # bare name works while that tap is present, but qualifying it documents
      # the source and avoids clashing with other git-wt taps.
      "k1low/tap/git-wt"
      # Not nixpkgs: Homebrew ships new releases well before nixpkgs-unstable.
      # Linux takes it from Homebrew too (nix/home/linuxbrew.nix).
      "neovim"
    ];

    casks = [
      # Fully qualified: adroit lives in adroit-app/tap, not homebrew/cask.
      "adroit-app/tap/adroit"
      # Fully qualified: arto lives in arto-app/tap, not homebrew/cask.
      "arto-app/tap/arto"
      "brave-browser"
      # Fully qualified: calendrop lives in calendrop-app/tap, not homebrew/cask.
      "calendrop-app/tap/calendrop"
      # Fully qualified: cattery lives in lambdalisue/tap, not homebrew/cask.
      "lambdalisue/tap/cattery"
      "chatgpt"
      "claude"
      "claude-code@latest"
      "cleanshot"
      "discord"
      "floe"
      "google-chrome"
      "gpg-suite"
      # Fully qualified: kanaemi lives in kanaemi-app/tap, not homebrew/cask.
      "kanaemi-app/tap/kanaemi"
      "monitorcontrol"
      "neovide-app"
      "obsidian"
      "ollama-app"
      "omlx"
      # Fully qualified: paneleter lives in lambdalisue/tap, not homebrew/cask.
      "lambdalisue/tap/paneleter"
      # Parallels is intentionally NOT declared here: its cask postflight runs
      # `sudo inittool init`, which needs interactive authentication. During
      # nix-darwin activation `brew bundle` runs non-interactively with no tty
      # (and Touch ID cannot reach that nested context), so the install aborts
      # with "a terminal is required to read the password". Install it by hand
      # instead: `brew install --cask parallels`.
      # Slack is intentionally NOT declared here: the MDM agent (Iru) installs
      # it as a root-owned bundle, which Homebrew cannot manage alongside it.
      "spotify"
      "steermouse"
      "thaw"
    ];

    # Mac App Store apps, installed through `mas` (nix-darwin adds the `mas`
    # formula itself). `mas` can only install apps already in this Apple
    # Account's purchase history, so a new app must be "bought" once by hand.
    # Calendars has no cask at all; Spark's cask (readdle-spark) is the direct
    # download build, a different app from the App Store one installed here.
    # Xcode is here rather than relying on the Command Line Tools: from the
    # macOS 27 SDK, SwiftUI's @State needs the SwiftUIMacros plugin, which only
    # Xcode ships.
    masApps = {
      "Calendars" = 608834326;
      "Pixelmator Pro" = 1289583905;
      "Spark Desktop" = 6445813049;
      "Xcode" = 497799835;
    };
  };
}
