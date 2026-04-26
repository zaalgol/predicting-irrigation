---
name: fix-issue
description: Inspect a coding issue, plan it, implement the smallest safe fix, review the result, run validation, and summarize the outcome.
---

# Fix Issue

When invoked, follow this workflow:

1. Restate the issue briefly.
2. Use the planner agent to inspect the codebase and produce a short plan.
3. Implement the approved plan using the implementer agent.
4. Use the reviewer agent to review the result.
5. Ensure relevant validation has run.
6. Summarize:
   - files changed
   - what was fixed
   - validation performed
   - risks or follow-up

## Rules
- Prefer small and reviewable changes
- Follow existing patterns in the repo
- Do not modify unrelated files
- If the request is ambiguous, state the assumption made
- If tests cannot be run, say so clearly

## Output format

### Issue
- ...

### Plan
- ...

### Changes made
- ...

### Review findings
- ...

### Validation
- ...

### Risks / follow-up
- ...