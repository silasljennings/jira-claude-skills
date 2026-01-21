---
description: Start implementing a ticket
argument-hint: [TICKET-KEY]
model: opus
allowed-tools: Bash, Write, Read, Glob, Grep, AskUserQuestion, EnterPlanMode
---

0. CHOOSE MODE (if no ticket key provided):
Ask user with AskUserQuestion - question: "How would you like to proceed?" with options:
- "Existing plan" (description: "Select from saved plans")
- "New from ticket" (description: "Fetch tickets, create plan, then implement")

--- IF "Existing plan" SELECTED ---

1a. LIST AVAILABLE PLANS:
- List plan files: `ls ~/.claude/plans/jira/*_PLAN.md 2>/dev/null`
- Parse ticket keys from filenames (e.g., TEL-5990_PLAN.md → TEL-5990)
- Use AskUserQuestion to let user select which plan to implement
- If no plans exist: inform user to run /jira-plan first, then stop

--- IF "New from ticket" SELECTED ---

1b. FETCH AND SELECT TICKET:
- Fetch tickets: `~/bin/jira_acli.sh my-tickets | jq -r '.[:4] | .[] | "\(.key): \(.fields.summary)"'`
- Use AskUserQuestion to let user select a ticket
- Ask: "Any context to inform the plan?" with options:
  - "No additional context" (proceed with standard planning)
  (User can select "Other" to type custom context)

1c. LOAD TICKET AND CREATE PLAN:
- Load ticket: `~/bin/jira_acli.sh view <KEY>`
- Extract description, acceptance criteria, comments
- Create plan at ~/.claude/plans/jira/<KEY>_PLAN.md with:
  - Summary of ticket requirements
  - Developer context (if provided)
  - Implementation steps (no code yet)

--- COMMON FLOW (both paths) ---

2. LOAD THE PLAN:
- Read the plan file at ~/.claude/plans/jira/<KEY>_PLAN.md
- Copy content to plan mode file

3. BRANCH CHECK:
Get current branch: `git branch --show-current`
Ask user with AskUserQuestion - question: "You are on branch: <current-branch>. Ready to implement <KEY>?" with options:
- "Yes, continue" (description: "Current branch is correct")
- "Switch to feature/<KEY>" (description: "Create or switch to standard feature branch")
- "Stop now" (description: "Handle branch manually before proceeding")
(User can select "Other" to type a different branch name)

If user selects "Stop now": end command with message to run again after branch is ready.

4. CHECK FOR UNCOMMITTED CHANGES:
Run: `git status --porcelain`
If output is NOT empty:
- STOP the command
- Tell user: "You have uncommitted changes. Please commit or stash them before running /jira-impl again."
- List the changed files
- End command here

5. SWITCH BRANCH AND UPDATE:
If user selected a branch to switch to:
- Check if branch exists: `git show-ref --verify --quiet refs/heads/<branch>`
- If exists: `git checkout <branch>`
- If not exists: `git checkout -b <branch>`
- Pull latest from master: `git pull origin master`

6. ENTER PLAN MODE:
- Call EnterPlanMode to display the plan in Claude's native interactive view
- User can now accept and implement, or provide feedback

Do not narrate steps. Execute directly.
