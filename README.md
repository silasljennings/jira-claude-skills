# Jira Claude Skills

A collection of Claude Code slash commands for interacting with Jira. These skills enable natural language Jira workflows directly from your terminal.

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-support-yellow?style=flat&logo=buy-me-a-coffee)](https://buymejoe.com)

## Prerequisites

- [Claude Code CLI](https://github.com/anthropics/claude-code)
- [`acli`](https://github.com/motain/atlassian-cli-go) - Atlassian CLI tool
- `jq` - JSON processor
- A Jira API token ([create one here](https://id.atlassian.com/manage-profile/security/api-tokens))

## Installation

```bash
git clone <this-repo>
cd jira-claude-skills
./install.sh
```

This will:
- Copy `jira_acli.sh` to `~/bin/`
- Copy command files to `~/.claude/commands/`
- Create `~/.claude/plans/jira/` for implementation plans

## Configuration

### 1. Configure credentials (one-time setup)

The easiest way is to use the interactive setup in Claude Code:
```
/jira-creds
```

Or manually via command line:
```bash
jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>
```

### 2. Add projects and set active project

```bash
# In Claude Code:
/jira-config add <PROJECT_KEY>     # Add a project to your list
/jira-config add <PROJECT_KEY>     # Add another project
/jira-project <PROJECT_KEY>        # Set as the active project
```

All commands run against the **active project** only. Switch projects anytime with `/jira-project`.

### 3. Verify setup

```
/jira-tickets
```

## Available Commands

| Command | Description |
|---------|-------------|
| `/jira-tickets [KEY]` | View a ticket or list your assigned work |
| `/jira-search [JQL]` | Search for tickets with JQL |
| `/jira-create` | Create a new ticket |
| `/jira-assign [KEY] [USER]` | Assign a ticket (shows team members) |
| `/jira-transition [KEY]` | Change ticket status |
| `/jira-comment [KEY]` | Add a comment to a ticket |
| `/jira-time [KEY] [TIME]` | Log time to a ticket |
| `/jira-project [PROJECT]` | Switch active project |
| `/jira-config [add\|remove PROJECT]` | Configure project list |
| `/jira-creds` | Configure Jira credentials interactively |
| `/jira-plan [KEY]` | Create an implementation plan for a ticket |
| `/jira-impl [KEY]` | Start implementing a ticket |
| `/jira-coffee` | Support the developer |

## User-Specific Files

All user configuration is stored locally (not in this repo):

| File | Purpose |
|------|---------|
| `~/.config/jira-claude/credentials` | Site, email, API token |
| `~/.config/jira-claude/projects.txt` | Project list |
| `~/.config/jira-claude/active_project` | Current active project |
| `~/.cache/jira-claude/projects` | Cached project list (24h) |
| `~/.cache/jira-claude/members_*` | Cached team members per project (24h) |
| `~/.claude/plans/jira/` | Implementation plans |

## Updating

To update to the latest version:

```bash
cd jira-claude-skills
git pull
./install.sh
```

## Troubleshooting

**"Configuration incomplete" error:**
Run `/jira-creds` in Claude Code to configure your credentials interactively.

**"No active project set" error:**
Run `/jira-project` to set an active project.

**No results from /jira-tickets:**
1. Add projects with `/jira-config add <PROJECT>`
2. Set active project with `/jira-project <PROJECT>`

**acli authentication issues:**
Run one of:
- `acli jira auth login --web` (browser OAuth)
- `echo "$JIRA_API_TOKEN" | acli jira auth login --site "your-site.atlassian.net" --email "you@email.com" --token`