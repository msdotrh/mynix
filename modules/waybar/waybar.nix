{ ... }: {
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings = {
      mainBar = builtins.fromJSON (builtins.readFile ./waybar-config.json);
    };

    style = builtins.readFile ./waybar-style.css;
  };
}
