---
description: Configure which projects to show
argument-hint: [add|remove <PROJECT>|reset]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

If no argument provided (empty $ARGUMENTS):
1. Run: `~/bin/jira_acli.sh config-list`
2. Run: `~/bin/jira_acli.sh config-available`
3. IMPORTANT: Display the COMPLETE list of available projects exactly as returned - DO NOT summarize, truncate, or say "534 projects available". Show every single project key in a readable format (e.g., columns or comma-separated).
4. If no more projects available, say "No more projects available to add"

If argument starts with "add":
1. Extract the project key from $ARGUMENTS (e.g., "add PROJ" -> "PROJ")
2. Run: `~/bin/jira_acli.sh config-add <PROJECT>`
3. Confirm the project was added
4. Run: `~/bin/jira_acli.sh config-list` to get all configured projects
5. Use AskUserQuestion to ask which project to set as active:
   - question: "Which project should be active?"
   - header: "Active"
   - options: List all configured projects (the newly added one + any existing ones)
6. Run: `~/bin/jira_acli.sh project-set <SELECTED_PROJECT>`
7. Confirm and show these next steps:
   - `/jira-tickets` - View your work in the project
   - `/jira-plan <TICKET_KEY>` - Plan implementation of a specific ticket
   - `/jira-impl <TICKET_KEY>` - Start implementing a ticket

If argument starts with "remove":
1. Extract the project key from $ARGUMENTS (e.g., "remove PROJ" -> "PROJ")
2. Run: `~/bin/jira_acli.sh config-remove <PROJECT>`
3. Confirm the project was removed
4. Run: `~/bin/jira_acli.sh config-list` to get remaining projects
5. If projects remain, use AskUserQuestion to ask which should be active:
   - question: "Which project should be active?"
   - header: "Active"
   - options: List remaining configured projects
6. If a project is selected, run: `~/bin/jira_acli.sh project-set <SELECTED_PROJECT>`
7. If no projects remain, inform user they need to add a project with `/jira-config add <PROJECT>`

If argument is "reset":
1. Run: `~/bin/jira_acli.sh config-reset`
2. Confirm all projects were removed
3. Inform user they need to add a project with `/jira-config add <PROJECT>`

Present the result and confirm the action.