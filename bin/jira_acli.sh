#!/usr/bin/env bash
set -euo pipefail

# Config paths
CONFIG_DIR="$HOME/.config/jira-claude"
CONFIG_FILE="$CONFIG_DIR/projects.txt"
CREDS_FILE="$CONFIG_DIR/credentials"

# Load Jira credentials for REST API calls
load_jira_creds() {
  if [[ -f "$CREDS_FILE" ]]; then
    source "$CREDS_FILE"
  fi
  # Allow env vars to override file (no hardcoded defaults)
  JIRA_SITE="${JIRA_SITE:-}"
  JIRA_EMAIL="${JIRA_EMAIL:-}"
  JIRA_API_TOKEN="${JIRA_API_TOKEN:-}"
}

# Check if credentials are configured
check_jira_creds() {
  load_jira_creds
  if [[ -z "$JIRA_SITE" || -z "$JIRA_EMAIL" || -z "$JIRA_API_TOKEN" ]]; then
    echo "Error: Jira configuration incomplete."
    echo "Run: jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>"
    echo "Example: jira_acli.sh config-creds mycompany.atlassian.net user@example.com XXXXXX"
    echo ""
    echo "To create an API token: https://id.atlassian.com/manage-profile/security/api-tokens"
    exit 1
  fi
}

# Helper to get project filter JQL
get_project_filter() {
  if [[ -f "$CONFIG_FILE" ]] && [[ -s "$CONFIG_FILE" ]]; then
    projects=$(paste -sd, "$CONFIG_FILE")
    echo "project IN ($projects) AND"
  else
    echo ""
  fi
}

cmd="${1:-}"
shift || true

if [[ -z "$cmd" ]]; then
  echo "Usage: jira_acli.sh <command> [args...]"
  echo "Available: view, my-work, my-tickets, ready-for-work, comment, search, transitions, transition, assign, create, ticket-url"
  echo "Config: config-list, config-add, config-remove, config-creds, config-creds-check"
  echo "Worklog: worklog-add, worklog-list"
  exit 1
fi

case "$cmd" in
  view)
    key="$1"
    acli jira workitem view "$key" --json
    ;;
  my-work)
    # Show tickets assigned to current user OR in "Ready for Work" status (filtered by configured projects)
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} (assignee = currentUser() OR status = \"Ready for Work\") ORDER BY updated DESC" --limit 20 --json
    ;;
  my-tickets)
    # Show only tickets assigned to current user (filtered by configured projects)
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} assignee = currentUser() ORDER BY updated DESC" --limit 20 --json
    ;;
  ready-for-work)
    # Show Ready for Work tickets (filtered by configured projects)
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} status = \"Ready for Work\" ORDER BY updated DESC" --limit 20 --json
    ;;
  comment)
    key="$1"
    shift
    body="$*"
    acli jira workitem comment create --key "$key" --body "$body"
    ;;
  search)
    jql="$1"
    acli jira workitem search --jql "$jql" --limit 10 --json
    ;;
  transitions)
    key="$1"
    acli jira workitem transition list "$key" --json
    ;;
  transition)
    key="$1"
    transition="$2"
    acli jira workitem transition "$key" --status "$transition"
    ;;
  assign)
    key="$1"
    user="$2"
    acli jira workitem assign "$key" --assignee "$user"
    ;;
  create)
    # Create a new work item
    # Usage: jira_acli.sh create <PROJECT> --summary "Title" --type "Task" [--description "Desc"] [--assignee "user"]
    project="$1"
    shift
    acli jira workitem create --project "$project" "$@" --json
    ;;
  config-list)
    if [[ -f "$CONFIG_FILE" ]]; then
      cat "$CONFIG_FILE"
    else
      echo "No projects configured"
    fi
    ;;
  config-add)
    mkdir -p "$CONFIG_DIR"
    project="$1"
    if ! grep -q "^$project$" "$CONFIG_FILE" 2>/dev/null; then
      echo "$project" >> "$CONFIG_FILE"
      echo "Added $project"
    else
      echo "$project already in list"
    fi
    ;;
  config-remove)
    project="$1"
    if [[ -f "$CONFIG_FILE" ]]; then
      grep -v "^$project$" "$CONFIG_FILE" > "$CONFIG_FILE.tmp" || true
      mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
      echo "Removed $project"
    fi
    ;;
  config-creds)
    # Save Jira site and API credentials
    # Usage: jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>
    site="${1:-}"
    email="${2:-}"
    token="${3:-}"
    if [[ -z "$site" || -z "$email" || -z "$token" ]]; then
      echo "Usage: jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>"
      echo "Example: jira_acli.sh config-creds mycompany.atlassian.net user@example.com XXXXXX"
      echo ""
      echo "Get an API token at: https://id.atlassian.com/manage-profile/security/api-tokens"
      exit 1
    fi
    mkdir -p "$CONFIG_DIR"
    cat > "$CREDS_FILE" << EOF
JIRA_SITE="$site"
JIRA_EMAIL="$email"
JIRA_API_TOKEN="$token"
EOF
    chmod 600 "$CREDS_FILE"
    echo "Configuration saved to $CREDS_FILE"
    echo "Site: $site"
    echo "Email: $email"
    ;;
  config-creds-check)
    # Check if credentials are configured
    load_jira_creds
    if [[ -n "$JIRA_SITE" && -n "$JIRA_EMAIL" && -n "$JIRA_API_TOKEN" ]]; then
      echo "Configuration valid:"
      echo "  Site: $JIRA_SITE"
      echo "  Email: $JIRA_EMAIL"
    else
      echo "Configuration incomplete"
      echo "Run: jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>"
      exit 1
    fi
    ;;
  worklog-add)
    # Add a worklog to a ticket
    # Usage: jira_acli.sh worklog-add <KEY> <TIME> [COMMENT]
    check_jira_creds
    key="${1:-}"
    time_spent="${2:-}"
    comment="${3:-Work performed}"
    if [[ -z "$key" || -z "$time_spent" ]]; then
      echo "Usage: jira_acli.sh worklog-add <KEY> <TIME> [COMMENT]"
      echo "Example: jira_acli.sh worklog-add TEL-1234 '2h' 'Development work'"
      exit 1
    fi
    # Build JSON payload
    json_payload=$(jq -n \
      --arg time "$time_spent" \
      --arg comment "$comment" \
      '{timeSpent: $time, comment: $comment}')
    # Call Jira REST API
    response=$(curl -s -w "\n%{http_code}" \
      -X POST \
      -H "Authorization: Basic $(echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64)" \
      -H "Content-Type: application/json" \
      -d "$json_payload" \
      "https://$JIRA_SITE/rest/api/2/issue/$key/worklog")
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')
    if [[ "$http_code" -ge 200 && "$http_code" -lt 300 ]]; then
      echo "Successfully logged $time_spent to $key"
      echo "$body" | jq -r '"Worklog ID: \(.id)"' 2>/dev/null || true
    else
      echo "Error logging time (HTTP $http_code):"
      echo "$body" | jq -r '.errorMessages[]? // .errors // .' 2>/dev/null || echo "$body"
      exit 1
    fi
    ;;
  worklog-list)
    # List worklogs for a ticket
    # Usage: jira_acli.sh worklog-list <KEY>
    check_jira_creds
    key="${1:-}"
    if [[ -z "$key" ]]; then
      echo "Usage: jira_acli.sh worklog-list <KEY>"
      exit 1
    fi
    response=$(curl -s -w "\n%{http_code}" \
      -H "Authorization: Basic $(echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64)" \
      "https://$JIRA_SITE/rest/api/2/issue/$key/worklog")
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')
    if [[ "$http_code" -ge 200 && "$http_code" -lt 300 ]]; then
      echo "$body"
    else
      echo "Error fetching worklogs (HTTP $http_code):"
      echo "$body" | jq -r '.errorMessages[]? // .errors // .' 2>/dev/null || echo "$body"
      exit 1
    fi
    ;;
  ticket-url)
    # Get the browser URL for a ticket
    # Usage: jira_acli.sh ticket-url <KEY>
    key="${1:-}"
    if [[ -z "$key" ]]; then
      echo "Usage: jira_acli.sh ticket-url <KEY>"
      exit 1
    fi
    check_jira_creds
    echo "https://$JIRA_SITE/browse/$key"
    ;;
  *)
    echo "Unknown command: $cmd"
    echo "Available: view, my-work, my-tickets, ready-for-work, comment, search, transitions, transition, assign, create, ticket-url"
    echo "Config: config-list, config-add, config-remove, config-creds, config-creds-check"
    echo "Worklog: worklog-add, worklog-list"
    exit 1
    ;;
esac
