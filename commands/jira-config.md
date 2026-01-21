---
description: Configure which projects to show
argument-hint: [add|remove <PROJECT>]
allowed-tools: Bash
---

If no argument provided (empty $ARGUMENTS):
1. Run: `~/bin/jira_acli.sh config-list`
2. Present the configured projects

If argument starts with "add":
1. Extract the project key from $ARGUMENTS (e.g., "add TEL" -> "TEL")
2. Run: `~/bin/jira_acli.sh config-add <PROJECT>`
3. Confirm the project was added

If argument starts with "remove":
1. Extract the project key from $ARGUMENTS (e.g., "remove TEL" -> "TEL")
2. Run: `~/bin/jira_acli.sh config-remove <PROJECT>`
3. Confirm the project was removed

Present the result and confirm the action.
