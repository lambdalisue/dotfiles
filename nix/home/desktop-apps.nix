{
  config,
  lib,
  pkgs,
  desktopApps,
  ...
}:
let
  inherit (desktopApps)
    cattery
    arto
    adroit
    kanaemi
    ;
  inherit (pkgs.stdenv.hostPlatform) system;
  packageOf = app: app.packages.${system}.default;
  # Cattery dlopens libfontconfig, which its wrapper leaves off
  # LD_LIBRARY_PATH, so it exits at startup. Wrapping the built package
  # instead of overriding it keeps the Cachix build usable. fontconfig comes
  # from Cattery's own nixpkgs so it links against the same glibc.
  catteryWithFontconfig = pkgs.symlinkJoin {
    name = "cattery-with-fontconfig";
    paths = [ (packageOf cattery) ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    meta.mainProgram = "cattery";
    postBuild = ''
      wrapProgram "$out/bin/cattery" \
        --prefix LD_LIBRARY_PATH : "${
          pkgs.lib.makeLibraryPath [ cattery.inputs.nixpkgs.legacyPackages.${system}.fontconfig ]
        }"
    '';
  };
  packages = {
    cattery = catteryWithFontconfig;
    arto = packageOf arto;
    adroit = packageOf adroit;
    kanaemi = packageOf kanaemi;
  };
  # None of the packages ships a .desktop file, so the launcher would not
  # list them; the icons come from each app's source tree.
  desktopItems = {
    cattery = {
      desktopName = "Cattery";
      genericName = "Terminal";
      exec = pkgs.lib.getExe packages.cattery;
      icon = "${cattery}/assets/logo/cattery-icon-dark-512.png";
      categories = [
        "System"
        "TerminalEmulator"
      ];
    };
    arto = {
      desktopName = "Arto";
      genericName = "Markdown Reader";
      exec = "${pkgs.lib.getExe packages.arto} %F";
      icon = "${arto}/crates/arto/assets/Arto.png";
      categories = [
        "Office"
        "Viewer"
      ];
      mimeTypes = [ "text/markdown" ];
    };
    adroit = {
      desktopName = "Adroit";
      genericName = "Agent Workspace";
      exec = pkgs.lib.getExe packages.adroit;
      icon = "${adroit}/assets/logo/adroit-icon.svg";
      categories = [ "Development" ];
    };
  };
in
{
  home.packages = builtins.attrValues packages;

  # IBus does not search user component directories by default. Put ours first
  # so a previously installed /usr/share component cannot select an older build.
  systemd.user.sessionVariables.IBUS_COMPONENT_PATH = "${config.xdg.dataHome}/ibus/component:/usr/share/ibus/component";

  # A pre-existing registry cache otherwise keeps the manually installed engine.
  home.activation.kanaemiIBusCache = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ -x /usr/bin/ibus ]; then
      run env IBUS_COMPONENT_PATH=${lib.escapeShellArg config.systemd.user.sessionVariables.IBUS_COMPONENT_PATH} \
        /usr/bin/ibus write-cache
    fi
  '';

  # Placed in XDG_DATA_HOME rather than the profile (xdg.desktopEntries): GNOME
  # always reads ~/.local/share/applications, whereas the profile's share/ is
  # on its XDG_DATA_DIRS only once the systemd user manager restarts, which a
  # logout does not guarantee.
  xdg.dataFile = {
    "ibus/component/kanaemi.xml".source = "${packages.kanaemi}/share/ibus/component/kanaemi.xml";
    "applications/kanaemi-settings.desktop".source =
      "${packages.kanaemi}/share/applications/kanaemi-settings.desktop";
  }
  // pkgs.lib.mapAttrs' (
    name: item:
    pkgs.lib.nameValuePair "applications/${name}.desktop" {
      source = "${pkgs.makeDesktopItem ({ inherit name; } // item)}/share/applications/${name}.desktop";
    }
  ) desktopItems;
}
