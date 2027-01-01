{ primaryUser, ... }:

{
  programs = {
    git = {
      enable = true;
      config = {
        user = { inherit (primaryUser) name email; };
      };
    };

    zsh = {
      enable = true;
      autosuggestions.enable = true;
      interactiveShellInit = ''
        autoload -Uz history-search-end
        zle -N history-beginning-search-backward-end history-search-end
        zle -N history-beginning-search-forward-end history-search-end

        # Handle both normal and application cursor keys.
        bindkey '^[[A' history-beginning-search-backward-end
        bindkey '^[[B' history-beginning-search-forward-end
        bindkey '^[OA' history-beginning-search-backward-end
        bindkey '^[OB' history-beginning-search-forward-end
      '';
    };
  };
}
