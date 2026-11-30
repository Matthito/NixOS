{ config, pkgs, serpantinum, ... }:

{
  imports = [
    serpantinum.homeManagerModules.default
  ];

  home.stateVersion = "26.05";

  programs.serpantinum = {
    enable = true;
    systemd.enable = true;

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
	fontFamily = "adwaita mono";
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

 programs.neovim = {
  enable = true;
  defaultEditor = true;
  vimAlias = true;
  extraPackages = with pkgs; [
    gcc gnumake ripgrep fd unzip nodejs
  ];
 };

 programs.starship = {
   enable = true;
   };
 }
