{ config, lib, pkgs, serpantinum, caelestia-shell, ... }:

{
  imports = [
    serpantinum.homeManagerModules.default
    caelestia-shell.homeManagerModules.default
  ];

  home.stateVersion = "26.05";

  # Serpantinum uniquement pour l'utilisateur matth
  programs.serpantinum = lib.mkIf (config.home.username == "matth") {
    enable = true;
    systemd.enable = false; # Géré via le service UWSM dans configuration.nix

    settings = {
      wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";

      general = {
        language = "en";
        weatherUnit = "metric";
        weatherInterval = 30;
      };

      bar = {
        position = "top";
        style = "solid";
        width = 40;
        workspaceCount = 10;
        modules = {
          left = [ "workspaces" ];
          center = [ "time" ];
          right = [ "tray" [ "kb" "wifi" "bt" "vol" "bat" ] ];
        };
      };

      theme = {
        fontFamily = "Adwaita Mono";
        borderRadius = 12;
        matugen = true;
      };

      notifications = {
        dnd = false;
        position = "top right";
        sound = false;
      };
    };
  };

  # Caelestia uniquement pour l'utilisateur matth-caelestia
  programs.caelestia = lib.mkIf (config.home.username == "matth-caelestia") {
    enable = true;
    systemd.enable = false; # Géré via le service UWSM dans configuration.nix
    cli.enable = true;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    extraPackages = with pkgs; [
      gcc gnumake ripgrep fd unzip nodejs
    ];
  };

  programs.bash.enable = true;
  programs.fish.enable = true;

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
  };
}
