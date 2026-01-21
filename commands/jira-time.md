---
description: Log time to a ticket
argument-hint: [TICKET-KEY] [TIME]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

Log work time to a Jira ticket using the Jira worklog API.

## Prerequisites
Requires API credentials. Check with: `~/bin/jira_acli.sh config-creds-check`
If not configured, prompt user to run: `~/bin/jira_acli.sh config-creds <EMAIL> <API_TOKEN>`

## Flow

1. CHECK CREDENTIALS:
Run: `~/bin/jira_acli.sh config-creds-check`
If it fails, tell the user they need to configure credentials first.

2. GET TICKET AND TIME:
If ticket key and time both provided in $ARGUMENTS, use them.
Otherwise, use a SINGLE AskUserQuestion call with TWO questions:
- Question 1: "Which ticket?", header: "Ticket", options: show Key + Summary for top 4 recent tickets
  (User can type other ticket key in the input field)
- Question 2: "How much time to log?", header: "Time", options:
  - label: "30m", description: "Half hour"
  - label: "1h", description: "One hour"
  - label: "2h", description: "Two hours"
  - label: "4h", description: "Half day"
  (User can enter custom time via input field, e.g., "1h 30m", "8h")

3. GET DESCRIPTION:
Use AskUserQuestion:
- question: "Work description?"
- header: "Description"
- options:
  - label: "Development", description: "General dev tasks"
  - label: "Code review", description: "Reviewing PRs"
  - label: "Meetings", description: "Discussions and planning"
  - label: "Testing", description: "QA and testing"
(User can enter custom description via input field)

4. LOG TIME:
Run: `~/bin/jira_acli.sh worklog-add "<KEY>" "<TIME>" "<DESCRIPTION>"`

5. CONFIRM AND SHOW LINK:
On success:
- Get URL: `~/bin/jira_acli.sh ticket-url <KEY>`
- Display: "Logged <TIME> to **KEY**"
- Show the clickable URL
Use AskUserQuestion to ask if user wants to log more time:
- question: "Log more time?"
- header: "Continue"
- options:
  - label: "Same ticket", description: "Log more time to <KEY>"
  - label: "Different ticket", description: "Choose another ticket"
  - label: "Done", description: "Finish logging time"

If user chooses to continue, repeat from step 2 or 3 as appropriate.

## Important
- Do not narrate steps. Execute directly.
- Time formats: "30m", "1h", "2h 30m", "1d", etc.
- If worklog-add fails, show the error message and ask if user wants to retry.
