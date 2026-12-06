{ config, pkgs, lib, inputs, ... }:

let
  packetTracerPackage = pkgs.cisco-packet-tracer_9;

  packetTracerLauncher =
    (pkgs.writeShellScriptBin "packettracer9" ''
      export XDG_CURRENT_DESKTOP=""
      export KDE_FULL_SESSION=""
      export KDE_SESSION_VERSION=""
      export QT_QPA_PLATFORMTHEME=""
      export QT_STYLE_OVERRIDE="Fusion"

      exec ${packetTracerPackage}/bin/packettracer9 "$@"
    '').overrideAttrs (old: {
      meta = (old.meta or {}) // {
        priority = 4;
      };
    });

in
{
  imports = [
    ./hardware-configuration.nix
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
  ];

  # Flake
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Home Manager
  home-manager.backupFileExtension = "backup";
  home-manager.users.lance = { pkgs, ... }: {
    home.stateVersion = "26.05";

    programs.starship = {
      enable = true;
      enableFishIntegration = true;
    };

    gtk = {
     enable = true;
     colorScheme = "dark";

      iconTheme = {
        package = pkgs.whitesur-icon-theme;
        name = "WhiteSur-dark";
      };

      font = {
        name = "Inter";
        size = 11;
      };
    };
  };

  # qt theming
  qt = {
    enable = true;
    platformTheme = "kde";
  };

  # Grub Boot
  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      configurationLimit = 5;
      theme = "/etc/nixos/themes/Evangelion/themes/penpen/1080p";
    };
    efi.canTouchEfiVariables = true;
};

  boot.kernelPackages = pkgs.linuxPackages;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Time Zone
  time.timeZone = "Asia/Kuala_Lumpur";

  # Date and Time Settings
  i18n.defaultLocale = "en_US.UTF-8";

  # VMware - Nix 26.11 does not suport yet
  # virtualisation.vmware.host.enable = true;

  # Noctalia Greeter
  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordless-sync-users = [ "lance" ];
  };

  # Syncthing
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "lance";
    group = "users";
    dataDir = "/home/lance";
    configDir = "/home/lance/.config/syncthing";
    };

  # LACT UV/OC
  services.lact.enable = true;
  hardware.amdgpu.overdrive.enable = true;

  # Gnome Keyring
  services.gnome.gnome-keyring.enable = true;

  # File Explorer Services
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  # CUPS for Printing
  services.printing.enable = true;

  # Pipewire Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;

    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };

      Policy = {
        AutoEnable = true;
      };
    };
  };

  # User Account
  users.users."lance" = {
    isNormalUser = true;
    description = "lance";
    extraGroups = [ "networkmanager" "wheel" "wireshark" ];
  };

  # Program Downloads
  programs.fish.enable = true;
  programs.steam.enable = true;

  services.desktopManager.plasma6.enable = true;

  # Noctalia V5
  programs.noctalia = {
  enable = true;
  recommendedServices.enable = true;
  };

  # Hyprland
  programs.hyprland = {
  enable = true;
  withUWSM = true;
  xwayland.enable = true;
  };
  programs.wireshark.enable = true;

  # Package Downloads
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [

  # System
  kitty
  fish
  vicinae
  playerctl
  kdePackages.qtsvg
  kdePackages.kio
  kdePackages.kio-extras
  kdePackages.kio-fuse
  gnome-text-editor
  snapshot
  geeqie
  seahorse

  # Browsers
  (inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".twilight.override {
  extraPolicies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
    };
  })
  microsoft-edge
  brave
  google-chrome
  tor-browser
  burpsuite

  # Essentials
  discord
  zapzap
  (obsidian.override {
  electron = electron_43;
  })
  obs-studio

  # Misc
  vlc
  handbrake
  davinci-resolve
  sioyek
  pdfarranger
  gimp
  openrgb
  lact
  fastfetch
  protonup-qt
  lutris
  qbittorrent
  cisco-packet-tracer_9
  packetTracerLauncher
  audacity
  imhex
  ida-free
  onlyoffice-desktopeditors
  jetbrains.pycharm
  jetbrains.idea
  vscode
  geekbench
  phoronix-test-suite

  # Theming
  whitesur-icon-theme
  adw-gtk3
  pkgs.gnome-themes-extra

  # Terminal Commands
  wget
  _7zz
  gnutar
  zip
  unzip
  ncdu
  radare2
  vim
  nano
  git
  gcc
  gdb
  cmake
  ninja
  pkg-config
  dotnetCorePackages.sdk_10_0
  ];

  # Fonts
  fonts.packages = with pkgs; [
  inter
  geist-font
  dm-sans
  plus-jakarta-sans
  ibm-plex
  noto-fonts
  source-sans
  nerd-fonts.geist-mono
  nerd-fonts.monaspace
  nerd-fonts.jetbrains-mono
  ubuntu-sans
  adwaita-fonts
  roboto
  ];

  # Graphics + AMD Mesa Settings
  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
    mesa.opencl
    ];
  };

# Rusticl for Davinci
environment.variables.RUSTICL_ENABLE = "radeonsi";
  system.stateVersion = "26.05";

# Fix for Dolphin to show Applications
environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
}
