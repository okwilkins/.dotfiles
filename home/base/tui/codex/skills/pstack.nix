{
  pins,
  config,
  lib,
  pkgs,
  ...
}:
let
  src = pins.cursor-plugins;
  codexDir = "${config.home.homeDirectory}/.codex";
  pstackDir = "${codexDir}/pstack";
  modelsFilePath = "${codexDir}/pstack-models.md";
  tomlFormat = pkgs.formats.toml { };

  stripFrontmatter =
    content:
    let
      parts = lib.splitString "---\n" content;
    in
    if builtins.length parts >= 3 then lib.concatStringsSep "---\n" (lib.drop 2 parts) else content;

  pstack = pkgs.runCommandLocal "pstack-codex" { } ''
    mkdir -p "$out/skills"
    for item in ${src}/pstack/*; do
      name="$(basename "$item")"
      if [ "$name" != "skills" ]; then
        ln -s "$item" "$out/$name"
      fi
    done
    ln -s ${src}/pstack/skills/* "$out/skills/"
    ln -s ${src}/cursor-team-kit/skills/deslop "$out/skills/deslop"
  '';

  pstackSkills = pkgs.runCommandLocal "pstack-codex-skills" { } ''
    mkdir -p "$out"
    ln -s ${src}/pstack/skills/* "$out/"
    ln -s ${src}/cursor-team-kit/skills/deslop "$out/deslop"
  '';

  potetoAgent = tomlFormat.generate "poteto-agent.toml" {
    name = "poteto-agent";
    description = "pstack delegate for a scoped engineering task";
    developer_instructions = ''
      Read ${pstackDir}/skills/poteto-mode/SKILL.md and its worker.md before
      starting. Apply the principles to the parent's brief; the parent owns
      playbook selection, plan tracking, and delegation.
    '';
  };

  commentSickoAgent = tomlFormat.generate "comment-sicko.toml" {
    name = "comment-sicko";
    description = "Read-only pstack reviewer for comments and workaround code";
    sandbox_mode = "read-only";
    developer_instructions = ''
      Do not edit files. Review only the files or diff supplied by the parent and report findings only.

      ${stripFrontmatter (builtins.readFile "${src}/pstack/agents/comment-sicko.md")}
    '';
  };
in
{
  programs.codex = {
    skills = pstackSkills;

    context = ''
      # Running pstack skills in Codex

      Use these instructions only when running pstack. Read skills, playbooks, `worker.md`, and documentation from `${pstackDir}/`.
      Leave those files unchanged.
      In prompts, invoke skills with `$name` (for example `$poteto-mode`, `$deslop`, `$setup-pstack`).
      When a skill references another pstack skill (`/name` or "the **name** skill"), read `${pstackDir}/skills/<name>/SKILL.md` directly and follow it.

      - Use `spawn_agent` for Cursor's `Task` (along with `wait`, `send_input` / `followup_task`, and `close_agent` from the active multi-agent backend).
        For `generalPurpose`, use `agent_type: "explorer"` when `readonly: true`, and `agent_type: "worker"` (or `"default"`) otherwise.
        Keep the custom agent names `poteto-agent` and `comment-sicko`.
        Give `comment-sicko` the diff or file paths to review, tell it not to edit files, and check `git status` afterward if needed.
        For `environment: "cloud"`, use an isolated git worktree when parallel isolated edits are needed; for `environment: "local"`, work in the current workspace.
        To resume an idle subagent when state is costly to move, send a follow-up to its agent ID or task name; otherwise spawn a fresh subagent per `poteto-mode`.
        Include `file_attachments` as file paths in the subagent message.
      - Track playbook steps with `update_plan` (or in your reply when unavailable). Use `request_user_input` when the user needs to choose between discrete options.
      - Never pass Cursor model slugs (such as `claude-opus-5-5-xhigh-fast` or `gemini-4-neon-xhigh`) to `spawn_agent`. Use Codex model slugs from the session's model catalog, or omit `model` and `reasoning_effort` to inherit the parent session's model.
        When a panel role (`arena`, `interrogate`) requests distinct vendors, note that Codex runs OpenAI/configured-provider models and say if all reviewers use the same model or vendor.
      - When running `setup-pstack`, list the available Codex models and reasoning efforts (`low`, `medium`, `high`, `xhigh`) and ask the user which model and reasoning effort (or `inherit-parent`) to use per role.
        Save their choices as plain Markdown in `${modelsFilePath}`.
        Do not write `~/.cursor/rules/pstack-models.mdc`.
        Before starting a subagent, check `${modelsFilePath}` for the role's model and reasoning effort; if absent or set to `inherit-parent` / `auto`, omit `model` and `reasoning_effort` so the subagent inherits the session model.
      - Save new workspace skills in `.codex/skills/<name>/SKILL.md` (or `.agents/skills/<name>/SKILL.md`) and global skills in `${codexDir}/skills/<name>/SKILL.md`.
        Save project rules in `AGENTS.md`, not `.cursor/rules/*.mdc`.
      - Local session transcripts live under `${codexDir}/sessions/`.
      - Name any step you skip because Codex lacks a Cursor-specific integration, such as Cursor Bugbot, Cursor Automations (`api2.cursor.sh`), Cursor cloud agent dashboards, or `cursor-team-kit` commands (`control-ui`, `control-cli`; `deslop` is bundled in `${pstackDir}/skills/deslop`). Use `gh` for PR operations.
        If you cannot run a required check, report what remains unverified.
    '';
  };

  home.file = {
    ".codex/pstack".source = pstack;
    ".codex/agents/poteto-agent.toml".source = potetoAgent;
    ".codex/agents/comment-sicko.toml".source = commentSickoAgent;
  };
}
