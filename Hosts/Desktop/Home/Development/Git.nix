# Git identity and GitHub credentials.
{ pkgs, lib, ... }:

{
  home.packages = [ pkgs.git pkgs.gh ];

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "999avelyzzzz";
        email = "252095466+999avelyzzzz@users.noreply.github.com";
      };

      init.defaultBranch = "main";
      pull.rebase = false;
      push.autoSetupRemote = true;
      core.editor = "nvim";

      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      credential."https://gist.github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
    };
  };

  # Configure git to use gh as credential helper by default (equivalent to
  # `gh auth setup-git`), so pushes/pulls to GitHub use the logged-in account.
  home.activation.ghSetupGit = lib.hm.dag.entryAfter ["writeBoundary"] ''
    ${pkgs.gh}/bin/gh auth setup-git || true
  '';
}
