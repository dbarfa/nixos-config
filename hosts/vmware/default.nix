{ config, pkgs, ... }:

{
  imports = [
    ../default.nix
    ./hardware.nix
  ];

  networking.hostName = "dev-vm";

  services.xserver = {
    enable = true;
    layout = "us";
    windowManager = { i3.enable = true; };
    displayManager = {
      defaultSession = "none+i3";
      lightdm.enable = true;
    };
    desktopManager = {
      xterm.enable = false;
      wallpaper.mode = "fill";
    };
  };
}
