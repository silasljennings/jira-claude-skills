---
description: Add a comment to a ticket
argument-hint: [TICKET-KEY] [comment text]
allowed-tools: Bash, Read, AskUserQuestion
---

If no ticket key provided:
1. Run `~/bin/jira_acli.sh my-tickets | jq -r '.[:4] | .[] | "\(.key): \(.fields.summary)"'`
2. Use AskUserQuestion to let user select a ticket

AFTER TICKET IS SELECTED/PROVIDED:
Check if implementation plan exists: `ls ~/.claude/plans/jira/<KEY>_PLAN.md 2>/dev/null`

If plan EXISTS and no comment text provided:
Ask user with AskUserQuestion - question: "What type of comment?" with options:
- "Design/Planning" (description: "Share planned approach - not yet implemented")
- "Implementation Complete" (description: "Document what was actually implemented")
- "Write manually" (description: "Type your own comment")

--- IF "Design/Planning" SELECTED ---
- Read the plan file at ~/.claude/plans/jira/<KEY>_PLAN.md
- Generate a concise comment summarizing:
  - Planned approach
  - Key steps to be taken
  - Timeline/resources
- Prefix with "**Design Notes:**" or similar
- Show generated comment for approval before posting

--- IF "Implementation Complete" SELECTED ---
- Read the plan file at ~/.claude/plans/jira/<KEY>_PLAN.md
- Ask user with AskUserQuestion: "Any details about the implementation?" with options:
  - "Implemented as planned" (description: "No deviations from the plan")
  - "Provide details" (description: "Describe what was actually done")
- If "Provide details" or user types via Other: capture their input
- Generate a comment that includes:
  - What was implemented (from plan + user details)
  - Any deviations from original plan (if provided)
  - Testing/validation performed
  - Any follow-up items or notes
- Prefix with "**Implementation Summary:**"
- Show generated comment for approval before posting

--- APPROVAL STEP (for generated comments) ---
Use AskUserQuestion with options:
- "Post comment" (description: "Add this comment to the ticket")
- "Edit" (description: "Type modifications")

--- IF plan does NOT exist or "Write manually" ---
Use AskUserQuestion to ask "What would you like to comment?"

Run: `~/bin/jira_acli.sh comment <KEY> "<BODY>"`
Confirm the comment was added.

Do not narrate steps. Execute directly.
