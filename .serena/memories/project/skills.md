# Ralph Skills

Two user-invocable skills in `skills/` directory, also available via Claude Code marketplace.

## /prd skill (skills/prd/SKILL.md)

Generates PRDs interactively:
1. Asks 3–5 clarifying questions with lettered options (user can reply "1A, 2C, 3B")
2. Questions focus on: problem/goal, core functionality, scope, success criteria
3. Saves to `tasks/prd-[feature-name].md`

PRD sections: Introduction, Goals, User Stories (with acceptance criteria), Functional Requirements, Non-Goals, Design/Technical Considerations, Success Metrics, Open Questions.

## /ralph skill (skills/ralph/SKILL.md)

Converts PRD markdown → `prd.json`:
- Checks if existing `prd.json` has different `branchName` → archives it first
- Validates: story size, dependency order, verifiable criteria
- Always adds "Typecheck passes" to every story
- Adds "Verify in browser using dev-browser skill" to UI stories
- `branchName` format: `ralph/feature-name-kebab-case`

## Claude Code Marketplace

Plugin manifest at `.claude-plugin/plugin.json`. Install via:
```bash
/plugin marketplace add snarktank/ralph
/plugin install ralph-skills@ralph-marketplace
```

## Global Install

```bash
# Amp
cp -r skills/prd ~/.config/amp/skills/
cp -r skills/ralph ~/.config/amp/skills/

# Claude Code
cp -r skills/prd ~/.claude/skills/
cp -r skills/ralph ~/.claude/skills/
```
