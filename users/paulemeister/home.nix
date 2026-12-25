# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  config,
  pkgs,
  self,
  lib,
  ...
}:
{
  imports = [
    # inputs.impermanence.homeManagerModules.impermanence
    # inputs.cosmic-manager.homeManagerModules.cosmic-manager
    # inputs.sidewinderd.homeManagerModules.sidewinderd
    "${self}/users/common/home.nix"
  ];

  services.kdeconnect.enable = true;

  stylix.targets.qt.platform = lib.mkForce "qtct";
  qt.platformTheme.name = lib.mkForce "adwaita";

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "kitty.desktop" ];
    };
  };

  xsession.numlock.enable = true;
  services.syncthing.enable = true;

  # systemd.user.services.wireplumber.unitConfig = {
  #   After = ["bluetooth.service"];
  #   Wants = ["bluetooth.service"];
  # };

  home = {
    username = "paulemeister";
    homeDirectory = "/home/paulemeister";
    persistence."/persist" = {
      hideMounts = true;
      directories = [
        "Downloads"
        "Music"
        "Pictures"
        "Documents"
        "Videos"
        "VirtualBox VMs"
        "Code"
        ".ssh"
        ".local/share/keyrings"

        ".mozilla"
        ".config/mozilla"
        ".thunderbird"
        ".cache"
        ".config/eduvpn"
        ".local/state/syncthing"
        ".local/state/wireplumber"
        # ".config/sidewinderd"
        ".config/easyeffects"

        ".config/AusweisApp"
        ".config/OpenRGB"
        ".config/spotify"
        ".local/share/applications" # persist custom .desktop entries (quick-webapps)
        ".local/share/icons/QuickWebApps"
        ".local/share/quick-webapps"
        ".config/Moonlight Game Streaming Project/"

        ".local/share/typst"
      ];
      # allowOther = true;
      files = [
        ".bash_history"
        ".config/monitors.xml" # Gnome refresh rate
      ];
    };
  };

  # Add packages

  home.packages = with pkgs; [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    clinfo
    cpu-x
    packet
    # gnome-terminal
    quick-webapps
    spotify
    # nerd-fonts.fira-code
    # fira-co
    moonlight-qt
  ];

  # set default app for .zip
  xdg = {
    enable = true;
    mimeApps = {
      enable = true;
      defaultApplications =
        let
          pdf = "org.gnome.Evince.desktop";
        in
        {
          "application/zip" = [ "org.gnome.FileRoller.desktop" ];
          "text/markdown" = [ "org.gnome.TextEditor.desktop" ];
          # "application/illustrator" = [ pdf ];
          # "application/pdf" = [ pdf ];
          # "application/x-bzpdf" = [ pdf ];
          # "application/x-ext-pdf" = [ pdf ];
          # "application/x-gzpdf" = [ pdf ];
          # "application/x-xzpdf" = [ pdf ];
          # "image/vnd.djvu" = [ pdf ];
        };
    };
    configFile."cosmic-initial-setup-done".text = "";
  };

  # fonts.fontconfig = {
  #   enable = true;
  #   defaultFonts.monospace = ["Fira Code"];
  # };
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  # Add programs through modules
  programs = {
    home-manager.enable = true;

    thunderbird = {
      enable = true;
      profiles."Paul Budden" = {
        isDefault = true;
      };
    };

    git = {
      enable = true;
      settings.user = {
        email = "annanas6800i@gmail.com";
        name = "Paulemeister";
      };
      lfs.enable = true;
    };
    # Bash aliases
    bash = {
      enable = true;
      shellAliases = {
        edit-nix-config = "hx $NH_FLAKE";
        # rebuild-nix-config = "sudo nixos-rebuild --flake ~/Code/nixos-config switch --show-trace";
        rebuild-nix-config = "nh os switch";
        sw-nix-config = "cd $NH_FLAKE && git status";
        open = "xdg-open";
      };
      # make bash reload home manager session variables
      initExtra = ''
        # include .profile if it exists
        if [ -f "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh" ]; then
          unset __HM_SESS_VARS_SOURCED
          source "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
        fi

        bind -s 'set completion-ignore-case on'

        # fix for cosmic: get right socket (uses  /1000/keyring/ssh which doesnt exist)
        if [ "$XDG_CURRENT_DESKTOP" = "COSMIC" ]; then
          if command -v systemctl >/dev/null 2>&1; then
            sock="$(systemctl --user show-environment | grep '^SSH_AUTH_SOCK=' | cut -d= -f2-)"
            if [ -n "$sock" ]; then
              export SSH_AUTH_SOCK="$sock"
            fi
          fi
        fi

        if [ "$TERM" != "dumb" ] && [ "$TERM" != "linux" ]; then
          # use ble.sh
          source ${pkgs.blesh}/share/blesh/ble.sh
          bleopt term_index_colors='0'

          # use starship
          eval "$(${lib.getExe config.programs.starship.package} init bash --print-full-init)"
        fi

        export NIXPKGS_ALLOW_UNFREE=1
      '';
    };
    # SSH
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "github" = {
          user = "git";
          hostname = "github.com";
          identityFile = "~/.ssh/id_ed25519";
        };
        "rwth" = {
          user = "ap472322";
          hostname = "login23-1.hpc.itc.rwth-aachen.de";
          identityFile = "~/.ssh/id_ed25519";
          setEnv = "TERM=xterm-256color";
        };
        "rwth-x" = {
          user = "ap472322";
          hostname = "login23-x-1.hpc.itc.rwth-aachen.de";
          identityFile = "~/.ssh/id_ed25519";
          setEnv = "TERM=xterm-256color";
        };
        "heisenberg" = {
          user = "Budden";
          hostname = "134.130.95.147";
          identityFile = "~/.ssh/id_ed25519";
          setEnv = "TERM=xterm-256color";
        };
        "Host *" = {
          # Default Values
          forwardAgent = false;
          addKeysToAgent = "yes"; # Not Default
          compression = false;
          serverAliveInterval = 0;
          serverAliveCountMax = 3;
          hashKnownHosts = false;
          userKnownHostsFile = "~/.ssh/known_hosts";
          controlMaster = "no";
          controlPath = "~/.ssh/master-%r@%n:%p";
          controlPersist = "no";
        };
      };
    };

    # gnome-terminal = {
    #   enable = true;
    #   package = pkgs.gnome-terminal;
    # };
  };

  # setup packet (quick share)
  dconf.settings = {
    "io/github/nozwock/Packet"."enable-static-port" = true;
  };

  # SSH agent for remembering ssh key passwords
  services.ssh-agent.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.05";
}
