{ pkgs, ... }:
{
  # See full reference at https://devenv.sh/reference/options/

  # https://devenv.sh/languages/
  languages = {
    nix = {
      enable = true;
      lsp.package = pkgs.nixd;
    };
  };

  # https://devenv.sh/packages/
  # https://search.nixos.org/packages
  packages = with pkgs; [
    gh # https://cli.github.com/ # GitHub CLI tool
    git # https://git-scm.com/ # Distributed version control system
    git-cliff # https://github.com/orhun/git-cliff + https://git-cliff.org/docs/ # Highly customizable Changelog Generator
    gnupg # https://gnupg.org/ # Modern release of the GNU Privacy Guard, a GPL OpenPGP implementation
    go-task # https://taskfile.dev/ # Task runner / simpler Make alternative written in Go
    sbomnix # https://github.com/tiiuae/sbomnix # Utilities to help with software supply chain challenges on nix targets
  ];

  git-hooks.hooks = {
    # Basics
    gitlint.enable = true;
    no-commit-to-branch.enable = true;
    trim-trailing-whitespace.enable = true;

    # Avoid unintentional leeks (is it overkill? sure. do we trim the list? heck no.)
    detect-aws-credentials.enable = true;
    detect-private-keys.enable = true;
    gitleaks.enable = true;
    ripsecrets.enable = true;
    trufflehog.enable = true;

    # Keep nix files nice and tidy
    deadnix.enable = true;
    nixfmt.enable = true;
    shellcheck.enable = true;
    statix.enable = true;

    # Keep Github Actions nice and tidy
    actionlint.enable = true;
    zizmor.enable = true;

    # Additional formatters
    markdownlint = {
      enable = true;
      settings.configuration = {
        MD013 = {
          line_length = 120;
        };
        MD033 = false;
        MD034 = false;
      };
    };
    yamllint = {
      enable = true;
      settings.configuration = ''
        extends: relaxed
        rules:
          line-length:
            max: 180
      '';
    };
  };

  enterShell = ''
    # Do nothing
  '';

  enterTest = ''
    # Do nothing
  '';
}
