{
  description = "Dev shell for compiling all Halsu OBS plugins";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Helper script to loop through all plugin folders, compile, and install them
      buildAllPlugins = pkgs.writeShellScriptBin "build-all-plugins" ''
        set -e
        OBS_PLUGIN_DIR="$HOME/.config/obs-studio/plugins"

        for dir in Halsu_*; do
          if [ -f "$dir/CMakeLists.txt" ]; then
            echo "=========================================="
            echo "Building $dir..."
            echo "=========================================="
            cmake -S "$dir" -B "$dir/build" -G Ninja -DCMAKE_BUILD_TYPE=Release
            cmake --build "$dir/build"

            echo "Installing $dir to $OBS_PLUGIN_DIR/$dir..."
            mkdir -p "$OBS_PLUGIN_DIR/$dir/bin/64bit"
            mkdir -p "$OBS_PLUGIN_DIR/$dir/data"

            # Copy compiled .so binary
            find "$dir/build" -name "*.so" -exec cp {} "$OBS_PLUGIN_DIR/$dir/bin/64bit/" \;

            # Copy .effect data files
            find "$dir/data" -name "*.effect" -exec cp {} "$OBS_PLUGIN_DIR/$dir/data/" \;
          fi
        done
        echo "Done! Restart OBS Studio to load your plugins."
      '';
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          cmake
          ninja
          pkg-config
          buildAllPlugins
        ];

        buildInputs = with pkgs; [
          obs-studio
        ];

        CMAKE_PREFIX_PATH = "${pkgs.obs-studio}";

        shellHook = ''
          echo "OBS Plugin Dev Shell ready!"
          echo "Run 'build-all-plugins' to compile and install all Halsu_* plugins, or build a single folder manually."
        '';
      };
    };
}

