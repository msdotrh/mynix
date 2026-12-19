{ pkgs, inputs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true; # useful on Wayland compositors

      addons = with pkgs; [
        kdePackages.fcitx5-qt
        fcitx5-lotus
      ];

    };
  };
}
