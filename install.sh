#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Jira Claude skills..."

# Install shell script
mkdir -p "$HOME/bin"
cp "$SCRIPT_DIR/bin/jira_acli.sh" "$HOME/bin/"
chmod +x "$HOME/bin/jira_acli.sh"
echo "  Installed jira_acli.sh to ~/bin/"

# Install Claude commands
mkdir -p "$HOME/.claude/commands"
cp "$SCRIPT_DIR/commands/"*.md "$HOME/.claude/commands/"
echo "  Installed command files to ~/.claude/commands/"

# Create plans directory
mkdir -p "$HOME/.claude/plans/jira"
echo "  Created plans directory at ~/.claude/plans/jira/"

echo ""
echo "Jira skills installed!"
echo ""
echo "Next steps:"
echo "1. Ensure ~/bin is in your PATH"
echo "   Add to ~/.zshrc or ~/.bashrc: export PATH=\"\$HOME/bin:\$PATH\""
echo ""
echo "2. Configure credentials:"
echo "   jira_acli.sh config-creds <JIRA_SITE> <EMAIL> <API_TOKEN>"
echo "   Example: jira_acli.sh config-creds mycompany.atlassian.net user@example.com XXXXXX"
echo ""
echo "3. Add projects to filter:"
echo "   /jira-config add TEL"
echo ""
echo "4. Verify setup:"
echo "   jira_acli.sh config-creds-check"