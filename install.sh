#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Track missing prerequisites
missing_required=()
missing_optional=()

echo ""
echo -e "${BLUE}Jira Claude Skills Installer${NC}"
echo "=============================="
echo ""

# ------------------------------------------------------------------------------
# Prerequisite Checks
# ------------------------------------------------------------------------------

echo "Checking prerequisites..."
echo ""

# Check for Claude Code CLI (required)
if command -v claude &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} Claude Code CLI"
else
    echo -e "  ${RED}✗${NC} Claude Code CLI (required)"
    missing_required+=("claude")
fi

# Check for acli (required)
if command -v acli &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} acli (Atlassian CLI)"
else
    echo -e "  ${RED}✗${NC} acli (Atlassian CLI) (required)"
    missing_required+=("acli")
fi

# Check for jq (required)
if command -v jq &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} jq"
else
    echo -e "  ${RED}✗${NC} jq (required)"
    missing_required+=("jq")
fi

# Check for curl (required)
if command -v curl &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} curl"
else
    echo -e "  ${RED}✗${NC} curl (required)"
    missing_required+=("curl")
fi

# Check for git (optional but recommended)
if command -v git &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} git"
else
    echo -e "  ${YELLOW}!${NC} git (optional - needed for /jira-impl)"
    missing_optional+=("git")
fi

echo ""

# ------------------------------------------------------------------------------
# Handle Missing Prerequisites
# ------------------------------------------------------------------------------

# Show installation instructions for missing required tools
if [ ${#missing_required[@]} -gt 0 ]; then
    echo -e "${RED}Missing required prerequisites:${NC}"
    echo ""

    for tool in "${missing_required[@]}"; do
        case "$tool" in
            claude)
                echo -e "${YELLOW}Claude Code CLI:${NC}"
                echo "  Install: npm install -g @anthropic-ai/claude-code"
                echo "  Or visit: https://github.com/anthropics/claude-code"
                echo ""
                ;;
            acli)
                echo -e "${YELLOW}acli (Atlassian CLI):${NC}"
                echo "  macOS:   brew install motain/tap/acli"
                echo "  Linux:   Download from https://github.com/motain/atlassian-cli-go/releases"
                echo "  Or visit: https://github.com/motain/atlassian-cli-go"
                echo ""
                ;;
            jq)
                echo -e "${YELLOW}jq:${NC}"
                echo "  macOS:   brew install jq"
                echo "  Ubuntu:  sudo apt-get install jq"
                echo "  Fedora:  sudo dnf install jq"
                echo ""
                ;;
            curl)
                echo -e "${YELLOW}curl:${NC}"
                echo "  macOS:   brew install curl"
                echo "  Ubuntu:  sudo apt-get install curl"
                echo "  Fedora:  sudo dnf install curl"
                echo ""
                ;;
        esac
    done

    echo -e "${RED}Please install the required tools and run this script again.${NC}"
    echo ""
    exit 1
fi

# Show warnings for missing optional tools
if [ ${#missing_optional[@]} -gt 0 ]; then
    echo -e "${YELLOW}Missing optional tools:${NC}"
    echo ""

    for tool in "${missing_optional[@]}"; do
        case "$tool" in
            git)
                echo -e "${YELLOW}git:${NC}"
                echo "  Needed for: /jira-impl (branch management)"
                echo "  macOS:   xcode-select --install"
                echo "  Ubuntu:  sudo apt-get install git"
                echo ""
                ;;
        esac
    done

    echo -n "Continue installation without optional tools? [Y/n] "
    read -r response
    if [[ "$response" =~ ^[Nn]$ ]]; then
        echo "Installation cancelled."
        exit 0
    fi
    echo ""
fi

# ------------------------------------------------------------------------------
# Check PATH for ~/bin
# ------------------------------------------------------------------------------

if [[ ":$PATH:" != *":$HOME/bin:"* ]]; then
    echo -e "${YELLOW}Note:${NC} ~/bin is not in your PATH"
    echo ""

    # Detect shell and suggest appropriate config file
    current_shell=$(basename "$SHELL")
    case "$current_shell" in
        zsh)
            config_file="~/.zshrc"
            ;;
        bash)
            if [[ "$OSTYPE" == "darwin"* ]]; then
                config_file="~/.bash_profile"
            else
                config_file="~/.bashrc"
            fi
            ;;
        *)
            config_file="your shell config file"
            ;;
    esac

    echo "  Add this to $config_file:"
    echo -e "  ${BLUE}export PATH=\"\$HOME/bin:\$PATH\"${NC}"
    echo ""
    echo -n "Would you like to add it now? [y/N] "
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        # Expand config_file for actual path
        case "$current_shell" in
            zsh)
                actual_config="$HOME/.zshrc"
                ;;
            bash)
                if [[ "$OSTYPE" == "darwin"* ]]; then
                    actual_config="$HOME/.bash_profile"
                else
                    actual_config="$HOME/.bashrc"
                fi
                ;;
            *)
                actual_config=""
                ;;
        esac

        if [ -n "$actual_config" ]; then
            echo '' >> "$actual_config"
            echo '# Added by jira-claude-skills installer' >> "$actual_config"
            echo 'export PATH="$HOME/bin:$PATH"' >> "$actual_config"
            echo -e "  ${GREEN}✓${NC} Added to $config_file"
            echo -e "  ${YELLOW}Run 'source $config_file' or restart your terminal${NC}"
        else
            echo -e "  ${YELLOW}Could not detect config file. Please add manually.${NC}"
        fi
    fi
    echo ""
fi

# ------------------------------------------------------------------------------
# Installation
# ------------------------------------------------------------------------------

echo "Installing Jira Claude skills..."
echo ""

# Install shell script
mkdir -p "$HOME/bin"
cp "$SCRIPT_DIR/bin/jira_acli.sh" "$HOME/bin/"
chmod +x "$HOME/bin/jira_acli.sh"
echo -e "  ${GREEN}✓${NC} Installed jira_acli.sh to ~/bin/"

# Install Claude commands
mkdir -p "$HOME/.claude/commands"
cp "$SCRIPT_DIR/commands/"*.md "$HOME/.claude/commands/"
echo -e "  ${GREEN}✓${NC} Installed command files to ~/.claude/commands/"

# Create plans directory
mkdir -p "$HOME/.claude/plans/jira"
echo -e "  ${GREEN}✓${NC} Created plans directory at ~/.claude/plans/jira/"

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. Configure credentials (in Claude Code):"
echo -e "     ${YELLOW}/jira-creds${NC}"
echo ""
echo "  2. Add projects and set active project:"
echo -e "     ${YELLOW}/jira-config add <PROJECT_KEY>${NC}"
echo -e "     ${YELLOW}/jira-project <PROJECT_KEY>${NC}"
echo ""
echo "  3. Verify setup:"
echo -e "     ${YELLOW}/jira-tickets${NC}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"