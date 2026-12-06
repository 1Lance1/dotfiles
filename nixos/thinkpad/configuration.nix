{ config, pkgs, lib, inputs, ... }:

let
  packetTracerPackage = pkgs.cisco-packet-tracer_9;
  # Fix Theming for Packet Tracer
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

  services.undervolt = {
    enable = true;
    coreOffset = -115;
    gpuOffset = -70;
  };

# NVIDIA Quadro T1000 - PRIME Offload
  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [
    "modesetting"  # example for Intel iGPU; use "amdgpu" here instead if your iGPU is AMD
    "nvidia"
  ];
  hardware.nvidia = {

    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    powerManagement.enable = false;

    # Fine-grained power management. Turns off GPU when not in use.
    powerManagement.finegrained = true;

    # Use the Nvidia Closed Source + Disable GSP
    open = false;
    gsp.enable = false;

    # Enable the Nvidia settings menu,
    nvidiaSettings = true;

    # Prime Offload Mode
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
   };
 };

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

  # Qt theming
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
      configurationLimit = 3;
      useOSProber = true;
      gfxmodeEfi = "2560x1440";
      theme = "/etc/nixos/themes/Evangelion/themes/penpen/1440p";
      extraEntries = ''
          menuentry "Fedora Linux" --class fedora {
          insmod part_gpt
          insmod fat
          insmod chain
          search --no-floppy --fs-uuid --set=root 6D21-83EF
          chainloader /EFI/systemd/systemd-bootx64.efi
        }
      '';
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

  # VMware - add back when nix fixes this
  # virtualisation.vmware.host.enable = true;
  # virtualisation.vmware.guest.enable = true;
  # virtualisation.vmware.host.package =
  #   pkgs.vmware-workstation.overrideAttrs (old: {
  #     postInstall = (old.postInstall or "") + ''
  #       wrapProgram "$out/bin/vmware" \
  #         --set GTK_THEME "Adwaita:dark"
  #     '';
  #   });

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
  brightnessctl
  kitty
  fish
  vicinae
  playerctl
  kdePackages.qtsvg
  kdePackages.kio
  kdePackages.kio-extras
  kdePackages.kio-fuse
  gnome-text-editor
  os-prober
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
  sioyek
  pdfarranger
  gimp
  intel-undervolt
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
  gnome-themes-extra

  # Terminal Commands
  wget
  _7zz
  gnutar
  zip
  unzip
  ncdu
  gnumake
  gdb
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

  # Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  system.stateVersion = "26.05";

  # Dolphin Application Fix
  environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
}
