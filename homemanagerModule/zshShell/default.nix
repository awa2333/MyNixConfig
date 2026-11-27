{
  lib,
  pkgs,
  config,
  osConfig,
  ...
}:
{
  programs = {
    zsh = {
      enable = true;
      package = null;
      dotDir = "${config.xdg.configHome}/zsh";
      shellAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
        "....." = "cd ../../../..";
      };
      enableCompletion = true;
      autocd = true;
      autosuggestion = {
        enable = true;
        strategy = [
          "history"
          "completion"
        ];
      };
      initContent =
        let
          zshConfigBefore = lib.mkOrder 550 /* sh */ ''
            zvm_config() {
              ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
              ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
            }
          '';
          zshConfig = lib.mkOrder 1000 /* sh */ ''
            unfunction zvm_config
            fastfetch
            cd() {
              builtin cd "$@" && ls
            }
          '';
          musicfox = lib.mkAfter (
            builtins.replaceStrings
              [ "FILEPATH" "music_exe" ]
              [
                osConfig.sops.secrets.neteaseCookie.path
                (lib.getExe pkgs.go-musicfox)
              ]
              /* sh */ ''
                musicfox() {
                  local cookie_file=FILEPATH
                  if [[ ! -r "$cookie_file" ]]; then
                    print -u2 -- "musicfox: cookie secret unavailable"
                    return 1
                  fi
                  MUSICFOX_COOKIE="$(<"$cookie_file")" command music_exe "$@"
                }
              ''
          );
        in
        lib.mkMerge [
          zshConfigBefore
          zshConfig
          musicfox
        ];
      plugins = [
        {
          name = "zsh-vi-mode";
          src = pkgs.zsh-vi-mode;
          file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
        }
        {
          name = "zsh-autopair";
          src = pkgs.zsh-autopair;
          file = "share/zsh/zsh-autopair/autopair.zsh";
        }
      ];
      historySubstringSearch = {
        enable = true;
      };
      history = {
        ignorePatterns = [
          "rm *"
          "mv *"
          "pkill *"
        ];
      };
      syntaxHighlighting = {
        enable = true;
        highlighters = [
          "brackets"
        ];
      };
    };
    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        format = lib.concatStrings [
          "[ ](bg:#abf0ff)"
          "$os"
          "[ ](fg:#abf0ff bg:#febbcc)"
          "$directory"
          "[](fg:#febbcc)"
          "$fill"
          "[](fg:#ffd1ff)"
          "[ ](bg:#ffd1ff)"
          "$time"
          "[ ](bg:#ffd1ff)"
          "\n"
          "$character"
        ];
        fill = {
          symbol = " ";
        };
        time = {
          disabled = false;
          time_format = "%R";
          format = "[$time]($style)";
          style = "fg:black bg:#ffd1ff";
        };
        os = {
          style = "fg:black bg:#abf0ff";
          disabled = false;
          symbols = {
            NixOS = " ";
          };
        };
        directory = {
          read_only = " ";
          home_symbol = " ";
          format = "[$read_only]($read_only_style)[$path]($style)[ ]($style)";
          style = "bg:#febbcc fg:black";
          read_only_style = "bg:#febbcc fg:red";
        };
        character = {
          success_symbol = "[❯](bold #90ee90)";
          vimcmd_symbol = "[❮](bold #a18cd1)";
        };
      };
    };
    fastfetch = {
      enable = true;
      settings = {
        logo = {
          source = "${pkgs.miscFiles}/sakurafetch.png";
          width = 42;
          height = 21;
        };
        modules = [
          "title"
          "separator"
          "os"
          "host"
          "kernel"
          "uptime"
          "packages"
          "shell"
          "display"
          "de"
          "wm"
          "wmtheme"
          "theme"
          "icons"
          "font"
          "cursor"
          "terminal"
          "terminalfont"
          "cpu"
          "gpu"
          "memory"
          "swap"
          "disk"
          "localip"
          "battery"
          "poweradapter"
          "locale"
          "break"
          "colors"
        ];
      };
    };
  };
}
