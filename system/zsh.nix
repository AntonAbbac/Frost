{pkgs, ...}: {
  environment.shells = [pkgs.zsh];
  users.defaultUserShell = pkgs.zsh;

  environment.systemPackages = with pkgs; [
    bat
    dust
    eza
    fd
    fzf
    gh
    git
    gnutar
    lsof
    p7zip
    procs
    ripgrep
    unzip
    zoxide
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    histSize = 50000;
    histFile = "$HOME/.zsh_history";

    shellAliases = {
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";

      ls = "eza --icons --group-directories-first";
      ll = "eza -lh --icons --group-directories-first";
      la = "eza -lah --icons --group-directories-first";
      lt = "eza -lah --icons --group-directories-first --sort=modified";
      tree = "eza --tree --icons";

      cat = "bat --paging=never";
      grep = "rg";
      find = "fd";
      du = "dust";
      ps = "procs";

      g = "git";
      gs = "git status -sb";
      ga = "git add";
      gaa = "git add --all";
      gc = "git commit -m";
      gca = "git commit --amend --no-edit";
      gp = "git push";
      gpf = "git push --force-with-lease";
      gpl = "git pull --rebase";
      gcm = "git checkout main && git pull";
      gco = "git checkout";
      gcb = "git checkout -b";
      gb = "git branch";
      gbd = "git branch -D";
      gd = "git diff";
      gds = "git diff --staged";
      gl = "git log --oneline --graph --decorate -20";
      gla = "git log --oneline --graph --decorate --all";
      glast = "git log -1 HEAD";
      gundo = "git reset --soft HEAD~1";
      gstash = "git stash";
      gpop = "git stash pop";

      pr-list = "gh pr list";
      pr-view = "gh pr view --web";
      pr-check = "gh pr checks --watch";
      wf-list = "gh workflow list";
      wf-run = "gh workflow run";

      d = "docker";
      dc = "docker compose";
      dps = "docker ps";
      dpsa = "docker ps -a";
      dimg = "docker images";
      dlog = "docker logs -f";
      dexec = "docker exec -it";
      dprune = "docker system prune -f";

      hm-news = "home-manager news";

      nix-search = "nix search nixpkgs";
      d-nix = "nix run nixpkgs";
      stix = "nix run nixpkgs";
      fmt-nix = "alejandra --write /etc/Frost";
      flake-check = "nix flake check --no-build --show-trace";

      ni = "npm install";
      nr = "npm run";
      nrd = "npm run dev";
      nrb = "npm run build";
      y = "yarn";
      yd = "yarn dev";
      pn = "pnpm";
      pnd = "pnpm dev";

      py = "python3";
      venv = "python3 -m venv .venv";
      activate = "source .venv/bin/activate";

      c = "clear";
      e = "$EDITOR";
      reload = "source ~/.zshrc";
      path = "echo $PATH | tr ':' '\\n'";
      myip = "curl -s ifconfig.me";
      ports = "sudo ss -tulpn";
      weather = "curl -s wttr.in";
      ytm = "ytfzf -m";
    };

    interactiveShellInit = ''
      _gconv() {
        local type="$1"
        shift
        git add -A
        if [ $# -ge 2 ]; then
          local scope="$1"
          shift
          git commit -m "''${type}(''${scope}): $*"
        else
          git commit -m "''${type}: $*"
        fi
      }

      gfeat() { _gconv "feat" "$@"; }
      gfix() { _gconv "fix" "$@"; }
      gchore() { _gconv "chore" "$@"; }
      gdocs() { _gconv "docs" "$@"; }
      grefactor() { _gconv "refactor" "$@"; }
      gstyle() { _gconv "style" "$@"; }
      gci() { _gconv "ci" "$@"; }

      gbreak() {
        git add -A
        if [ $# -ge 2 ]; then
          local scope="$1"
          shift
          git commit -m "feat!(''${scope}): $*"
        else
          git commit -m "feat!: $*"
        fi
      }

      gpr() {
        local branch="$1"
        shift
        if [ -z "$branch" ]; then
          echo "Usage: gpr <branch-name> [commit-message]"
          return 1
        fi
        git checkout -b "$branch" || return 1
        if [ $# -gt 0 ]; then
          git add -A && git commit -m "$*"
        fi
        git push -u origin "$branch" && gh pr create --fill && gh pr checks --watch
      }

      gmerge() {
        gh pr merge --squash --delete-branch && git checkout main && git pull
      }

      grel() {
        local pr_num
        pr_num=$(gh pr list --author "app/github-actions" --json number -q '.[0].number')
        if [ -z "$pr_num" ]; then
          echo "No automated release or flake PR found."
          return 1
        fi
        gh pr merge "$pr_num" --squash --delete-branch && git checkout main && git pull
      }

      gsync() {
        local current
        current=$(git branch --show-current)
        git checkout main && git pull
        if [ "$current" != "main" ]; then
          git checkout "$current" && git rebase main
        fi
      }

      gcp() {
        git add -A && git commit -m "$1" && git push
      }

      gclone() {
        git clone "$1" && cd "$(basename "$1" .git)"
      }

      rebuild() {
        local host="$(hostname)"
        if [[ "$host" != "desktop" && "$host" != "laptop" ]]; then
          echo "Unknown host: $host"
          return 1
        fi
        cd /etc/Frost && git add -A && nh os switch /etc/Frost --hostname "$host"
      }

      alias os-switch="rebuild"

      rebuild-test() {
        cd /etc/Frost && git add -A && nh os test /etc/Frost
      }

      nix-clean() {
        local dir="''${1:-/etc/Frost}"
        fd -t f -e py -x sed -i '/^[[:space:]]*#/d'
        echo "Collecting Nix garbage..."
        sudo nix-collect-garbage -d
        echo "Removing dead code (deadnix)..."
        nix run nixpkgs#deadnix -- --edit "$dir"
        echo "Fixing antipatterns (statix)..."
        nix run nixpkgs#statix -- fix "$dir"
        echo "Formatting Nix files (alejandra)..."
        alejandra "$dir" || return 1
        echo "Done."
      }

      setopt HIST_IGNORE_DUPS
      setopt HIST_IGNORE_ALL_DUPS
      setopt HIST_IGNORE_SPACE
      setopt SHARE_HISTORY

      mkcd() {
        mkdir -p "$1" && cd "$1"
      }

      extract() {
        if [ -f "$1" ]; then
          case "$1" in
            *.tar.bz2) tar xjf "$1" ;;
            *.tar.gz)  tar xzf "$1" ;;
            *.tar.xz)  tar xJf "$1" ;;
            *.bz2)     bunzip2 "$1" ;;
            *.rar)     unrar x "$1" ;;
            *.gz)      gunzip "$1" ;;
            *.tar)     tar xf "$1" ;;
            *.tbz2)    tar xjf "$1" ;;
            *.tgz)     tar xzf "$1" ;;
            *.zip)     unzip "$1" ;;
            *.7z)      7z x "$1" ;;
            *)         echo "extract: unsupported format: $1" ;;
          esac
        else
          echo "extract: file not found: $1"
        fi
      }

      cdf() {
        if [ -f "$1" ]; then
          builtin cd "$(dirname "$1")"
        else
          builtin cd "$1"
        fi
      }

      psg() {
        procs | rg -i "$1"
      }

      killport() {
        lsof -ti :"$1" | xargs kill -9
      }

      bak() {
        cp "$1" "$1.bak"
      }

      source ${pkgs.fzf}/share/fzf/key-bindings.zsh
      source ${pkgs.fzf}/share/fzf/completion.zsh
      export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
      export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always {} 2>/dev/null || eza --tree --icons {}'"
    '';
  };

  programs.zoxide.enable = true;

  programs.fzf = {
    keybindings = true;
    fuzzyCompletion = true;
  };

  programs.starship = {
    enable = true;

    settings = {
      add_newline = true;

      format = ''
        $directory$git_branch$git_status$nodejs$python$rust$golang$docker_context
        $character'';

      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };

      directory = {
        style = "bold cyan";
        truncation_length = 4;
        truncate_to_repo = true;
      };

      git_branch = {
        symbol = " ";
        style = "bold purple";
      };

      git_status = {
        style = "bold yellow";
      };

      nodejs = {
        symbol = " ";
        format = "[$symbol($version )]($style)";
      };

      python = {
        symbol = " ";
        format = "[$symbol($version )]($style)";
      };

      rust = {
        symbol = " ";
      };

      golang = {
        symbol = " ";
      };

      docker_context = {
        symbol = " ";
        only_with_files = true;
      };

      cmd_duration = {
        min_time = 2000;
        format = "took [$duration]($style) ";
      };
    };
  };
}
