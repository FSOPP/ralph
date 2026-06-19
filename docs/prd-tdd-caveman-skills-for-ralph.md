# PRD: TDD Implementation + Caveman Communication for Ralph

## Introduction/Overview

Ralph's loop (`ralph.sh`) currently lets an Agent implement each user story however it sees fit, and communicate as verbosely as it wants. This feature makes two behaviors mandatory and uniform across all four supported Tools (`amp`, `claude`, `codex`, `copilot`):

1. Every Iteration's implementation phase follows the TDD red-green-refactor workflow defined in `skills/tdd/SKILL.md`.
2. Every Iteration's transient terminal output uses the caveman ultra-compressed communication style defined in `skills/caveman/SKILL.md`, at `full` intensity — without touching the persistent records (`progress.txt`, commit messages, `prd.json`) that future Iterations and humans rely on.

Since Codex and Copilot have no native Skill-invocation mechanism, this is delivered by inlining each Skill's core guidance directly into the three Prompt files Ralph already uses (`CLAUDE.md`, `prompt.md`, `AGENTS.md`), rather than depending on Claude Code/Amp's native Skill discovery. See `docs/adr/0001-inline-skill-guidance-into-prompt-files.md` for why, and `CONTEXT.md` for resolved terminology (Tool vs. Agent vs. Iteration vs. Skill vs. Prompt file).

## Goals

- Every Iteration, regardless of `--tool`, implements its picked user story via TDD's red-green-refactor loop (one test → one passing implementation → repeat).
- Every Iteration's transient terminal output is caveman-compressed at `full` intensity.
- `progress.txt` entries, commit messages, and `prd.json` remain fully detailed — never compressed.
- The `<promise>COMPLETE</promise>` stop signal is always emitted exactly, never paraphrased or abbreviated.
- `ralph.sh` fails fast with a clear error if `skills/tdd/` or `skills/caveman/` are missing, before starting any Iteration.
- `skills/tdd/` and `skills/caveman/` are committed to the repo so the feature works for any clone, not just the current local checkout.

## User Stories

### US-001: Commit the TDD and caveman skill directories
**Description:** As a developer cloning this repo, I want `skills/tdd/` and `skills/caveman/` to be tracked in git so that Ralph's TDD/caveman behavior works out of the box.

**Acceptance Criteria:**
- [x] `skills/tdd/` (`SKILL.md` + `tests.md`, `mocking.md`, `deep-modules.md`, `interface-design.md`, `refactoring.md`) is committed
- [x] `skills/caveman/SKILL.md` is committed
- [x] `git status` shows neither directory as untracked

### US-002: Inline TDD workflow into all three Prompt files
**Description:** As an Agent running via any `--tool`, I want my Prompt file to instruct me to follow the TDD red-green-refactor workflow during the implementation phase, so that all code I write is test-first — including for Codex/Copilot, which have no Skill mechanism to fall back on.

**Acceptance Criteria:**
- [x] `CLAUDE.md`, `prompt.md`, and `AGENTS.md` each include the TDD workflow (Tracer Bullet → Incremental Loop → Checklist) from `skills/tdd/SKILL.md`, written inline
- [x] Each file references `skills/tdd/tests.md`, `mocking.md`, `deep-modules.md`, `interface-design.md`, and `refactoring.md` by relative path instead of duplicating their content
- [x] The TDD instruction is scoped to the implementation phase (step 5 of the existing task list), not the whole Iteration
- [x] Typecheck/lint passes (n/a for markdown-only change — confirm no existing build step breaks)

### US-003: Inline caveman communication style into all three Prompt files
**Description:** As an Agent in any Iteration, I want instructions to communicate in caveman style (full intensity) for my transient output, while keeping `progress.txt`, commit messages, and `prd.json` fully detailed, and never compressing the stop signal.

**Acceptance Criteria:**
- [ ] `CLAUDE.md`, `prompt.md`, and `AGENTS.md` each include the caveman style guidance (full intensity) from `skills/caveman/SKILL.md`
- [ ] Each file explicitly exempts `progress.txt` entries and `prd.json` notes from compression
- [ ] Each file explicitly states commit messages are written normally (restating the caveman Skill's own "Code/commits/PRs: write normal" boundary for clarity in this context)
- [ ] Each file explicitly states the `<promise>COMPLETE</promise>` stop signal must be emitted exactly, never compressed or paraphrased
- [ ] Typecheck/lint passes (n/a for markdown-only change — confirm no existing build step breaks)

### US-004: Add pre-flight check for skill directories in ralph.sh
**Description:** As someone running `ralph.sh`, I want it to fail immediately with a clear error if `skills/tdd/` or `skills/caveman/` are missing, rather than letting the Agent silently miss the guidance mid-run.

**Acceptance Criteria:**
- [x] `ralph.sh` checks for the existence of `skills/tdd/SKILL.md` and `skills/caveman/SKILL.md` before starting the Iteration loop, for all four `--tool` values
- [x] If either is missing, `ralph.sh` prints a clear error naming the missing path and exits non-zero before any Iteration runs
- [x] Existing behavior (the `AGENTS.md` pre-flight check for Codex/Copilot, archiving, branch tracking) is unchanged
- [x] `bash -n ralph.sh` passes (syntax check); manual run with each `--tool` value confirms the new check fires correctly when a directory is removed and passes when present

### US-005: Update README to document always-on TDD + caveman behavior
**Description:** As a user reading the README, I want to know that Ralph now always implements via TDD and communicates in caveman style, so I'm not surprised by the terse output or the test-first workflow.

**Acceptance Criteria:**
- [ ] README documents that every Iteration implements via TDD (red-green-refactor), regardless of `--tool`
- [ ] README documents that every Iteration's terminal output is caveman-compressed (full intensity), and that `progress.txt`/commits/`prd.json` are unaffected
- [ ] README's Key Files table or prerequisites section lists `skills/tdd/` and `skills/caveman/` as required directories, parallel to the existing `AGENTS.md` requirement callout

## Functional Requirements

- FR-1: `CLAUDE.md`, `prompt.md`, and `AGENTS.md` must each contain the TDD red-green-refactor workflow (Tracer Bullet → Incremental Loop → Checklist) inlined from `skills/tdd/SKILL.md`, scoped to the implementation phase.
- FR-2: `CLAUDE.md`, `prompt.md`, and `AGENTS.md` must each reference `skills/tdd/tests.md`, `mocking.md`, `deep-modules.md`, `interface-design.md`, and `refactoring.md` by relative path rather than duplicating their content.
- FR-3: `CLAUDE.md`, `prompt.md`, and `AGENTS.md` must each contain the caveman communication style guidance at `full` intensity, inlined from `skills/caveman/SKILL.md`.
- FR-4: The caveman instruction in each Prompt file must explicitly exempt `progress.txt` entries, `prd.json` notes, and commit messages from compression.
- FR-5: The caveman instruction in each Prompt file must explicitly require the `<promise>COMPLETE</promise>` stop signal be emitted exactly, never compressed or paraphrased.
- FR-6: `ralph.sh` must check that `skills/tdd/SKILL.md` and `skills/caveman/SKILL.md` exist before starting the Iteration loop, for every `--tool` value, and exit with a clear error if either is missing.
- FR-7: `skills/tdd/` and `skills/caveman/` (and their contents) must be committed to the repository.
- FR-8: `README.md` must document the always-on TDD and caveman behaviors and list `skills/tdd/`/`skills/caveman/` as required directories.

## Non-Goals (Out of Scope)

- No changes to `ralph.sh`'s `--tool` selection logic, archiving logic, or completion-detection logic beyond the new pre-flight check (US-004) — no refactor of existing code.
- No changes to `skills/ralph/SKILL.md`'s PRD-to-`prd.json` conversion rules. "Tests pass" already covers the verifiable outcome; TDD methodology itself isn't added as a `prd.json` acceptance criterion since it isn't independently verifiable by a future Agent (it can check that tests pass, not how they were written).
- No new `--tool`-style CLI flag to toggle TDD or caveman on/off — both are always-on for every Iteration, per the feature request.
- No caveman intensity beyond `full` (no `lite`/`ultra`/`wenyan-*` exposed).
- No new Claude Code subagent types — "Agent" in this PRD always means the Tool's running process, not a Task-tool subagent (see `CONTEXT.md`).

## Design Considerations

N/A — no UI changes; this is a CLI/prompt-file/documentation feature.

## Technical Considerations

- All four Tools (`amp`, `claude`, `codex`, `copilot`) are agentic CLIs with file-read access, so relative-path references to `skills/tdd/*.md` from a Prompt file are expected to resolve the same way each Tool already reads `prd.json`/`progress.txt` unprompted.
- `skills/tdd/` and `skills/caveman/` are currently untracked in git (confirmed via `git status` at PRD time) — US-001 must land before or alongside the Prompt file changes in US-002/US-003, otherwise the path references point to files that don't exist for other clones.
- See `docs/adr/0001-inline-skill-guidance-into-prompt-files.md` for why guidance is inlined rather than relying on native Skill discovery.
- See `CONTEXT.md` for resolved terminology (Tool vs. Agent vs. Iteration vs. Skill vs. Prompt file).

## Success Metrics

- 100% of Iterations across all four Tools follow the TDD workflow during implementation (verified via `progress.txt` entries describing test-first work).
- 100% of Iterations' transient stdout is caveman-compressed, with zero loss of detail in `progress.txt`/commits/`prd.json` (spot-checked across several Iterations).
- Zero false-negative stop-condition failures caused by a compressed or paraphrased completion signal.

## Open Questions

None — all ambiguities were resolved during the grill-with-docs interview prior to this PRD (see `CONTEXT.md`'s "Flagged ambiguities" for the two terminology resolutions: Agent vs. subagent, Session vs. Iteration).
