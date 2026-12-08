{
  lib,
  pkgs,
  config,
  osConfig,
  ...
}:
let
  cfg = config.pm-modules;
  inherit (lib)
    mkIf
    mkOption
    mkMerge
    ;
  inherit (lib.types) bool;
in
{
  config = mkIf cfg.programming.enable (mkMerge [
    (mkIf cfg.usePersistence {
      home.persistence."/persist".directories = [
        ".local/share/uv"
        ".config/gh"
        ".local/bin" # make uv binaries persistent
        ".vscode"
        ".vscode-shared"
        ".config/Code"
        ".local/share/DBeaver"
        ".local/share/DBeaverData"
      ];
    })
    {
      home.packages = with pkgs; [
        python312
        godot
        uv
        pixi
        gh
        nixd # nix language server
        nixfmt # nix formatter
        clang
        clang-tools
        rustc
        cargo
        rustfmt
      ];

      programs.dbeaver.enable = true;

      programs.antigravity.enable = false;

      stylix.targets.vscode.enable = false;
      programs = {
        vscode = {
          enable = true;
          # package = pkgs.vscodium-fhs;
          package = pkgs.vscode;
          # package = pkgs.vscode.fhsWithPackages (ps:
          #   with ps; [
          #     zstd
          #     libGL
          #     fontconfig
          #     freetype

          #     libxkbcommon # libxkbcommon.so.0
          #     xorg.libX11 # libX11.so.6
          #     wayland
          #   ]);
          profiles.default = {
            extensions = with pkgs.vscode-extensions; [
              # Python
              ms-python.python
              ms-python.vscode-pylance
              ms-python.mypy-type-checker
              ms-python.debugpy
              ms-python.black-formatter
              ms-toolsai.jupyter
              ms-toolsai.jupyter-renderers
              # misc
              mechatroner.rainbow-csv
              streetsidesoftware.code-spell-checker
              myriad-dreamin.tinymist
              tomoki1207.pdf
              redhat.vscode-yaml
              # Nix
              arrterian.nix-env-selector
              jnoortheen.nix-ide
              # Rust
              rust-lang.rust-analyzer
              vadimcn.vscode-lldb
              tamasfe.even-better-toml
              fill-labs.dependi
              # RWTH
              ms-vscode-remote.remote-ssh
              fortran-lang.linter-gfortran
              # SQL
              pkgs.nix-vscode-extensions.vscode-marketplace.renesaarsoo.sql-formatter-vsc
            ];
            enableExtensionUpdateCheck = false;
            enableUpdateCheck = false;
            userSettings = {
              # "python.languageServer" = "Pylance";
              # "jupyter.enableExtendedPythonKernelCompletions" = true;
              "workbench.settings.showAISearchToggle" = false;
              "chat.disableAIFeatures" = true;
              "explorer.confirmDelete" = false;
              "explorer.confirmDragAndDrop" = false;

              "editor.formatOnSave" = true;

              "cSpell.enabledFileTypes" = {
                "md" = true;
                "typst" = true;
                "*" = false;
              };

              "python.analysis.typeCheckingMode" = "strict";
              "python.analysis.diagnosticSeverityOverrides" = {
                "reportUnknownMemberType" = "none";
                "reportUnknownArgumentType" = "none";
              };

              "rust-analyzer.server.extraEnv" = {
                RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
              };

            };
          };
        };
        helix = {
          enable = true;
          defaultEditor = true;
          settings = {
            editor.line-number = "relative";
          };
          languages.language = [
            {
              name = "nix";
              language-servers = [
                "nixd"
                "nil"
              ];
              formatter.command = "nixfmt";
              auto-format = true;
            }
            {
              name = "c";
              formatter = {
                command = "clang-format";
                args = [ "--style=file" ];
              };
              auto-format = true;
            }
          ];
          languages.language-server.nixd.config.nixd =
            let
              myFlake = ''(builtins.getFlake "${config.programs.nh.flake}")'';
              nixosOpts = "${myFlake}.nixosConfigurations.${osConfig.networking.hostName}.options";
            in
            {
              nixpkgs.expr = "import ${myFlake}.inputs.nixpkgs { }";
              # formatting.command = [ "${lib.getExe pkgs.nixfmt-rfc-style}" ];
              options = {
                nixos.expr = nixosOpts;
                home-manager.expr = "${nixosOpts}.home-manager.users.type.getSubOptions []";
              };
            };

        };
      };
    }
  ]);

  options.pm-modules.programming.enable = mkOption {
    type = bool;
    default = cfg.enableDefault;
    description = ''
      programming tools: hx, code, rust, python, nix, godot
    '';
  };
}
