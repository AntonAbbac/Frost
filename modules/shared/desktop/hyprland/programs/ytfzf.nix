{
  config,
  pkgs,
  ...
}: let
  c = config.lib.stylix.colors;
in {
  home.packages = with pkgs; [
    ytfzf
    fzf
    jq
    yt-dlp
    rofi
    playerctl
    curl
    webp-pixbuf-loader
    imagemagick
  ];

  programs.mpv = {
    enable = true;
    scripts = [pkgs.mpvScripts.mpris];
  };

  xdg.configFile."rofi/music.rasi".text = ''
    * {
      bg: #${c.base00}d9;
      bg-alt: #${c.base02}b3;
      fg: #${c.base05};
      accent: #${c.base0C};
      font: "JetBrainsMono Nerd Font 11";
      background-color: transparent;
      text-color: @fg;
    }

    window {
      width: 820px;
      background-color: @bg;
      border: 1px;
      border-color: #${c.base0C}55;
      border-radius: 20px;
      padding: 20px;
    }

    mainbox {
      spacing: 14px;
      children: [inputbar, listview];
    }

    inputbar {
      background-color: @bg-alt;
      border-radius: 12px;
      padding: 12px 16px;
      spacing: 12px;
      children: [prompt, entry];
    }

    prompt {
      text-color: @accent;
    }

    entry {
      placeholder: "Buscar músicas...";
      placeholder-color: #${c.base05}80;
    }

    listview {
      lines: 8;
      columns: 1;
      spacing: 4px;
      scrollbar: false;
      cycle: true;
    }

    element {
      padding: 10px 14px;
      border-radius: 12px;
      children: [element-icon, element-text];
      spacing: 12px;
    }

    element-icon {
      size: 4em;
      cursor: pointer;
    }

    element selected.normal {
      background-color: #${c.base0C}26;
      border: 1px;
      border-color: @accent;
    }

    element-text {
      vertical-align: 0.5;
    }
  '';

  xdg.configFile."ytfzf/conf.sh".text = ''
    scrape="youtube"
    search_source="prompt"
    is_audio_only=1
    show_thumbnails=1
    interface="ext"
    external_menu_len=20

    external_menu () {
        rofi -dmenu -i -p "󰎈" -show-icons -theme "$HOME/.config/rofi/music.rasi"
    }

    player_raw="mpv"
  '';
}
