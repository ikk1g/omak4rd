{
  description = "Quickshell with QtMultimedia, and the omak4rd command";

  # Nixpkgs' quickshell is built without Qt Multimedia, so `import
  # QtMultimedia` (used for video wallpapers) fails to load. This wraps the
  # same quickshell package with the QtMultimedia QML module and media
  # plugins on its search paths.
  #
  # The nixpkgs input follows the registry entry dcli installs from, and
  # both quickshell and QtMultimedia come from this one evaluation, so their
  # Qt versions always match.
  inputs.nixpkgs.url = "nixpkgs";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      qtmultimedia = pkgs.qt6.qtmultimedia;
      quickshell = pkgs.symlinkJoin {
        name = "quickshell";
        paths = [ pkgs.quickshell ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/quickshell \
            --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qtmultimedia}/lib/qt-6/qml" \
            --prefix QT_PLUGIN_PATH : "${qtmultimedia}/lib/qt-6/plugins"
          # symlinkJoin leaves qs pointing into the original package, which
          # would bypass the wrapper above.
          ln -sf quickshell $out/bin/qs
        '';
      };
      # Runs the config in ~/.config/omak4rd, which stays writable
      # (settings.json and colors/Colors.json are written at runtime).
      omak4rd = pkgs.writeShellApplication {
        name = "omak4rd";
        runtimeInputs = [ quickshell pkgs.ffmpeg pkgs.python3 pkgs.curl ];
        text = ''
          cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/omak4rd"
          if [ ! -f "$cfg/shell.qml" ] || [ ! -f "$cfg/bin/omak4rd" ]; then
            echo "omak4rd: no config in $cfg (run install.sh or install-nix.sh)" >&2
            exit 1
          fi
          exec "${pkgs.bash}/bin/bash" "$cfg/bin/omak4rd" "$@"
        '';
      };
    in
    {
      packages.${system} = {
        inherit quickshell omak4rd;
        default = quickshell;
      };
    };
}
