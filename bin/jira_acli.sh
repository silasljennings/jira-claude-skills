#!/usr/bin/env bash
set -euo pipefail

# Config paths
CONFIG_DIR="$HOME/.config/jira-claude"
CONFIG_FILE="$CONFIG_DIR/projects.txt"
ACTIVE_PROJECT_FILE="$CONFIG_DIR/active_project"
CREDS_FILE="$CONFIG_DIR/credentials"

# Cache configuration
CACHE_DIR="$HOME/.cache/jira-claude"
CACHE_TTL_PROJECTS=86400  # 24 hours for project list
CACHE_TTL_MEMBERS=86400   # 24 hours for team members

# Ensure cache directory exists
mkdir -p "$CACHE_DIR"

# Cache helper functions
cache_get() {
  local key=$1 ttl=${2:-300}
  local cache_file="$CACHE_DIR/$key"
  if [[ -f "$cache_file" ]]; then
    local age=$(($(date +%s) - $(stat -f%m "$cache_file" 2>/dev/null || stat -c%Y "$cache_file")))
    if [[ $age -lt $ttl ]]; then
      cat "$cache_file"
      return 0
    fi
  fi
  return 1
}

cache_set() {
  local key=$1
  local cache_file="$CACHE_DIR/$key"
  cat > "$cache_file"
}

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
    echo "Error: Jira credentials not configured."
    echo ""
    echo "Run /jira-creds to configure your Jira site and API token."
    echo "You'll need:"
    echo "  1. Your Jira site URL (e.g., mycompany.atlassian.net)"
    echo "  2. Your email address"
    echo "  3. An API token from: https://id.atlassian.com/manage-profile/security/api-tokens"
    exit 1
  fi
}

# Check if acli is authorized (run after creds check)
check_acli_auth() {
  # Test acli auth by checking status
  if ! acli jira auth status &>/dev/null; then
    echo "Error: acli is not authorized with Jira."
    echo ""
    echo "Run ONE of the following to authorize:"
    echo ""
    echo "  Option 1 - Browser OAuth:"
    echo "    acli jira auth login --web"
    echo ""
    echo "  Option 2 - API Token (uses your configured credentials):"
    echo "    echo \"\$JIRA_API_TOKEN\" | acli jira auth login --site \"$JIRA_SITE\" --email \"$JIRA_EMAIL\" --token"
    exit 1
  fi
}

# Check if projects are configured and active project is set
check_project_config() {
  if [[ ! -f "$CONFIG_FILE" ]] || [[ ! -s "$CONFIG_FILE" ]]; then
    echo "Error: No projects configured."
    echo ""
    echo "Run /jira-config to see available projects and add some."
    echo "Example: /jira-config add TEL"
    exit 1
  fi
  if [[ ! -f "$ACTIVE_PROJECT_FILE" ]] || [[ ! -s "$ACTIVE_PROJECT_FILE" ]]; then
    echo "Error: No active project set."
    echo ""
    echo "Run /jira-project to set the active project."
    exit 1
  fi
}

# Get the active project (returns empty string if not set)
get_active_project() {
  if [[ -f "$ACTIVE_PROJECT_FILE" ]] && [[ -s "$ACTIVE_PROJECT_FILE" ]]; then
    cat "$ACTIVE_PROJECT_FILE"
  else
    echo ""
  fi
}

# Helper to get project filter JQL (uses active project only)
get_project_filter() {
  local project
  project=$(get_active_project)
  if [[ -n "$project" ]]; then
    echo "project = $project AND"
  else
    echo ""
  fi
}

cmd="${1:-}"
shift || true

if [[ -z "$cmd" ]]; then
  echo "Usage: jira_acli.sh <command> [args...]"
  echo "Available: view, my-work, my-tickets, ready-for-work, comment, search, transitions, transition, assign, create, ticket-url"
  echo "Config: config-list, config-add, config-remove, config-reset, config-creds, config-creds-check"
  echo "Worklog: worklog-add, worklog-list"
  exit 1
fi

case "$cmd" in
  view)
    check_jira_creds
    check_acli_auth
    key="$1"
    acli jira workitem view "$key" --json
    ;;
  my-work)
    # Show tickets assigned to current user OR in "Ready for Work" status (filtered by configured projects)
    check_jira_creds
    check_acli_auth
    check_project_config
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} (assignee = currentUser() OR status = \"Ready for Work\") ORDER BY updated DESC" --limit 20 --json
    ;;
  my-tickets)
    # Show only tickets assigned to current user (filtered by configured projects)
    check_jira_creds
    check_acli_auth
    check_project_config
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} assignee = currentUser() ORDER BY updated DESC" --limit 20 --json
    ;;
  ready-for-work)
    # Show Ready for Work tickets (filtered by configured projects)
    check_jira_creds
    check_acli_auth
    check_project_config
    filter=$(get_project_filter)
    acli jira workitem search --jql "${filter} status = \"Ready for Work\" ORDER BY updated DESC" --limit 20 --json
    ;;
  comment)
    check_jira_creds
    check_acli_auth
    key="$1"
    shift
    body="$*"
    acli jira workitem comment create --key "$key" --body "$body"
    ;;
  search)
    check_jira_creds
    check_acli_auth
    jql="$1"
    acli jira workitem search --jql "$jql" --limit 10 --json
    ;;
  transitions)
    check_jira_creds
    check_acli_auth
    key="$1"
    acli jira workitem transition list "$key" --json
    ;;
  transition)
    check_jira_creds
    check_acli_auth
    key="$1"
    transition="$2"
    acli jira workitem transition "$key" --status "$transition"
    ;;
  assign)
    check_jira_creds
    check_acli_auth
    key="$1"
    user="$2"
    acli jira workitem assign --key "$key" --assignee "$user"
    ;;
  create)
    # Create a new work item
    # Usage: jira_acli.sh create <PROJECT> --summary "Title" --type "Task" [--description "Desc"] [--assignee "user"]
    check_jira_creds
    check_acli_auth
    project="$1"
    shift
    acli jira workitem create --project "$project" "$@" --json
    ;;
  config-list)
    if [[ -f "$CONFIG_FILE" ]] && [[ -s "$CONFIG_FILE" ]]; then
      cat "$CONFIG_FILE"
    else
      echo "No projects configured"
    fi
    ;;
  config-available)
    # List projects available to add (all projects minus already configured)
    # Use 24h cached project list
    if ! all_projects=$(cache_get "projects" "$CACHE_TTL_PROJECTS"); then
      check_jira_creds
      check_acli_auth
      all_projects=$(acli jira project list --paginate --json 2>/dev/null | jq -r '.[].key' | sort)
      echo "$all_projects" | cache_set "projects"
    fi
    if [[ -f "$CONFIG_FILE" ]] && [[ -s "$CONFIG_FILE" ]]; then
      configured=$(cat "$CONFIG_FILE")
      available=$(echo "$all_projects" | grep -vxF -f "$CONFIG_FILE" || true)
    else
      available="$all_projects"
    fi
    if [[ -z "$available" ]]; then
      echo "No more projects available to add"
    else
      echo "$available"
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
  config-reset)
    # Reset configuration - remove all configured projects
    if [[ -f "$CONFIG_FILE" ]]; then
      rm "$CONFIG_FILE"
      echo "Configuration reset - all projects removed"
    else
      echo "No configuration to reset"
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
      echo "Run /jira-creds to configure interactively."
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
  team-members)
    # Get assignable team members for active project (cached 24h)
    # Usage: jira_acli.sh team-members
    # Output format: displayName|accountId (one per line)
    check_jira_creds
    project=$(get_active_project)
    if [[ -z "$project" ]]; then
      echo "Error: No active project set. Run /jira-project to set one."
      exit 1
    fi
    cache_key="members_$project"
    if ! members=$(cache_get "$cache_key" "$CACHE_TTL_MEMBERS"); then
      members=$(curl -s \
        -H "Authorization: Basic $(echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64)" \
        "https://$JIRA_SITE/rest/api/3/user/assignable/search?project=$project&maxResults=100" \
        | jq -r '.[] | "\(.displayName)|\(.accountId)"' | sort)
      echo "$members" | cache_set "$cache_key"
    fi
    echo "$members"
    ;;
  project-get)
    # Get the current active project
    project=$(get_active_project)
    if [[ -n "$project" ]]; then
      echo "$project"
    else
      echo "No active project set"
      exit 1
    fi
    ;;
  project-set)
    # Set the active project (must be in configured projects list)
    # Usage: jira_acli.sh project-set <PROJECT>
    project="${1:-}"
    if [[ -z "$project" ]]; then
      echo "Usage: jira_acli.sh project-set <PROJECT>"
      exit 1
    fi
    # Verify project is in configured list
    if [[ -f "$CONFIG_FILE" ]] && grep -q "^$project$" "$CONFIG_FILE"; then
      mkdir -p "$CONFIG_DIR"
      echo "$project" > "$ACTIVE_PROJECT_FILE"
      echo "Active project set to: $project"
    else
      echo "Error: $project is not in your configured projects."
      echo "Run /jira-config add $project first, then /jira-project $project"
      exit 1
    fi
    ;;
  project-list)
    # List configured projects with active indicator
    if [[ ! -f "$CONFIG_FILE" ]] || [[ ! -s "$CONFIG_FILE" ]]; then
      echo "No projects configured"
      exit 0
    fi
    active=$(get_active_project)
    while IFS= read -r proj; do
      if [[ "$proj" == "$active" ]]; then
        echo "* $proj (active)"
      else
        echo "  $proj"
      fi
    done < "$CONFIG_FILE"
    ;;
  *)
    echo "Unknown command: $cmd"
    echo "Available: view, my-work, my-tickets, ready-for-work, comment, search, transitions, transition, assign, create, ticket-url, team-members"
    echo "Project: project-get, project-set, project-list"
    echo "Config: config-list, config-add, config-remove, config-reset, config-creds, config-creds-check"
    echo "Worklog: worklog-add, worklog-list"
    exit 1
    ;;
esac
