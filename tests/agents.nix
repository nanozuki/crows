{ home-manager, pkgs }:
let
  inherit (pkgs) lib;
  agentsModule = ../modules/home/agents.nix;
  skillsRoot = ../configs/agents/skills;

  mkHome =
    agents:
    home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        agentsModule
        {
          home.username = "agent-test";
          home.homeDirectory = "/home/agent-test";
          home.stateVersion = "26.11";
          crows.agents = agents;
        }
      ];
    };

  integrated = mkHome {
    claude = true;
    codex = true;
    pi = true;
    antigravity = true;
    skillSources.local = skillsRoot;
    skills = {
      review-github-pr = "crows";
      handoff = "local";
    };
  };
  empty = mkHome {
    claude = true;
  };
  antigravityOnly = mkHome {
    antigravity = true;
    skills.review-github-pr = "crows";
  };
  disabled = mkHome {
    skills.missing = "missing-source";
  };
  invalidSource = builtins.tryEval (
    builtins.deepSeq
      (mkHome {
        pi = true;
        skills.missing = "missing-source";
      }).activationPackage.drvPath
      true
  );
  invalidDirectory = builtins.tryEval (
    builtins.deepSeq
      (mkHome {
        codex = true;
        skillSources.files = ../configs/agents;
        skills."AGENTS.md" = "files";
      }).activationPackage.drvPath
      true
  );

  expectedSkillFiles = [
    "claude_skill_review-github-pr"
    "codex_skill_review-github-pr"
    "pi_skill_review-github-pr"
    "claude_skill_handoff"
    "codex_skill_handoff"
    "pi_skill_handoff"
    "antigravity_skill_review-github-pr"
    "antigravity_skill_handoff"
  ];
  files = integrated.config.home.file;
in
{
  module =
    assert lib.all (name: builtins.hasAttr name files) expectedSkillFiles;
    assert files.claude_skill_review-github-pr.source == "${skillsRoot}/review-github-pr";
    assert files.pi_skill_handoff.source == "${skillsRoot}/handoff";
    assert lib.elem pkgs.claude-code integrated.config.home.packages;
    assert lib.elem pkgs.codex integrated.config.home.packages;
    assert lib.elem pkgs.pi-coding-agent integrated.config.home.packages;
    assert lib.elem pkgs.antigravity-cli integrated.config.home.packages;
    assert lib.elem pkgs.antigravity-cli antigravityOnly.config.home.packages;
    assert
      builtins.attrNames antigravityOnly.config.home.sessionVariables
      == builtins.attrNames disabled.config.home.sessionVariables;
    assert
      builtins.attrNames antigravityOnly.config.home.file
      == builtins.attrNames (
        disabled.config.home.file
        // {
          antigravity_config = null;
          antigravity_skill_review-github-pr = null;
        }
      );
    assert antigravityOnly.config.home.file.antigravity_config.target == ".gemini/config/AGENTS.md";
    assert
      antigravityOnly.config.home.file.antigravity_skill_review-github-pr.target
      == ".gemini/antigravity-cli/skills/review-github-pr";
    assert !(lib.elem pkgs.antigravity-cli empty.config.home.packages);
    assert lib.elem pkgs.claude-code empty.config.home.packages;
    assert !(lib.elem pkgs.codex empty.config.home.packages);
    assert !(lib.elem pkgs.pi-coding-agent empty.config.home.packages);
    assert empty.config.home.sessionVariables ? CLAUDE_CONFIG_DIR;
    assert !(empty.config.home.sessionVariables ? CODEX_HOME);
    assert !(empty.config.home.sessionVariables ? PI_CODING_AGENT_DIR);
    assert lib.all (
      file:
      !(
        lib.hasPrefix ".config/codex/" file.target
        || lib.hasPrefix ".config/pi/" file.target
        || lib.hasPrefix ".gemini/" file.target
      )
    ) (builtins.attrValues empty.config.home.file);
    assert !(empty.config.home.file ? claude_skill_review-github-pr);
    assert disabled.activationPackage.drvPath != "";
    assert !invalidSource.success;
    assert !invalidDirectory.success;
    pkgs.runCommand "agents-module-check" { } "touch $out";
}
