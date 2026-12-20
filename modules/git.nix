{ pkgs, inputs, ... }: {
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "masara";
        email = "ooua814@gmail.com";
      };
    };
    lfs.enable = true;
  };
}
