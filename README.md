# Jira Claude Skills

A collection of Claude Code slash commands for interacting with Jira. These skills enable natural language Jira workflows directly from your terminal.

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

```bash
jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>
```

Example:
```bash
jira_acli.sh config-creds mycompany.atlassian.net me@company.com MY_API_TOKEN
```

### 2. Add projects to filter

```bash
# In Claude Code:
/jira-config add TEL
/jira-config add PROJ2
```

### 3. Verify setup

```bash
jira_acli.sh config-creds-check
```

Or in Claude Code:
```
/jira-view
```

## Available Commands

| Command | Description |
|---------|-------------|
| `/jira-view [KEY]` | View a ticket or list your assigned work |
| `/jira-search [JQL]` | Search for tickets with JQL |
| `/jira-create` | Create a new ticket |
| `/jira-assign <KEY> <USER>` | Assign a ticket |
| `/jira-transition <KEY>` | Change ticket status |
| `/jira-comment <KEY>` | Add a comment to a ticket |
| `/jira-time <KEY> <TIME>` | Log time to a ticket |
| `/jira-config` | Configure project filters |
| `/jira-plan <KEY>` | Create an implementation plan for a ticket |
| `/jira-impl <KEY>` | Start implementing a ticket |

## User-Specific Files

All user configuration is stored locally (not in this repo):

| File | Purpose |
|------|---------|
| `~/.config/jira-claude/credentials` | Site, email, API token |
| `~/.config/jira-claude/projects.txt` | Project filter list |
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
Run `jira_acli.sh config-creds <SITE> <EMAIL> <TOKEN>` to configure your credentials.

**No results from /jira-view:**
Add projects to filter with `/jira-config add <PROJECT>`.

**acli authentication issues:**
Run `acli auth login` to authenticate the Atlassian CLI separately.