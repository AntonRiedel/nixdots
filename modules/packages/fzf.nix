{ ... }:
{
  flake.modules.homeManager.fzf =
    { ... }:
    {
      programs.fzf = {
        enable = true;
        enableBashIntegration = true;
        enableZshIntegration = true;
        changeDirWidget = {
          command = "fd --type d";
          options = [ "--preview 'tree -C {} | head -200'" ];
        };
        fileWidget = {
          command = "fd --type f";
          options = [ "--preview 'head {}'" ];
        };
        historyWidget.options = [
          "--sort"
          "--exact"
        ];
        defaultCommand = "fd --type f";
        defaultOptions = [
          "--height 40%"
          "--border"
        ];
      };
    };
}
