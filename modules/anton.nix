{...}: {
  imports = [
    ./shared/desktop/hyprland
    ./shared/programming/default.nix
    ./themes/unsent-letters/default.nix
  ];

  services.gnome-keyring = {
    enable = true;
    components = ["secrets" "ssh"];
  };
  home.stateVersion = "26.11";
}
