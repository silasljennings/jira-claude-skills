---
description: Search for tickets
argument-hint: [JQL-query]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

If no JQL provided:
1. Use AskUserQuestion with common search options:
   - "My open tickets"
   - "Ready for Work"
   - "Recently updated"
   - "Other (custom JQL)"

Run the appropriate search and present results with clickable links:
- Format: **KEY** - Summary
- URL: `~/bin/jira_acli.sh ticket-url <KEY>` (show as clickable link)
- Also show: Status, Assignee
