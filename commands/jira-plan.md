---
description: Plan how to implement a ticket
argument-hint: [TICKET-KEY]
model: opus
allowed-tools: Bash, Write, Read, Glob, Grep, AskUserQuestion, EnterPlanMode
---

FIRST: Check if plan already exists at ~/.claude/plans/jira/<KEY>_PLAN.md
- If plan exists: Read it, then call EnterPlanMode to show in native view
- If no plan: Continue with full flow below

If no ticket key provided:
1. Fetch tickets: `~/bin/jira_acli.sh my-tickets | jq -r '.[:4] | .[] | "\(.key): \(.fields.summary)"'`
2. Use a SINGLE AskUserQuestion call with TWO questions:
   - Question 1: "Which ticket to plan?", header: "Ticket", options: show Key + Summary for top 4 tickets
   - Question 2: "Any context to inform the plan?", header: "Context", options:
     - label: "No context needed", description: "Skip - proceed without extra context"
     - label: "Use recent commits", description: "Use git log to inform planning"
     (User can type custom context in the input field)

Load ticket: `~/bin/jira_acli.sh view <KEY>`

Extract:
1. Description and acceptance criteria
2. Comments (look for design notes and testing results)

Create the plan at ~/.claude/plans/jira/<KEY>_PLAN.md with:
- Summary of ticket requirements
- Developer context (if provided)
- If testing results exist in comments: focus on fixing those issues
- Implementation steps (no code yet)

AFTER CREATING OR FINDING PLAN:
1. Copy plan content to the plan mode file (so EnterPlanMode shows it)
2. Call EnterPlanMode - this displays the plan in Claude's native interactive view
3. User can review the full plan visually
4. Use ExitPlanMode when done - user can accept or request changes

If user rejects plan and wants to recreate: re-run the full flow (fetch ticket, extract info, create new plan).
If user provides feedback: update the plan accordingly.

Do not narrate steps. Execute directly.
