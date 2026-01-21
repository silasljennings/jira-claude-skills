---
description: Create a new ticket
argument-hint: [PROJECT-KEY]
allowed-tools: Bash, AskUserQuestion
---

NOTE: Requires `~/bin/jira_acli.sh create` command or Jira API access.

1. GET PROJECT/TEAM:
If no project key provided:
- Get configured projects: `~/bin/jira_acli.sh config-list 2>/dev/null`
- Use AskUserQuestion to let user select a project
- If no projects configured, ask user to type project key via Other

2. GET TICKET DETAILS:
Use AskUserQuestion with multiple questions per call (max 4) to show grouped format:

**Batch 1** (ask all 4 together in single AskUserQuestion call):
- question: "What is the ticket title/summary?", header: "Title", options:
  - "Auto-generate" (description: "Generate from conversation context")
  (User types custom title in the input field)
- question: "Description detail level?", header: "Description", options:
  - "Brief" (description: "Short description")
  - "Detailed" (description: "Full details with acceptance criteria")
- question: "Issue type?", header: "Type", options:
  - "Story" (description: "User story or feature")
  - "Task" (description: "Internal work item")
  - "Bug" (description: "Defect or issue")
- question: "Story points estimate?", header: "Points", options:
  - "1" (description: "Trivial - few hours")
  - "2" (description: "Small - half day")
  - "3" (description: "Medium - 1-2 days")
  - "5" (description: "Large - 3-5 days")

**Batch 2** (ask both together in single AskUserQuestion call):
- question: "Initial status?", header: "Status", options:
  - "Ready for Work" (description: "Backlog, ready to start")
  - "In Progress" (description: "Currently being worked on")
  - "Testing" (description: "Ready for QA")
- question: "Assign to?", header: "Assignee", options:
  - "Me" (description: "Assign to current user")
  - "Unassigned" (description: "Leave unassigned")
  (User can type username in the input field)

3. CREATE TICKET:
Run: `~/bin/jira_acli.sh create <PROJECT> --summary "<TITLE>" --description "<DESC>" --type "<TYPE>" --points <POINTS>`

If create command not available, show the user the JSON payload they would need:
```
{
  "fields": {
    "project": {"key": "<PROJECT>"},
    "summary": "<TITLE>",
    "description": "<DESC>",
    "issuetype": {"name": "<TYPE>"},
    "customfield_XXXXX": <POINTS>
  }
}
```

4. SET STATUS (if not default):
If status is not "Ready for Work":
- Run: `~/bin/jira_acli.sh transition <KEY> "<STATUS>"`

5. ASSIGN (if specified):
If assignee is "Me":
- Run: `~/bin/jira_acli.sh assign <KEY> me`
If assignee is specific user:
- Run: `~/bin/jira_acli.sh assign <KEY> "<USERNAME>"`

6. CONFIRM AND SHOW LINK:
- Get URL: `~/bin/jira_acli.sh ticket-url <KEY>`
- Display: "Created **KEY**: <Summary>"
- Show the clickable URL
- Ask if user wants to open in browser: `open "$(~/bin/jira_acli.sh ticket-url <KEY>)"`
- Ask if user wants to create an implementation plan for this ticket.

Do not narrate steps. Execute directly.
