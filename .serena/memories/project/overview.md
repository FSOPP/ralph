# Ralph – Project Overview

Ralph is an **autonomous AI agent loop framework** (not an application). It repeatedly spawns fresh AI instances (Amp or Claude Code) to implement user stories from a `prd.json` until all are complete.

## Architecture

```
ralph/
├── ralph.sh              # Main bash loop: spawns AI per iteration, detects COMPLETE signal
├── CLAUDE.md             # Prompt template injected into Claude Code on each iteration
├── prompt.md             # Prompt template for Amp
├── prd.json              # Task list (NOT in repo by default – see prd.json.example)
├── prd.json.example      # Example format reference
├── progress.txt          # Append-only learnings log (persists between iterations)
├── skills/
│   ├── prd/SKILL.md      # Claude Code / Amp skill: generates PRDs interactively
│   └── ralph/SKILL.md    # Claude Code / Amp skill: converts PRD markdown → prd.json
├── flowchart/            # React/TypeScript Vite app (interactive visualization)
│   └── src/App.tsx       # Single-file React app using @xyflow/react
└── .claude-plugin/       # Claude Code marketplace plugin manifest
```

## Key Concepts

- **Each iteration = fresh context**: AI sees only git history, `progress.txt`, and `prd.json`
- **Memory between runs**: git commits, `progress.txt`, `prd.json` (passes: true/false)
- **Stop condition**: AI outputs `<promise>COMPLETE</promise>` when all stories pass
- **Archiving**: `ralph.sh` auto-archives `prd.json` + `progress.txt` to `archive/YYYY-MM-DD-feature/` when `branchName` changes

## The Loop (ralph.sh)

1. Checks for branch change → archives old run if needed
2. For each iteration (default 10): runs `amp` or `claude --dangerously-skip-permissions --print`
3. If output contains `<promise>COMPLETE</promise>` → exits 0
4. Otherwise continues to next iteration

## Skills

- `/prd` – Asks 3–5 clarifying questions, generates `tasks/prd-[name].md`
- `/ralph` – Converts PRD markdown to `prd.json` format (stories ordered: schema → backend → UI)
