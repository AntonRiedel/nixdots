{ ... }:
{
  # System side: make zsh available and the login shell for anton
  flake.modules.nixos.zsh =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;
      users.users.anton.shell = pkgs.zsh;
      # completions for system packages
      environment.pathsToLink = [ "/share/zsh" ];
    };

  flake.modules.homeManager.zsh =
    { config, ... }:
    {
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        defaultKeymap = "viins";
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        # EXTENDED_GLOB makes '#' a glob char; don't glob flake refs like .#foo
        shellAliases.nix = "noglob nix";
        historySubstringSearch = {
          enable = true;
          searchUpKey = [ "^[[A" "^[OA" ];
          searchDownKey = [ "^[[B" "^[OB" ];
        };

        history = {
          path = "${config.home.homeDirectory}/.config/zsh_history";
          size = 10000;
          save = 10000;
          append = true;
          share = true;
          ignoreAllDups = true;
          ignoreSpace = true;
          ignorePatterns = [
            "ls"
            "ll"
            "cd"
            "cd *"
            "exit"
            "clear"
            "nvim"
            "nvim *"
            "vim"
            "vim *"
            "vi"
            "vi *"
          ];
        };

        initContent = ''
          setopt AUTO_CD EXTENDED_GLOB NO_CASE_GLOB MENU_COMPLETE

          # snappier vi mode switching
          KEYTIMEOUT=1

          # history substring search in vi normal mode
          bindkey -M vicmd 'k' history-substring-search-up
          bindkey -M vicmd 'j' history-substring-search-down

          # cursor shape: block in normal mode, beam in insert mode
          function zle-keymap-select {
            if [[ $KEYMAP == vicmd ]]; then
              echo -ne '\e[2 q'
            else
              echo -ne '\e[6 q'
            fi
          }
          function zle-line-init { echo -ne '\e[6 q' }
          zle -N zle-keymap-select
          zle -N zle-line-init
          preexec() { echo -ne '\e[2 q' }

          # completion: case-insensitive, menu selection, colored
          zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
          zstyle ':completion:*' menu select
          zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"

          # same look as the bash prompt:
          # [user@host] cwd
          # >
          PROMPT=$'%B%F{1}[%F{3}%n%F{2}@%F{28}%m%F{1}]%f %F{5}%~\n> %f%b'
        '';
      };

      programs.zoxide = {
        enable = true;
        enableZshIntegration = true;
      };
    };
}
