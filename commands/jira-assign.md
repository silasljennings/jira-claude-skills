---
description: Assign a ticket
argument-hint: [TICKET-KEY] [username]
allowed-tools: Bash, AskUserQuestion
---

If no ticket key provided:
1. Run `~/bin/jira_acli.sh my-tickets` to get recent tickets
2. Use a SINGLE AskUserQuestion call with TWO questions:
   - Question 1: "Which ticket?", header: "Ticket", options: show Key + Summary for top 4 tickets
   - Question 2: "Assign to?", header: "Assignee", options:
     - label: "Me", description: "Assign to current user"
     - label: "Unassign", description: "Remove current assignee"
     (User can type specific username in the input field)

If only ticket key provided (no username):
1. Use AskUserQuestion with assignee options as above

Run: `~/bin/jira_acli.sh assign <KEY> <USER>`

After assignment:
- Get URL: `~/bin/jira_acli.sh ticket-url <KEY>`
- Display: "**KEY** assigned to <USER>"
- Show the clickable URL
