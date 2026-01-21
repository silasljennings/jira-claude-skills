---
description: Configure which projects to show
argument-hint: [add|remove <PROJECT>|reset]
model: haiku
allowed-tools: Bash
---

If no argument provided (empty $ARGUMENTS):
1. Run: `~/bin/jira_acli.sh config-list`
2. Run: `~/bin/jira_acli.sh config-available`
3. IMPORTANT: Display the COMPLETE list of available projects exactly as returned - DO NOT summarize, truncate, or say "534 projects available". Show every single project key in a readable format (e.g., columns or comma-separated).
4. If no more projects available, say "No more projects available to add"

If argument starts with "add":
1. Extract the project key from $ARGUMENTS (e.g., "add PROJ" -> "PROJ")
2. Run: `~/bin/jira_acli.sh config-add <PROJECT>`
3. Confirm the project was added and show these next steps:
   - `/jira-tickets` - View your work in the project
   - `/jira-plan <TICKET_KEY>` - Plan implementation of a specific ticket
   - `/jira-impl <TICKET_KEY>` - Start implementing a ticket

If argument starts with "remove":
1. Extract the project key from $ARGUMENTS (e.g., "remove PROJ" -> "PROJ")
2. Run: `~/bin/jira_acli.sh config-remove <PROJECT>`
3. Confirm the project was removed

If argument is "reset":
1. Run: `~/bin/jira_acli.sh config-reset`
2. Confirm all projects were removed

Present the result and confirm the action.