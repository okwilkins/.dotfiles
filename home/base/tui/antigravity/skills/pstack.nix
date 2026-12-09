{
  pins,
  config,
  lib,
  pkgs,
  ...
}:
let
  src = pins.cursor-plugins;
  pstackDir = "${config.home.homeDirectory}/.gemini/config/plugins/pstack";
  modelsRulePath = "${config.home.homeDirectory}/.gemini/config/rules/pstack-models.md";

  stripFrontmatter =
    content:
    let
      parts = lib.splitString "---\n" content;
    in
    if builtins.length parts >= 3 then lib.concatStringsSep "---\n" (lib.drop 2 parts) else content;

  potetoAgent = pkgs.writeText "poteto-agent.md" ''
    ---
    name: poteto-agent
    description: pstack delegate for a scoped engineering task
    mainAgent: false
    subagent: true
    model: inherit
    inheritMcp: true
    inheritCustomizations: true
    ---

    Read ${pstackDir}/skills/poteto-mode/SKILL.md and its worker.md before
    starting. Apply the principles to the parent's brief; the parent owns
    playbook selection, step tracking, and delegation.
  '';

  commentSickoAgent = pkgs.writeText "comment-sicko.md" ''
    ---
    name: comment-sicko
    description: Read-only pstack reviewer for comments and workaround code
    mainAgent: false
    subagent: true
    model: inherit
    tools:
      - read_file
      - send_message
    inheritMcp: false
    ---

    ${stripFrontmatter (builtins.readFile "${src}/pstack/agents/comment-sicko.md")}
  '';

  adapterRule = pkgs.writeText "pstack-antigravity.md" ''
    ---
    trigger: model_decision
    description: >-
      Adapter instructions for running pstack, poteto-mode, setup-pstack,
      or any pstack skill, playbook, or subagent in Antigravity.
    ---

    # Running pstack skills in Antigravity

    Use these instructions only when running pstack. Read skills, playbooks, `worker.md`, and documentation from `${pstackDir}/`.
    Leave those files unchanged.
    When a skill references another pstack skill (`/name` or "the **name** skill"), read `${pstackDir}/skills/<name>/SKILL.md` directly and follow it.

    - Use `invoke_subagent` for Cursor's `Task`.
      For `generalPurpose`, use `TypeName: "research"` when `readonly: true`, and `TypeName: "self"` otherwise.
      Keep the custom agent names `poteto-agent` and `comment-sicko`.
      Give `comment-sicko` the diff or file paths to review (it is read-only).
      Subagents run in the background and report back automatically; do not poll.
      For `environment: "cloud"`, set `Workspace: "branch"` (or `"share"`). For `environment: "local"`, use `Workspace: "inherit"`.
      To resume an idle subagent when state is costly to move, use `send_message` with its `conversationId`; otherwise spawn a fresh subagent per `poteto-mode`.
      Include `file_attachments` as file paths in `Prompt`.
    - Track playbook steps with `update_steps` (for 3-12 steps; otherwise track in your reply). Use `ask_question` when the user needs to choose between discrete options.
    - Never pass Cursor model slugs (such as `claude-opus-5-5-xhigh-fast` or `gemini-4-neon-xhigh`) to `invoke_subagent`. Its `Model` parameter only accepts `"inherit"`, `"pro"`, `"flash"`, or `"flash_lite"`.
      Map heavy coding/judgment/review roles to `"pro"` or `"inherit"`, routine mechanical roles to `"flash"` or `"inherit"`, and trivial roles to `"flash_lite"`.
      When a panel role (`arena`, `interrogate`) requests distinct vendors, note that `invoke_subagent` selects by tier rather than vendor slug.
    - When running `setup-pstack`, list the available Antigravity `invoke_subagent` model tiers (`inherit`, `pro`, `flash`, `flash_lite`) and ask the user which tier to use per role.
      Save their choices in `${modelsRulePath}` with YAML frontmatter (`trigger: model_decision` and a short `description`).
      Do not write `~/.cursor/rules/pstack-models.mdc`.
      Before starting a subagent, check `${modelsRulePath}` for the role's tier; if absent or unset, omit `Model` (`inherit`).
    - Save new workspace skills in `.agents/skills/<name>/SKILL.md` and global skills in `${config.home.homeDirectory}/.gemini/config/skills/<name>/SKILL.md`.
      Save project rules in `AGENTS.md`, `GEMINI.md`, or `.agents/rules/*.md` (with `trigger:` YAML frontmatter), not `.cursor/rules/*.mdc`.
    - Local conversation transcripts live at `${config.home.homeDirectory}/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/transcript.jsonl`.
    - Name any step you skip because Antigravity lacks a Cursor-specific integration, such as Cursor Bugbot, Cursor Automations (`api2.cursor.sh`), Cursor cloud agent dashboards, or `cursor-team-kit` commands (`control-ui`, `control-cli`; `/deslop` is bundled in `${pstackDir}/skills/deslop`). Use `/browser` for browser verification and `gh` for PR operations.
      If you cannot run a required check, report what remains unverified.
  '';

  pstackPlugin = pkgs.runCommandLocal "pstack-antigravity-plugin" { } ''
    mkdir -p "$out/agents" "$out/rules" "$out/skills"
    ln -s ${src}/pstack/plugin.json "$out/plugin.json"
    ln -s ${src}/pstack/README.md "$out/README.md"
    ln -s ${src}/pstack/LICENSE "$out/LICENSE"
    ln -s ${src}/pstack/assets "$out/assets"
    ln -s ${src}/pstack/docs "$out/docs"
    ln -s ${src}/pstack/skills/* "$out/skills/"
    ln -s ${src}/cursor-team-kit/skills/deslop "$out/skills/deslop"
    ln -s ${potetoAgent} "$out/agents/poteto-agent.md"
    ln -s ${commentSickoAgent} "$out/agents/comment-sicko.md"
    ln -s ${adapterRule} "$out/rules/pstack-antigravity.md"
  '';
in
{
  home.file.".gemini/config/plugins/pstack".source = pstackPlugin;
}
