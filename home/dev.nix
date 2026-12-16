{pkgs, ...}: {
  home.packages = with pkgs; [
    # environment
    direnv
    nix-direnv
    alejandra
    deadnix
    statix
    # editors
    tmux
    zed-editor
    # vcs
    git
    git-lfs
    gh
    # languages/frontend
    yarn
    pnpm
    # languages/python
    python311
    python311Packages.pip
    # languages/php-ruby
    php
    ruby
    # languages/rust
    rustc
    cargo
    # languages/jvm-and-others
    openjdk17
    nixfmt
    # databases
    postgresql
    sqlite
    pocketbase
    # network-tools
    curl
    httpie
    postman
    gdb
    # formatters-lsp
    pyright
    ruff
    black
    prettier
    typescript-language-server
  ];
}
