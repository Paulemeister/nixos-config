{
  lib,
  osConfig,
  config,
  pkgs,
  ...
}:
let
  osCfg = osConfig.pm-modules;
  cfg = config.pm-modules;
  inherit (lib) mkIf mkMerge;

in
{
  config = mkIf osCfg.simulation-tools.enable (mkMerge [
    {
      home.packages = with pkgs; [
        paraview
        (octaveFull.withPackages (opkgs: with opkgs; [ control ]))
        gnuplot
        freecad
      ];
    }
    (mkIf cfg.usePersistence {
      home.persistence."/persist".directories = [
        ".config/octave"
        ".local/share/octave"
        ".config/FreeCAD"
        ".local/share/FreeCAD"
      ];
    })
  ]);
}
