# Check shared configuration tools and shell enablement boundaries without project toolchains.
{ home-manager, pkgs }:
let
  inherit (pkgs) lib;
  mkHome =
    enable:
    home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs.system = pkgs.stdenv.hostPlatform.system;
      modules = [
        ../modules/home/shell.nix
        {
          home.username = "shell-test";
          home.homeDirectory = "/home/shell-test";
          home.stateVersion = "26.11";
          crows.shell.enable = enable;
        }
      ];
    };
  enabled = mkHome true;
  disabled = mkHome false;
  env = enabled.config.home.sessionVariables;
  packageNames = map lib.getName enabled.config.home.packages;
  projectTools = [
    "go"
    "gopls"
    "rustc"
    "cargo"
    "rust-analyzer"
  ];
  configurationTools = [
    "lua-language-server"
    "stylua"
    "nil"
    "nixfmt"
    "vscode-langservers-extracted"
    "yaml-language-server"
    "prettier"
  ];
in
{
  shellTools =
    assert lib.all (name: lib.elem name packageNames) configurationTools;
    assert lib.all (
      name: !(lib.elem name (map lib.getName disabled.config.home.packages))
    ) configurationTools;
    pkgs.runCommand "shell-tools-check" { } "touch $out";

  shellDirectories =
    assert !(env ? GOROOT);
    assert !(env ? GOBIN);
    assert lib.all (name: !(lib.elem name packageNames)) projectTools;
    assert !enabled.config.programs.go.enable;
    assert !(disabled.config.home.sessionVariables ? GOPATH);
    assert !(disabled.config.home.sessionVariables ? CARGO_HOME);
    assert !(disabled.config.home.sessionVariables ? NPM_CONFIG_USERCONFIG);
    assert !(disabled.config.home.file ? npmrc);
    pkgs.runCommand "shell-directories-check" { } "touch $out";
}
