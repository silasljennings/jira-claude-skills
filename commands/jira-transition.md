---
description: Change a ticket's status
argument-hint: [TICKET-KEY] [status]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

If no ticket key provided (empty $ARGUMENTS):
1. Run `~/bin/jira_acli.sh my-tickets` to get recent tickets
2. Use a SINGLE AskUserQuestion call with TWO questions:
   - Question 1: "Which ticket?" - show Key + Summary for top 4 tickets
   - Question 2: "Which status?" - show common statuses: "In Progress", "Testing", "Done", "Blocked"

If only ticket key provided (no status):
1. Use AskUserQuestion to ask for status with common options

Execute: `~/bin/jira_acli.sh transition <KEY> <STATUS>`

After transition:
- Get URL: `~/bin/jira_acli.sh ticket-url <KEY>`
- Display: "**KEY** transitioned to <STATUS>"
- Show the clickable URL
