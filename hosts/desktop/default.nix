{ config, pkgs, ... }:

{
  imports = [
    ../default.nix
    ./hardware.nix
  ];

  networking.hostName = "dev";

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = false;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };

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
    videoDrivers = [ "nvidia" ];
    xkbVariant = "";
    xkbOptions = "ctrl:nocaps";
  };
}
