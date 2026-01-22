# clopca-assistant

OpenCode MCP configuration for personal productivity tools including Gmail, Google Calendar, Google Drive, WhatsApp, and Things3 task management.

## Overview

This repository contains the MCP (Model Context Protocol) server configurations for OpenCode, enabling AI-powered control of various productivity tools.

## MCP Servers Included

| Service | Package | Description |
|---------|---------|-------------|
| Gmail | `@gongrzhe/server-gmail-autoauth-mcp` | Send, read, search emails with auto-authentication |
| Google Calendar | `@cocal/google-calendar-mcp` | Manage calendar events, check availability, multi-account support |
| Google Drive | `@anthropic/mcp-server-gdrive` | File access and search in Google Drive |
| WhatsApp | `lharries/whatsapp-mcp` | Search, read, and send WhatsApp messages |
| Things3 | `@urbanogardun/things3-mcp` | macOS task management with Things3 app |

## Prerequisites

- [OpenCode](https://opencode.ai) installed
- Node.js >= 16.0.0
- Python 3.6+ (for WhatsApp MCP)
- [UV](https://github.com/astral-sh/uv) (Python package manager)
- Go (for WhatsApp bridge)
- Things3 app (macOS only, for Things3 MCP)

## Setup Instructions

### 1. Gmail MCP Setup

1. **Create Google Cloud Project:**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select existing
   - Enable Gmail API
   - Create OAuth 2.0 credentials (Desktop app or Web application)
   - Download credentials as `gcp-oauth.keys.json`

2. **Configure credentials:**
   ```bash
   mkdir -p ~/.gmail-mcp
   mv gcp-oauth.keys.json ~/.gmail-mcp/
   ```

3. **Authenticate:**
   ```bash
   npx @gongrzhe/server-gmail-autoauth-mcp auth
   ```

### 2. Google Calendar MCP Setup

1. **Create Google Cloud Project:**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Enable Google Calendar API
   - Create OAuth 2.0 credentials (Desktop app)
   - Add your email as test user in OAuth consent screen
   - Download credentials as `gcp-oauth.keys.json`

2. **Configure credentials:**
   ```bash
   mkdir -p ~/.google-calendar-mcp
   mv gcp-oauth.keys.json ~/.google-calendar-mcp/
   ```

3. **First run will prompt for OAuth authentication in browser**

### 3. Google Drive MCP Setup

1. **Create Google Cloud Project:**
   - Enable Google Drive API
   - Create OAuth 2.0 credentials
   - Download credentials

2. **Configure credentials:**
   ```bash
   mkdir -p ~/.gdrive-mcp
   mv credentials.json ~/.gdrive-mcp/
   ```

### 4. WhatsApp MCP Setup

1. **Clone the WhatsApp MCP repository:**
   ```bash
   cd ~/.whatsapp-mcp
   git clone https://github.com/lharries/whatsapp-mcp.git .
   ```

2. **Install UV (if not installed):**
   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

3. **Run the WhatsApp bridge (first time setup):**
   ```bash
   cd ~/.whatsapp-mcp/whatsapp-bridge
   go run main.go
   ```
   
4. **Scan the QR code with WhatsApp on your phone**

5. **Keep the bridge running** when using WhatsApp MCP

### 5. Things3 MCP Setup (macOS only)

1. **Ensure Things3 is installed** from the Mac App Store

2. **Get Things3 auth token** (if required by your setup)

3. **Update the configuration** in `opencode.json` with your auth token

## Configuration

Copy the `opencode.json` file to your OpenCode configuration directory:

```bash
cp opencode.json ~/.config/opencode/opencode.json
```

Or symlink it:

```bash
ln -s $(pwd)/opencode.json ~/.config/opencode/opencode.json
```

## Usage

Once configured, you can use natural language commands in OpenCode to:

### Gmail
- "Read my latest emails"
- "Send an email to john@example.com about the meeting"
- "Search for emails from Sarah last week"
- "Create a draft email"

### Google Calendar
- "What events do I have today?"
- "Schedule a meeting tomorrow at 3pm"
- "Check my availability next week"
- "Create an event for the team standup"

### Google Drive
- "Find documents about project X"
- "List files in my Drive"
- "Search for spreadsheets modified this week"

### WhatsApp
- "Show my recent WhatsApp messages"
- "Send a message to John saying I'll be late"
- "Search for messages about the party"
- "List my WhatsApp contacts"

### Things3
- "Show my tasks for today"
- "Create a new task: Buy groceries"
- "Mark the meeting task as complete"
- "Show my projects"

## Security Notes

- OAuth credentials are stored locally and never shared
- WhatsApp messages are stored in a local SQLite database
- Review and revoke unused access in your Google Account settings
- Never commit credentials or tokens to version control

## Troubleshooting

### Gmail/Calendar OAuth Issues
- Ensure your Google Cloud project has the correct APIs enabled
- Check that your email is added as a test user
- Try deleting saved tokens and re-authenticating

### WhatsApp Connection Issues
- Make sure the WhatsApp bridge is running
- Re-scan QR code if disconnected (sessions expire after ~20 days)
- Check that Go is properly installed

### Things3 Issues
- Verify Things3 is installed and running on macOS
- Check that the auth token is correctly configured

## References

- [Gmail MCP Server](https://github.com/GongRzhe/Gmail-MCP-Server)
- [Google Calendar MCP](https://github.com/nspady/google-calendar-mcp)
- [Google Drive MCP](https://github.com/modelcontextprotocol/servers-archived/tree/main/src/gdrive)
- [WhatsApp MCP](https://github.com/lharries/whatsapp-mcp)
- [Things3 MCP](https://github.com/urbanogardun/things3-mcp)

## License

MIT
