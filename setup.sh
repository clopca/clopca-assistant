#!/bin/bash

# clopca-assistant setup script
# This script helps set up the MCP servers for OpenCode

set -e

echo "================================"
echo "clopca-assistant Setup Script"
echo "================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
check_prerequisites() {
    echo "Checking prerequisites..."
    
    # Check Node.js
    if command -v node &> /dev/null; then
        echo -e "${GREEN}✓${NC} Node.js installed ($(node --version))"
    else
        echo -e "${RED}✗${NC} Node.js not found. Please install Node.js >= 16.0.0"
        exit 1
    fi
    
    # Check npm
    if command -v npm &> /dev/null; then
        echo -e "${GREEN}✓${NC} npm installed ($(npm --version))"
    else
        echo -e "${RED}✗${NC} npm not found"
        exit 1
    fi
    
    # Check Python
    if command -v python3 &> /dev/null; then
        echo -e "${GREEN}✓${NC} Python installed ($(python3 --version))"
    else
        echo -e "${YELLOW}!${NC} Python3 not found (required for WhatsApp MCP)"
    fi
    
    # Check UV
    if command -v uv &> /dev/null; then
        echo -e "${GREEN}✓${NC} UV installed"
    else
        echo -e "${YELLOW}!${NC} UV not found. Install with: curl -LsSf https://astral.sh/uv/install.sh | sh"
    fi
    
    # Check Go
    if command -v go &> /dev/null; then
        echo -e "${GREEN}✓${NC} Go installed ($(go version | awk '{print $3}'))"
    else
        echo -e "${YELLOW}!${NC} Go not found (required for WhatsApp MCP bridge)"
    fi
    
    # Check Things3 (macOS only)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if [ -d "/Applications/Things3.app" ]; then
            echo -e "${GREEN}✓${NC} Things3 installed"
        else
            echo -e "${YELLOW}!${NC} Things3 not found (required for Things3 MCP)"
        fi
    fi
    
    echo ""
}

# Create directory structure
setup_directories() {
    echo "Setting up directory structure..."
    
    mkdir -p ~/.gmail-mcp
    mkdir -p ~/.google-calendar-mcp
    mkdir -p ~/.gdrive-mcp
    mkdir -p ~/.whatsapp-mcp
    
    echo -e "${GREEN}✓${NC} Directories created"
    echo ""
}

# Setup Gmail MCP
setup_gmail() {
    echo "=== Gmail MCP Setup ==="
    echo "1. Go to https://console.cloud.google.com/"
    echo "2. Create a project and enable Gmail API"
    echo "3. Create OAuth 2.0 credentials (Desktop app)"
    echo "4. Download credentials and save as ~/.gmail-mcp/gcp-oauth.keys.json"
    echo ""
    
    read -p "Press Enter when you have placed your credentials file..."
    
    if [ -f ~/.gmail-mcp/gcp-oauth.keys.json ]; then
        echo "Authenticating with Gmail..."
        npx @gongrzhe/server-gmail-autoauth-mcp auth
        echo -e "${GREEN}✓${NC} Gmail MCP configured"
    else
        echo -e "${YELLOW}!${NC} Credentials file not found. Skipping Gmail setup."
    fi
    echo ""
}

# Setup Google Calendar MCP
setup_calendar() {
    echo "=== Google Calendar MCP Setup ==="
    echo "1. Go to https://console.cloud.google.com/"
    echo "2. Enable Google Calendar API in your project"
    echo "3. Create OAuth 2.0 credentials (Desktop app)"
    echo "4. Add your email as test user in OAuth consent screen"
    echo "5. Download credentials and save as ~/.google-calendar-mcp/gcp-oauth.keys.json"
    echo ""
    
    read -p "Press Enter when you have placed your credentials file..."
    
    if [ -f ~/.google-calendar-mcp/gcp-oauth.keys.json ]; then
        echo -e "${GREEN}✓${NC} Google Calendar MCP credentials configured"
        echo "Authentication will occur on first use."
    else
        echo -e "${YELLOW}!${NC} Credentials file not found. Skipping Calendar setup."
    fi
    echo ""
}

# Setup Google Drive MCP
setup_drive() {
    echo "=== Google Drive MCP Setup ==="
    echo "1. Go to https://console.cloud.google.com/"
    echo "2. Enable Google Drive API in your project"
    echo "3. Create OAuth 2.0 credentials"
    echo "4. Download credentials and save as ~/.gdrive-mcp/credentials.json"
    echo ""
    
    read -p "Press Enter when you have placed your credentials file..."
    
    if [ -f ~/.gdrive-mcp/credentials.json ]; then
        echo -e "${GREEN}✓${NC} Google Drive MCP credentials configured"
    else
        echo -e "${YELLOW}!${NC} Credentials file not found. Skipping Drive setup."
    fi
    echo ""
}

# Setup WhatsApp MCP
setup_whatsapp() {
    echo "=== WhatsApp MCP Setup ==="
    
    if ! command -v go &> /dev/null; then
        echo -e "${RED}✗${NC} Go is required for WhatsApp MCP. Skipping."
        return
    fi
    
    if ! command -v uv &> /dev/null; then
        echo -e "${RED}✗${NC} UV is required for WhatsApp MCP. Skipping."
        return
    fi
    
    echo "Cloning WhatsApp MCP repository..."
    if [ ! -d ~/.whatsapp-mcp/whatsapp-bridge ]; then
        git clone https://github.com/lharries/whatsapp-mcp.git ~/.whatsapp-mcp
    else
        echo "WhatsApp MCP already cloned"
    fi
    
    echo ""
    echo "To complete WhatsApp setup:"
    echo "1. Run: cd ~/.whatsapp-mcp/whatsapp-bridge && go run main.go"
    echo "2. Scan the QR code with your WhatsApp mobile app"
    echo "3. Keep the bridge running when using WhatsApp MCP"
    echo ""
    echo -e "${GREEN}✓${NC} WhatsApp MCP repository cloned"
    echo ""
}

# Setup Things3 MCP
setup_things3() {
    echo "=== Things3 MCP Setup ==="
    
    if [[ "$OSTYPE" != "darwin"* ]]; then
        echo -e "${YELLOW}!${NC} Things3 is only available on macOS. Skipping."
        return
    fi
    
    if [ ! -d "/Applications/Things3.app" ]; then
        echo -e "${YELLOW}!${NC} Things3 app not found. Please install from Mac App Store."
        return
    fi
    
    echo -e "${GREEN}✓${NC} Things3 MCP will use the installed Things3 app"
    echo "Note: You may need to configure an auth token in opencode.json"
    echo ""
}

# Copy OpenCode configuration
setup_opencode_config() {
    echo "=== OpenCode Configuration ==="
    
    OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
    mkdir -p "$OPENCODE_CONFIG_DIR"
    
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    
    if [ -f "$OPENCODE_CONFIG_DIR/opencode.json" ]; then
        echo -e "${YELLOW}!${NC} OpenCode config already exists at $OPENCODE_CONFIG_DIR/opencode.json"
        read -p "Overwrite? (y/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            cp "$SCRIPT_DIR/opencode.json" "$OPENCODE_CONFIG_DIR/opencode.json"
            echo -e "${GREEN}✓${NC} Configuration updated"
        fi
    else
        cp "$SCRIPT_DIR/opencode.json" "$OPENCODE_CONFIG_DIR/opencode.json"
        echo -e "${GREEN}✓${NC} Configuration installed to $OPENCODE_CONFIG_DIR/opencode.json"
    fi
    echo ""
}

# Main menu
main_menu() {
    echo "What would you like to set up?"
    echo "1) All services"
    echo "2) Gmail only"
    echo "3) Google Calendar only"
    echo "4) Google Drive only"
    echo "5) WhatsApp only"
    echo "6) Things3 only"
    echo "7) Just check prerequisites"
    echo "8) Exit"
    echo ""
    read -p "Enter your choice (1-8): " choice
    
    case $choice in
        1)
            check_prerequisites
            setup_directories
            setup_gmail
            setup_calendar
            setup_drive
            setup_whatsapp
            setup_things3
            setup_opencode_config
            ;;
        2)
            check_prerequisites
            setup_directories
            setup_gmail
            ;;
        3)
            check_prerequisites
            setup_directories
            setup_calendar
            ;;
        4)
            check_prerequisites
            setup_directories
            setup_drive
            ;;
        5)
            check_prerequisites
            setup_directories
            setup_whatsapp
            ;;
        6)
            check_prerequisites
            setup_things3
            ;;
        7)
            check_prerequisites
            ;;
        8)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid choice"
            exit 1
            ;;
    esac
}

# Run
main_menu

echo ""
echo "================================"
echo "Setup complete!"
echo "================================"
echo ""
echo "Next steps:"
echo "1. Review and edit ~/.config/opencode/opencode.json if needed"
echo "2. Update paths in the config to match your system"
echo "3. Start OpenCode and test the integrations"
echo ""
