{lib, ...}: {
  nixpkgs.config.allowUnfree = true;

  # every other .nix file in this folder is a module (git add new files first)
  imports = lib.pipe (builtins.readDir ./.) [
    (lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".nix" n && n != "default.nix"))
    builtins.attrNames
    (map (n: ./. + "/${n}"))
  ];
}
