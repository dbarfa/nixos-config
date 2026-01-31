{ config, pkgs, ... }:

{
  nixpkgs.config = { allowUnfree = true; };
  nix = { settings = { experimental-features = [ "nix-command" "flakes" ]; }; };

  programs = {
    nix-ld.enable = true;
    fish.enable = true;
    thunar.enable = true;
    sway = {
      enable = true;
      wrapperFeatures.gtk = true;
    };
    steam.enable = true;
  };

  users.defaultUserShell = pkgs.fish;
  users.users.dbarfa = {
    isNormalUser = true;
    description = "dbarfa";
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" "video" "docker" "input" ];
  };

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
  };

  environment = {
    systemPackages = with pkgs; [ git wget neovim curl dig grim slurp wl-clipboard mako gamescope ];
    localBinInPath = true;
    variables = {
      EDITOR = "nvim";
    };
  };

  services.gnome.gnome-keyring.enable = true;

  networking = {
    wireguard.enable = true;
    networkmanager.enable = true;
    firewall.checkReversePath = "loose";
  };

  time = {
    timeZone = "Europe/Brussels";
    hardwareClockInLocalTime = true;
  };

  i18n.defaultLocale = "en_US.UTF-8";

  nixpkgs.config.permittedInsecurePackages = [ "electron-25.9.0" ];

  security = {
    rtkit.enable = true;
    polkit.enable = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  boot.loader.systemd-boot.enable = true;

  system.stateVersion = "23.11";
}
