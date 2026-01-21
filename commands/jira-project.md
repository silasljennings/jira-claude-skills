---
description: Switch active project
argument-hint: [PROJECT]
model: haiku
allowed-tools: Bash, AskUserQuestion
---

Switch the active Jira project. All commands (search, tickets, assign, etc.) run against the active project only.

## If no argument provided:

1. Run `~/bin/jira_acli.sh project-list` to show configured projects with active indicator
2. If no projects configured, tell user to run `/jira-config add <PROJECT>` first
3. Use AskUserQuestion to let user pick from configured projects:
   - question: "Which project to activate?"
   - header: "Project"
   - options: List configured projects (max 4)

## If project key provided in arguments:

1. Run `~/bin/jira_acli.sh project-set <PROJECT>`
2. Confirm the switch

## After setting:
Display: "Active project: **PROJECT**"
