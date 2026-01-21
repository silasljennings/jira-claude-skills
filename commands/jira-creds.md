---
description: Configure Jira credentials
argument-hint:
model: haiku
allowed-tools: Bash, AskUserQuestion
---

Guide the user through configuring their Jira credentials interactively.

## Step 1: Check current configuration
Run: `~/bin/jira_acli.sh config-creds-check`

If already configured, show current config and ask if they want to reconfigure.

## Step 2: Gather credentials using AskUserQuestion

Ask for each piece of information:

1. **Jira Site URL** - Ask: "What is your Jira site URL?"
   - Example: `mycompany.atlassian.net`
   - Just the domain, no https://

2. **Email** - Ask: "What email do you use to log into Jira?"

3. **API Token** - Ask: "What is your Jira API token?"
   - Provide link: https://id.atlassian.com/manage-profile/security/api-tokens
   - Explain: "Create a token at the link above, then paste it here"

## Step 3: Save credentials
Run: `~/bin/jira_acli.sh config-creds <SITE> <EMAIL> <TOKEN>`

## Step 4: Verify
Run: `~/bin/jira_acli.sh config-creds-check`

Confirm success and suggest next step: `/jira-config add <PROJECT>`