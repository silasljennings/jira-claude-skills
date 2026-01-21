---
description: Assign a ticket
argument-hint: [TICKET-KEY] [username]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

If no ticket key provided:
1. Run `~/bin/jira_acli.sh my-tickets` to get recent tickets (parse JSON for key and summary)
2. Run `~/bin/jira_acli.sh team-members` to get team members (format: displayName|accountId)
3. Use a SINGLE AskUserQuestion call with TWO questions:
   - Question 1: "Which ticket?", header: "Ticket", options: show Key + Summary for top 4 tickets
   - Question 2: "Assign to?", header: "Assignee", options:
     - label: "Me", description: "Assign to current user"
     - Pick 2-3 team members from the team-members output to show as options
     (User can type any team member name in the input field)

If only ticket key provided (no username):
1. Run `~/bin/jira_acli.sh team-members` to get team members
2. Use AskUserQuestion with assignee options: "Me" plus 2-3 team members from list

For assignment:
- If user chose "Me": `~/bin/jira_acli.sh assign <KEY> @me`
- If user chose a team member: use their accountId from team-members output
  `~/bin/jira_acli.sh assign <KEY> <accountId>`

After assignment:
- Get URL: `~/bin/jira_acli.sh ticket-url <KEY>`
- Display: "**KEY** assigned to <USER>"
- Show the clickable URL