{...}: {
  imports = [
    ./hyprland
    ./dev.nix
    ./themes/wineview.nix
  ];

  home.stateVersion = "26.05";
}
