{
  lib,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.programs.emacs.enable {
    home = {
      file = {
        ".emacs.d/init.el" = {
          source = config.lib.file.mkOutOfStoreSymlink /home/luke/.nixconfiguration/homemanagerModule/emacs/init.el;
        };
      };
    };
    programs = {
      emacs = {
        package = pkgs.emacs-unstable-pgtk;
        extraPackages =
          epkgs: with epkgs; [
            nerd-icons
            projectile
            page-break-lines
            all-the-icons
            dashboard
            evil
            nix-ts-mode
            corfu
          ];
      };
    };
    services = {
      emacs = {
        enable = true;
      };
    };
  };
}
