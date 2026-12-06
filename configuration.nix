{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    # This requires impure evaluation, but IMO is more elegant than putting hardware-specific config in a repo
    /etc/nixos/hardware-configuration.nix
  ];

  # Use extlinux instead of GRUB
  boot.loader = {
    grub.enable = false;
    generic-extlinux-compatible.enable = true;
  };

  # Use the Raspberry Pi kernel instead of the vanilla one
  boot.kernelPackages = pkgs.linuxPackages_rpi4;

  # Need a user and some tools for administration
  users.users.starskater = {
    isNormalUser = true;
    extraGroups = ["wheel"];
  };
  environment.systemPackages = with pkgs; [
    git
    neovim
    raspi-utils
    rsync
  ];

  # Openssh for administration, and Octoprint
  services = {
    openssh = {
      enable = true;
      ports = [4128];
      settings = {
        PasswordAuthentication = false;
        AllowUsers = ["starskater"];
      };
    };

    octoprint = {
      enable = true;
      port = 27581;
      openFirewall = true;
    };
  };

  # Prevent the store from eating up the entire SD card
  nix = {
    settings = {
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Etc
  nix.settings.experimental-features = ["nix-command" "flakes"];
  networking = {
    hostName = "octopi";
    networkmanager.enable = true;
  };
  i18n.defaultLocale = "en_US.UTF-8";
  system.stateVersion = "26.11";
}
