# prd.json Format

```json
{
  "project": "MyApp",
  "branchName": "ralph/feature-name-kebab-case",
  "description": "Feature description",
  "userStories": [
    {
      "id": "US-001",
      "title": "Story title",
      "description": "As a [user], I want [feature] so that [benefit]",
      "acceptanceCriteria": [
        "Specific verifiable criterion",
        "Typecheck passes"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

## Story Ordering (CRITICAL)

Stories execute in priority order. Dependencies must come first:
1. Schema/database changes (migrations)
2. Server actions / backend logic
3. UI components using backend
4. Aggregation/summary views

## Acceptance Criteria Rules

- Must be **verifiable** (not vague)
- Always include `"Typecheck passes"` in every story
- For UI stories: include `"Verify in browser using dev-browser skill"`
- For logic: include `"Tests pass"`

## Story Size Rule

Each story must be completable in **one context window**. If you can't describe it in 2-3 sentences, split it.
