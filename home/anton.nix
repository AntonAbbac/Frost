{...}: {
  imports = [
    ./hyprland
    ./dev.nix
    ./themes/unsent-letters.nix
  ];

  home.stateVersion = "26.05";
}
