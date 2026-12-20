{ config, pkgs, ... }: {
  imports = [
    ./modules/nixvim.nix
    ./modules/fcitx5.nix
    ./modules/sidra.nix
    ./modules/git.nix
    ./modules/hypr/hyprland.nix
    ./modules/waybar/waybar.nix
  ];

  home.username = "hp";
  home.homeDirectory = "/home/hp";
  home.stateVersion = "26.11";
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/state/nix/profiles/home-manager/home-path/bin"
  ];

  home.file.".config/nvf/snippets/cpp.lua".source = ./snippets/cpp.lua;

  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    theme = "glue_pro_blue";
    font = "Iosevka Nerd Font 12";
    extraConfig = {
      modi = "drun,run,window";
      show-icons = true;
    };
  };

  programs.zsh = {
    shellAliases = {
      rebuild-home = "home-manager switch --flake ~/nixos-config/#hp@nixos";
      rebuild-sys = "sudo nixos-rebuild switch --flake ~/nixos-config/#nixos";
    };
    enable = true;
    initContent = ''
      export EDITOR="nvim"
      export VISUAL="nvim"
      bindkey '^H' backward-kill-word

      function build() {
        local source="main.cpp" input_file="" output_file="" binary="" compile_only=false source_set=false
        local -a run_args=()

        while (( $# )); do
          case "$1" in
            -h|--help)
              print 'Usage: build [source.cpp] [-i input-file] [-o output-file] [-b binary] [--compile-only] [-- program-args...]'
              print 'Compiles with debug checks and sanitizers, then runs the program with terminal I/O by default.'
              return 0
              ;;
            -i|--input)
              if (( $# < 2 )); then print -u2 'build: -i requires a file'; return 2; fi
              input_file="$2"
              shift 2
              ;;
            -o|--output)
              if (( $# < 2 )); then print -u2 'build: -o requires a file'; return 2; fi
              output_file="$2"
              shift 2
              ;;
            -b|--binary)
              if (( $# < 2 )); then print -u2 'build: -b requires a path'; return 2; fi
              binary="$2"
              shift 2
              ;;
            --compile-only)
              compile_only=true
              shift
              ;;
            --)
              shift
              run_args=("$@")
              break
              ;;
            -* )
              print -u2 "build: unknown option: $1"
              print -u2 'Use build --help for usage.'
              return 2
              ;;
            *)
              if [[ "$source_set" == true ]]; then
                print -u2 'build: provide only one source file'
                return 2
              fi
              source="$1"
              source_set=true
              shift
              ;;
          esac
        done

        if [[ ! -f "$source" ]]; then
          print -u2 "build: source file not found: $source"
          return 2
        fi
        if [[ -n "$input_file" && ! -r "$input_file" ]]; then
          print -u2 "build: input file is not readable: $input_file"
          return 2
        fi
        if [[ -z "$binary" ]]; then
          mkdir -p .build || return
          binary=".build/''${source:t:r}"
        fi
        if [[ "$binary" != /* && "$binary" != */* ]]; then
          binary="./$binary"
        fi

        print -u2 "build: compiling $source -> $binary"
        command "''${CXX:-g++}" \
          -std=c++23 -O0 -g3 -ggdb \
          -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wsign-conversion \
          -Wformat=2 -Wnull-dereference -Wdouble-promotion -Wimplicit-fallthrough \
          -D_GLIBCXX_DEBUG -D_GLIBCXX_ASSERTIONS \
          -fsanitize=address,undefined -fno-omit-frame-pointer \
          "$source" -o "$binary" || return $?

        [[ "$compile_only" == true ]] && return 0
        print -u2 "build: running $binary"
        if [[ -n "$input_file" && -n "$output_file" ]]; then
          command "$binary" "''${run_args[@]}" < "$input_file" > "$output_file"
        elif [[ -n "$input_file" ]]; then
          command "$binary" "''${run_args[@]}" < "$input_file"
        elif [[ -n "$output_file" ]]; then
          command "$binary" "''${run_args[@]}" > "$output_file"
        else
          command "$binary" "''${run_args[@]}"
        fi
      }

      function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        command yazi "$@" --cwd-file="$tmp"
        IFS= read -r -d ''' cwd < "$tmp"
        [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
        command rm -f -- "$tmp"
      }

      function home-manager() {
        local has_flake=false
        for arg in "$@"; do
          if [[ "$arg" == "--flake" || "$arg" == "-f" || "$arg" == --flake=* ]]; then
            has_flake=true
            break
          fi
        done

        if [[ "$has_flake" == false ]]; then
          command home-manager --flake "/home/hp/nixos-config#hp@nixos" "$@"
        else
          command home-manager "$@"
        fi
      }


    '';
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
    };
  };

  programs.mpv.enable = true;
  programs.sidra.enable = true;
  programs.git = {
    enable = true;
    settings.credential.helper = "!${pkgs.gh}/bin/gh auth git-credential";
  };
  programs.obs-studio.enable = true;
  programs.discord.enable = true;

  home.packages = [ pkgs.yazi pkgs.gh ];

  programs.kitty = {
    enable = true;
    font = {
      name = "Iosevka Nerd Font";
      size = 15;
    };
    themeFile = "Catppuccin-Mocha";
    settings = {
      confirm_os_window_close = 0;
      background_opacity = "0.85";
      cursor_shape = "beam";
      enable_audio_bell = false;
      scrollback_lines = 10000;
      paste_actions = "no-op";
      shell = "${pkgs.zsh}/bin/zsh";
    };

  };

}
