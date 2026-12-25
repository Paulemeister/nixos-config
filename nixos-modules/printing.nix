{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.pm-modules;
  inherit (lib) mkIf mkOption;
  inherit (lib.types) bool;
  loadLaserJet1018Firmware = pkgs.writeShellScript "load-lj1018-firmware" ''
    DEV="/dev/usb/$1"
    [ -c "$DEV" ] && ${pkgs.gzip}/bin/zcat ${pkgs.hplipWithPlugin}/share/hplip/data/firmware/hp_laserjet_1018.fw.gz > "$DEV"
  '';
in
{
  config = mkIf cfg.printing.enable {
    # hardware.printers = {
    #   ensurePrinters = [
    #     {
    #       name = "HP-LaserJet-1018";
    #       location = "Local";
    #       deviceUri = "usb://Unknown/Printer?serial=0.0";
    #       model = "HP-LaserJet_1018.ppd.gz";
    #       ppdOptions = {
    #         PageSize = "A4";
    #       };
    #     }
    #   ];
    #   ensureDefaultPrinter = "HP-LaserJet-1018";
    # };
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    services.printing = {
      enable = true;
      drivers = with pkgs; [
        foo2zjs
        # hplipWithPlugin
        # cups-filters
        # cups-browsed
      ];
    };
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usbmisc", KERNEL=="lp*", ATTRS{idVendor}=="03f0", ATTRS{idProduct}=="4117", RUN+="${loadLaserJet1018Firmware} %k"
    '';
  };

  options.pm-modules.printing = {
    enable = mkOption {
      type = bool;
      default = false;
      description = ''
        add printing support
      '';
    };
  };
}
