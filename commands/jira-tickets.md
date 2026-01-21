---
description: View a ticket or list your work
argument-hint: [TICKET-KEY]
model: haiku
allowed-tools: Bash
---

If no argument provided (empty $ARGUMENTS):
1. Run: `~/bin/jira_acli.sh my-tickets` to get tickets assigned to you
2. Run: `~/bin/jira_acli.sh ready-for-work` to get Ready for Work tickets
3. Present results with clickable links for each ticket:
   - Format: **KEY** - Summary
   - URL: `~/bin/jira_acli.sh ticket-url <KEY>` (show as clickable link)
4. Group by: "Assigned to You" and "Ready for Work"
5. Note: Results are filtered by configured projects (see /jira-config)

If ticket key provided:
1. Run: `~/bin/jira_acli.sh view $ARGUMENTS`
2. Get URL: `~/bin/jira_acli.sh ticket-url $ARGUMENTS`
3. Display the URL at the top as a clickable link
4. Parse the JSON output and present:
   - Summary and description
   - Status, assignee, reporter
   - Priority and labels
   - Comments (summarize recent ones)
