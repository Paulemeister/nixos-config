{
  osConfig,
  lib,
  pkgs,
  config,
  ...
}:
let
  osCfg = osConfig.pm-modules;
  inherit (lib) mkIf mkDefault;
  colors = config.lib.stylix.colors;
in
{
  config = mkIf osCfg.de.hyprland.enable {

    pm-modules.kitty.enable = mkDefault true;

    home.packages = with pkgs; [
      waybar
      hyprcorners
      wiremix
      pavucontrol
      playerctl
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      package = pkgs.hyprland;
      xwayland.enable = true;
      configType = "lua";
      plugins = with pkgs.hyprlandPlugins; [
        hyprbars
        hyprspace
      ];
      settings = { };
      extraConfig = ''
        local mod = "SUPER"
        local terminal = "${pkgs.kitty}/bin/kitty"
        local browser = "${pkgs.firefox}/bin/firefox"
        local email = "${pkgs.thunderbird}/bin/thunderbird"
        local filemanager = "${pkgs.nautilus}/bin/nautilus -w"

        -- Autostart (runs once when Hyprland starts)
        hl.on("hyprland.start", function()
          hl.exec_cmd("${pkgs.waybar}/bin/waybar")
          hl.exec_cmd("${pkgs.hyprcorners}/bin/hyprcorners")
          hl.exec_cmd("hyprctl dispatch workspace 100")
        end)

        -- Core configuration
        hl.config({
          general = {
            layout = "dwindle",
            resize_on_border = true,
            gaps_in = 2,
            gaps_out = 2,
          },
          dwindle = {
            preserve_split = true,
          },
          input = {
            kb_layout = "eu",
            numlock_by_default = true,
          },
          decoration = {
            rounding = 8,
            shadow = {
              enabled = true,
              range = 2,
              render_power = 3,
            },
            blur = {
              enabled = true,
              size = 3,
              passes = 3,
            },
          },
          animations = {
            enabled = true,
          },
          debug = {
            disable_logs = false,
          },
        })

        -- Vertical workspace slide animation
        hl.animation({
          leaf = "workspaces",
          enabled = true,
          speed = 5,
          bezier = "default",
          style = "slidevert",
        })

        -- App launchers & session exit
        hl.bind(mod .. " + T", hl.dsp.exec_cmd(terminal))
        hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))
        hl.bind(mod .. " + E", hl.dsp.exec_cmd(email))
        hl.bind(mod .. " + F", hl.dsp.exec_cmd(filemanager))
        hl.bind("CTRL + ALT + Delete", hl.dsp.exit())

        -- Ignore startup maximize requests from Kitty (or all apps with class = ".*")
        hl.window_rule({
          name = "suppress-kitty-maximize",
          match = { class = "^(kitty)$" },
          suppress_event = "maximize",
        })

        -- Vertical workspace switching & moving windows between workspaces
        hl.bind(mod .. " + CTRL + up", hl.dsp.focus({ workspace = "r-1" }))
        hl.bind(mod .. " + CTRL + down", hl.dsp.focus({ workspace = "r+1" }))
        hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ workspace = "r-1", follow = true }))
        hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ workspace = "r+1", follow = true }))

        -- Window management & mouse drag
        hl.bind(mod .. " + Q", hl.dsp.window.close())
        hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
        hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

        -- Move tiled windows within the layout
        hl.bind(mod .. " + left", hl.dsp.window.move({ direction = "left" }))
        hl.bind(mod .. " + right", hl.dsp.window.move({ direction = "right" }))
        hl.bind(mod .. " + up", hl.dsp.window.move({ direction = "up" }))
        hl.bind(mod .. " + down", hl.dsp.window.move({ direction = "down" }))

        -- App launcher on mod key release
        hl.bind(mod .. " + " .. mod .. "_L", hl.dsp.exec_cmd("pkill wofi || ${pkgs.wofi}/bin/wofi --show drun"), { release = true })

        -- Media keys
        hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${pkgs.pamixer}/bin/pamixer -i 5"))
        hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${pkgs.pamixer}/bin/pamixer -d 5"))
        hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("${pkgs.pamixer}/bin/pamixer --default-source -m"))
        hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${pkgs.pamixer}/bin/pamixer -t"))
        hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl play-pause"))
        hl.bind("XF86AudioPause", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl play-pause"))
        hl.bind("XF86AudioNext", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl next"))
        hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("${pkgs.playerctl}/bin/playerctl previous"))

        -- Window rules
        hl.window_rule({
          name = "firefox-pip-float",
          match = { class = "^(firefox)$", initial_title = "^(Picture-in-Picture)$" },
          float = true,
        })

        -- Plugin: hyprbars (window titlebars)
        if hl.plugin.hyprbars then
          hl.config({
            plugin = {
              hyprbars = {
                bar_height = 20,
                bar_padding = 5,
                bar_title_enabled = false,
                bar_part_of_window = true,
                icon_on_hover = true,
                bar_precedence_over_border = true,
                bar_color = "rgb(${colors.base00-hex})",
                on_double_click = "hyprctl dispatch 'hl.dsp.window.fullscreen()'",
              },
            },
          })

          hl.plugin.hyprbars.add_button({
            bg_color = "rgb(${colors.base08-hex})",
            fg_color = "rgb(${colors.base00-hex})",
            size = 10,
            icon = "󰖭",
            action = "hyprctl dispatch 'hl.dsp.window.close()'",
          })

          hl.window_rule({
            name = "hyprbars-nobar-apps",
            match = { class = "^(org\\.gnome.*|firefox|steam)$" },
            ["hyprbars:no_bar"] = true,
          })
        end

        -- Plugin: Hyprspace (registers under hl.plugin.overview)
        if hl.plugin.overview then
          hl.config({
            plugin = {
              overview = {
                panelHeight = 250,
                reservedArea = 48,
                hideTopLayers = false,
                hideOverlayLayers = false,
                autoDrag = true,
                exitOnClick = true,
                exitOnSwitch = false,
                showNewWorkspace = true,
                showEmptyWorkspace = false,
                showSpecialWorkspace = false,
                affectStrut = true,              },
            },
          })

          hl.bind("ALT + TAB", function()
            hl.plugin.overview.toggle()
          end)
          hl.bind(mod .. " + TAB", function()
            hl.plugin.overview.toggle()
          end)
        end
      '';
    };

    programs.wofi.enable = true;
    programs.waybar = {
      enable = true;
      settings = {
        mainBar = {
          layer = "overlay";
          modules-center = [ "clock" ];
          modules-right = [
            "tray"
            "bluetooth"
            "network"
            "wireplumber"
          ];
          network = {
            format-icons = [
              "󰤯"
              "󰤟"
              "󰤢"
              "󰤥"
              "󰤨"
            ];
            format = "{icon}";
            format-wifi = "{icon}";
            format-ethernet = "󰀂";
            format-disconnected = "󰖪";
            tooltip-format-wifi = "{essid} ({frequency} GHz)\n⇣{bandwidthDownBytes}  ⇡{bandwidthUpBytes}";
            tooltip-format-ethernet = "⇣{bandwidthDownBytes}  ⇡{bandwidthUpBytes}";
            tooltip-format-disconnected = "Disconnected";
            interval = 3;
            nospacing = 1;
            on-click =
              with pkgs;
              "${kitty}/bin/kitty -e bash -c '${networkmanager}/bin/nmcli | ${less}/bin/less'";
          };
          wireplumber = {
            format = "";
            format-muted = "󰝟";
            scroll-step = 5;
            on-click = "pavucontrol";
            tooltip-format = "Playing at {volume}%";
            on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            max-volume = 150;
          };
        };
      };
      style = ''
        * {
          border: none;
          border-radius: 0;
          min-height: 0;
          font-size: 18px;
        }

        .modules-left {
          margin-left: 8px;
        }

        .modules-right {
          margin-right: 8px;
        }
      '';
    };
    stylix.targets.waybar.font = "sansSerif";

    xdg.configFile."hypr/hyprcorners.toml".text = ''
      timeout = 0
      screen_width = 1920
      screen_height = 1080

      [top_left]
      radius = 10
      dispatcher = "hl.plugin.overview.toggle"
      args = ""
    '';
  };
}
