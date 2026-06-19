# Ralph

Ralph is an autonomous coding agent loop: a script (`ralph.sh`) that repeatedly invokes a chosen AI CLI Tool to implement one user story at a time from a PRD, until all stories pass.

## Language

**Tool**:
One of the four AI CLI programs Ralph can drive — `amp`, `claude`, `codex`, `copilot` — selected via the `--tool` flag.
_Avoid_: Agent (when referring to the program choice itself)

**Agent**:
The running instance of a Tool during one Iteration — the thing that actually reads instructions and does the work, matching `AGENTS.md`'s framing ("You are an autonomous coding agent").
_Avoid_: Claude Code subagent (a Task-tool agent type like `coder`/`tester` — not what Ralph means by "Agent")

**Iteration**:
One full pass of Ralph's loop: a single headless invocation of a Tool, working on exactly one user story, then exiting. Each Iteration is a fresh process with no memory of prior Iterations except what's recorded in `progress.txt`, `prd.json`, and git history.
_Avoid_: Session (implies conversational continuity that doesn't exist here)

**Prompt file**:
The static instruction file a Tool reads at the start of an Iteration: `prompt.md` (Amp), `CLAUDE.md` (Claude Code), `AGENTS.md` (Codex and Copilot, shared).
_Avoid_: Skill

**Skill**:
A `SKILL.md`-based capability that Claude Code and Amp can discover and invoke autonomously (matching a trigger phrase) or that a human can invoke explicitly (`/name`). Codex and Copilot have no equivalent mechanism — they only ever read their Prompt file.
_Avoid_: Agent, Prompt file

**Implementation phase**:
Step 5 of the 10-step task list in a Prompt file — where the Agent writes code for the one user story it picked. Distinct from story selection, quality checks, and committing.

## Relationships

- An **Iteration** runs exactly one **Tool**, which becomes the **Agent** for that Iteration.
- An **Agent** reads its **Prompt file** at the start of an Iteration; for Claude Code/Amp it may then also invoke a **Skill**.
- A **Prompt file** can carry a **Skill**'s guidance directly (inlined) or point to it by relative path — Codex/Copilot can only follow the latter via their own file-reading, since they can't invoke Skills natively.

## Flagged ambiguities

- "Agent" was used ambiguously during a feature interview — could mean "the Tool's running process" or "a Claude Code Task-tool subagent type" (e.g. `coder`, `tester`). Resolved: in Ralph's context, "Agent" always means the former.
- "Session" (used in a feature request as "active for each session") was resolved to mean **Iteration**. Ralph has no concept of a multi-turn session; each Iteration is a fresh, independent process.

## Example dialogue

> **Dev:** "Should the caveman Skill compress the whole session's output?"
> **PM:** "There's no session — each Iteration is a fresh Agent process. It compresses one Iteration's transient stdout, not `progress.txt`, which is the only thing that persists across Iterations."
