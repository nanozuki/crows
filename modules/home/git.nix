{
  clips,
  config,
  lib,
  ...
}:
with lib;
let
  cfg = config.crows.git;
  user = {
    name = "Nanozuki Crows";
    email = "nanozuki.crows@gmail.com";
  };
in
{
  options.crows.git = {
    enable = mkEnableOption "git";
  };
  config = mkIf cfg.enable {
    programs.git = {
      enable = true;
      settings = {
        alias = {
          st = "status";
          df = "difftool";
          ci = "commit -S";
          co = "checkout";
          rb = "rebase -i";
          aa = "add .";
          tg = "tag -s";
          # Structural diffs on demand. Plain `git diff` keeps patch output so
          # scripts, `git apply`, and agents still get a standard format.
          dft = "-c diff.external=difft diff";
          dlog = "-c diff.external=difft log --ext-diff -p";
          dshow = "-c diff.external=difft show --ext-diff";
          tree = "log --all --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr, %ad) %C(bold blue)<%an>%Creset' --abbrev-commit --date=short";
        };
        core = {
          editor = "nvim";
        };
        diff = {
          tool = "nvimdiff";
        };
        "filter \"lfs\"" = {
          clean = "git-lfs clean -- %f";
          smudge = "git-lfs smudge -- %f";
          process = "git-lfs filter-process";
          required = true;
        };
        init = {
          defaultBranch = "main";
        };
        pull = {
          rebase = true;
        };
        push = {
          autoSetupRemote = true;
        };
        sendemail = {
          smtpserver = "smtp.gmail.com";
          smtpuser = "nanozuki.crows@gmail.com";
          smtpencryption = "tls";
          smtpserverport = "587";
        };
        user = user;
      };
      signing = {
        key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDlyirz8SBnqzKPX6kvGX6eoBtFCOK87KTmIVZC7R2N9";
        format = "ssh";
        signByDefault = true;
        signer = mkIf config.crows.one_password.enable (
          clips.darwinOr "/Applications/1Password.app/Contents/MacOS/op-ssh-sign" "op-ssh-sign"
        );
      };
    };
    # Only install `difft`; the git and jj aliases opt into it explicitly.
    programs.difftastic.enable = true;
    programs.lazygit = {
      enable = true;
      settings.git.diffRenderers = [
        {
          type = "extDiff";
          command = "difft --color=always --background={{colorScheme}} --context={{diffContext}}";
        }
      ];
    };
    programs.jujutsu = {
      enable = true;
      settings = {
        user = user;
        aliases.dft = [
          "diff"
          "--tool"
          "difft"
        ];
      };
    };
  };
}
