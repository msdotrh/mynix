{ pkgs, ... }:

{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      waylandFrontend = true; # Sets Wayland IM frontend & suppresses env warnings
      ignoreUserConfig = false; # Must be false so fcitx5-configtool & fcitx5-lotus-settings can save changes

      addons = with pkgs; [
        # GTK & Qt toolkit frontends + `fcitx5-configtool`
        fcitx5-gtk
        kdePackages.fcitx5-qt

        # Optional themes
        fcitx5-nord
        fcitx5-rose-pine
        fcitx5-material-color
      ];

      # Optional: enable if your WM/compositor doesn't use XDG autostart
      # systemd.enable = true;
    };
  };
}
