{
  lib,
  pkgs,
  ...
}: let
  workspaceSelector = import ./scripts/workspace-selector.nix {inherit pkgs;};
  wallpaperPicker = import ./scripts/wallpaper-picker.nix {inherit pkgs;};
in {
  imports = lib.pipe (builtins.readDir ./.) [
    (lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".nix" n && n != "default.nix"))
    builtins.attrNames
    (map (n: ./. + "/${n}"))
  ];

  home.packages = with pkgs; [
    workspaceSelector
    wallpaperPicker
    hyprland
    hyprpicker
    hypridle
    hyprlock
    waybar
    awww
    grim
    slurp
    wl-clipboard
    cliphist
    brightnessctl
    playerctl
    pamixer
    pavucontrol
    networkmanagerapplet
    wlogout
    swappy
  ];

  programs.hyprlock.enable = true;
}
