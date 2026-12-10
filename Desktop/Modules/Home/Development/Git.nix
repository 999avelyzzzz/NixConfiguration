# Git identity and GitHub credentials.
{ pkgs, ... }:

{
  home.packages = [ pkgs.git pkgs.gh ];

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "denis";
        # GitHub noreply address of the 5aether account.
        email = "186336097+5aether@users.noreply.github.com";
      };

      init.defaultBranch = "main";
      pull.rebase = false;
      push.autoSetupRemote = true;
      core.editor = "nvim";

      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      credential."https://gist.github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
    };
  };
}
