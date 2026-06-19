# Inline Skill guidance into Prompt files instead of relying on native discovery

Ralph needed the `tdd` and `caveman` Skills' guidance to apply uniformly across all four Tools it supports (`amp`, `claude`, `codex`, `copilot`). Codex and Copilot have no Skill mechanism at all — they only ever read their Prompt file (`AGENTS.md`) — so relying on native Skill discovery would have left two of the four Tools with no TDD or caveman behavior. We inlined each Skill's core guidance directly into all three Prompt files (`CLAUDE.md`, `prompt.md`, `AGENTS.md`) instead, trading single-sourcing for uniform behavior across Tools.

## Considered Options

- **Rely on native Skill discovery** (rejected) — works for Claude Code/Amp via trigger-phrase matching, but Codex/Copilot would get no TDD/caveman behavior since they can't invoke Skills.
- **Inline into all Prompt files** (chosen) — uniform behavior across all four Tools, at the cost of manual sync across three files instead of one.

## Consequences

Future edits to the `tdd` or `caveman` Skill's core workflow text must be manually mirrored into `CLAUDE.md`, `prompt.md`, and `AGENTS.md`, since they're no longer single-sourced for Claude Code/Amp. To limit duplication, the Prompt files reference the TDD Skill's five supporting docs (`tests.md`, `mocking.md`, `deep-modules.md`, `interface-design.md`, `refactoring.md`) by relative path rather than inlining them — relying on all four Tools already being agentic enough to read other repo files (`prd.json`, `progress.txt`) unprompted.
