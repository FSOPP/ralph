# Flowchart App (flowchart/)

Interactive visualization of the Ralph workflow. Built with React + Vite + TypeScript.

## Stack

- React 19
- @xyflow/react ^12.10.0 (ReactFlow)
- Vite 7 with `@vitejs/plugin-react`
- TypeScript ~5.9
- ESLint 9 + typescript-eslint + react-hooks + react-refresh

## Commands

```bash
cd flowchart
npm install
npm run dev      # Start dev server
npm run build    # tsc -b && vite build
npm run lint     # eslint .
npm run preview  # Preview production build
```

## App Structure (flowchart/src/App.tsx)

Single-file React app with:
- `allSteps[]` – 10 workflow steps with id, label, description, phase
- `notes[]` – sticky notes that appear at specific step counts
- `phaseColors` – color map for 4 phases: setup, loop, decision, done
- `CustomNode` / `NoteNode` – custom ReactFlow node components
- `App` component – manages `visibleCount` state, Next/Prev/Reset controls
- Node positions hardcoded in `positions` object; user drag positions stored in `nodePositions` ref

## Key Pattern

Nodes/edges are recreated on each step change (not mutated). Visibility is controlled via CSS `opacity` + `pointerEvents` for smooth fade-in animation.
