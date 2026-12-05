{ config, lib, pkgs, serpantinum, caelestia-shell, ... }:

let
  checkHyprlandUwsm = pkgs.writeShellScript "check-hyprland-uwsm" ''
    case ":$XDG_CURRENT_DESKTOP:" in
      *:[Hh]yprland:*) exit 0 ;;
      *) exit 1 ;;
    esac
  '';
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos-matth"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Amsterdam";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
   i18n.defaultLocale = "fr_FR.UTF-8";
   console = {
     font = "Lat2-Terminus16";
     keyMap = "fr";
   };
  
  environment.shellAliases = {
  plasma = "startplasma-wayland";
  };
 
  # Enable the X11 windowing system.
  # services.xserver.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };
  programs.uwsm.enable = true;

  systemd.user.services.caelestia = {
    description = "Caelestia Shell (UWSM)";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    environment = {
      QT_QPA_PLATFORM = "wayland";
    };
    unitConfig = {
      ConditionUser = "matth-caelestia";
    };
    serviceConfig = {
      Type = "exec";
      Slice = "session-graphical.slice";
      ExecCondition = checkHyprlandUwsm;
      ExecStart = "${caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli}/bin/caelestia-shell";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };

  # Lance Serpantinum automatiquement via UWSM uniquement pour l'utilisateur matth sous Hyprland
  systemd.user.services.serpantinum = {
    description = "Serpantinum Shell (UWSM)";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    environment = {
      QT_QPA_PLATFORM = "wayland";
      PATH = lib.mkForce null; # Hérite du PATH de la session utilisateur (hyprctl, apps, etc.)
    };
    unitConfig = {
      ConditionUser = "matth";
    };
    serviceConfig = {
      Type = "exec";
      Slice = "session-graphical.slice";
      ExecCondition = checkHyprlandUwsm;
      ExecStart = "${serpantinum.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/serpantinumd start";
      Restart = "on-failure";
      RestartSec = 2;
      KillMode = "mixed";
      TimeoutStopSec = "5s";
    };
  };
 
  programs.fish.enable = true;
  
  programs.serpantinum.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    adwaita-fonts
  ];

  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;
    displayManager.defaultSession = "hyprland-uwsm";
    displayManager.sddm.settings = {
      Users = {
        RememberLastUser = false;
        RememberLastSession = false;
      };
    };
    spice-vdagentd.enable = true;
    spice-webdavd.enable = true;
  };  

  environment.systemPackages = with pkgs; [
    #KDE-utilites
    kdePackages.discover
    kdePackages.kcalc
    kdePackages.kcharselect
    kdePackages.kclock
    kdePackages.kcolorchooser
    kdePackages.kolourpaint
    kdePackages.ksystemlog
    kdePackages.sddm-kcm
    kdiff3

    #Hardware/system Utilities (optional)
    kdePackages.isoimagewriter
    kdePackages.partitionmanager
    hardinfo2
    wayland-utils
    wl-clipboard
    vlc

    #apps
    git
    kitty
    gcc
    caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli
  ];

  # Configure keymap in X11 / Wayland greeter
  services.xserver.xkb.layout = "fr";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.libinput.enable = true;

  users.users.matthieu = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      tree
    ];
  };

  users.users.matth = {
    isNormalUser = true;
    description = "hyprland-serpantinum user";
    extraGroups = [ "networkmanager" "wheel" ];
    initialPassword = "busters";
  };

  users.users.matth-caelestia = {
    isNormalUser = true;
    description = "matth caelestia";
    extraGroups = [ "networkmanager" "wheel" ];
    initialPassword = "nixbusters";
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
   programs.mtr.enable = true;
   programs.gnupg.agent = {
     enable = true;
     enableSSHSupport = true;
   };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
   services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}

