{
  pkgs,
  lib,
  ...
}:
let
  internalMonitor = "eDP-1";
in
{
  imports = [ ./noctalia.nix ];
  wayland = {
    windowManager = {
      hyprland = {
        enable = true;
        package = null;
        portalPackage = null;
        xwayland = {
          enable = true;
        };
        configType = "lua";
        settings = {
          monitor =
            let
              monitorFn = output: mode: position: scale: bitdepth: {
                inherit
                  output
                  mode
                  position
                  scale
                  bitdepth
                  ;
              };
            in
            [
              (monitorFn "HDMI-A-1" "2560x1440@144" "0x0" (builtins.div 4.0 3.0) 10)
              (monitorFn internalMonitor "1920x1080@144" "1920x0" (builtins.div 4.0 3.0) 8)
            ];
          env =
            let
              envFn = key: value: {
                _args = [
                  key
                  value
                ];
              };
            in
            [
              (envFn "XCURSOR_SIZE" "24")
              (envFn "GDK_BACKEND" "wayland,x11,*")
              (envFn "QT_QPA_PLATFORM" "wayland;xcb")
              (envFn "SDL_VIDEODRIVER" "wayland")
              (envFn "CLUTTER_BACKEND" "wayland")
              (envFn "QT_IM_MODULES" "wayland;fcitx;ibus")
            ];
          config = {
            render = {
              cm_auto_hdr = 0;
            };
            general = {
              layout = "scrolling";
              border_size = 2;
              gaps_in = 2;
              gaps_out = 2;
            };
            decoration = {
              rounding = 1;
              rounding_power = 10.0;
              active_opacity = 0.9;
              inactive_opacity = 0.8;
              blur = {
                size = 3;
              };
            };
            xwayland = {
              force_zero_scaling = true;
            };
            ecosystem = {
              no_update_news = true;
              no_donation_nag = true;
            };
          };
          workspace_rule =
            let
              Fn = workspace: default: monitor: {
                inherit workspace monitor default;
              };
            in
            [ (Fn "3" true internalMonitor) ]
            ++ (map (a: Fn (builtins.head a) (lib.last a) "HDMI-A-1") [
              [
                "1"
                true
              ]
              [
                "2"
                false
              ]
            ]);
          bind =
            let
              switchWorkspace =
                let
                  switchWorkspaceFnGenerator = key: event: num: {
                    _args = [
                      "SUPER + ${key} ${toString num}"
                      (lib.generators.mkLuaInline "hl.dsp.${event}({workspace=${
                        if num == 0 then "10" else toString num
                      }})")
                    ];
                  };
                  switchWorkspaceFn = num: [
                    (switchWorkspaceFnGenerator "" "focus" num)
                    (switchWorkspaceFnGenerator "SHIFT + " "window.move" num)
                  ];
                in
                builtins.concatLists (map switchWorkspaceFn (lib.range 0 9));
              event = do: key: content: {
                _args = [
                  key
                  (lib.generators.mkLuaInline "hl.dsp.${do}(${content})")
                ];
              };
              execEvent = name: cmd: (event "exec_cmd" name ''"${cmd}"'');
              superKeyEvent =
                do: key: content:
                (event do ("SUPER + " + key) content);
              superKeyExec = key: cmd: superKeyEvent "exec_cmd" key ''"${cmd}"'';
              superKeyFocus = key: d: superKeyEvent "focus" key ''{direction="${d}"}'';
            in
            [
              (superKeyExec "Y" "kitty")
              (superKeyExec "F" "firefox")
              (superKeyExec "SHIFT+S" "hyprshot -m region --clipboard-only")
              (superKeyFocus "H" "left")
              (superKeyFocus "J" "down")
              (superKeyFocus "K" "up")
              (superKeyFocus "L" "right")
              (superKeyEvent "window.fullscreen" "SPACE" ''{mode="fullscreen"}'')
              (superKeyEvent "window.close" "P" "")
              (superKeyExec "U" "noctalia msg panel-toggle launcher")
              (execEvent "XF86AudioRaiseVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+")
              (execEvent "XF86AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-")
              (execEvent "XF86AudioMute" "wpctl set-mut @DEFAULT_AUDIO_SINK@ toggle")
            ]
            ++ switchWorkspace;
          on =
            let
              wallpaper = "${pkgs.miscFiles}/wallpaper.mp4";
              autoStartFn =
                let
                  generatedLuaInline = cmd: ''hl.exec_cmd("${cmd}")'';
                in
                cmds: [
                  "hyprland.start"
                  (lib.generators.mkLuaInline (
                    builtins.concatStringsSep "\n" ([ "function()" ] ++ (lib.map generatedLuaInline cmds) ++ [ "end" ])
                  ))
                ];
            in
            {
              _args = autoStartFn [
                "noctalia"
                ''mpvpaper -vs -o \"no-audio loop\" ${internalMonitor} ${wallpaper}''
                ''mpvpaper -vs -o \"no-audio loop\" HDMI-A-1 ${wallpaper}''
              ];
            };
        };
      };
    };
  };
  xdg = {
    configFile = {
      "hypr/hyprland.lua" = {
        force = true;
      };
    };
  };
  services = {
    hyprpolkitagent = {
      enable = true;
    };
  };
  programs = {
    mpvpaper = {
      enable = true;
    };
    hyprshot = {
      enable = true;
      saveLocation = "$HOME/Pictures";
    };
  };
}
