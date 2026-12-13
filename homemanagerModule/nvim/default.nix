{ lib, ... }:
{
  imports = [
    ./nixvim
    ./neovim
  ];
  options = {
    currentNeovim = lib.mkOption {
      default = "neovim";
      type = lib.types.enum [
        "neovim"
        "nixvim"
      ];
    };
  };
  config = {
    currentNeovim = "nixvim";
    programs = {
      neovide = {
        enable = true;
      };
    };
  };
}
