# clopca-assistant

Personal OpenCode assistant with MCP integrations for Google Workspace, WhatsApp, and Things3.

## Quick Start

```bash
cd ~/dev/github/clopca-assistant
assistant   # Starts WhatsApp bridge + OpenCode
```

Or use individual commands:
- `oc` - Just OpenCode (no WhatsApp)
- `bridge` - Just the WhatsApp bridge

## What's Included

| Service | Description |
|---------|-------------|
| **Google Workspace** | Gmail, Calendar, Drive, Docs, Sheets, Slides, Forms, Tasks |
| **WhatsApp** | Read and send messages |
| **Things3** | macOS task management |

## Full Setup (New Computer)

### Prerequisites

```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install required tools
brew install go direnv
curl -LsSf https://astral.sh/uv/install.sh | sh
```

### 1. Clone the Repository

```bash
git clone https://github.com/clopca/clopca-assistant.git ~/dev/github/clopca-assistant
cd ~/dev/github/clopca-assistant
```

### 2. Set Up direnv

Add to your `~/.zshrc` (or `~/.bashrc`):

```bash
eval "$(direnv hook zsh)"
```

Then reload:

```bash
source ~/.zshrc
```

### 3. Set Up WhatsApp MCP

```bash
cd ~/dev/github/clopca-assistant

# Install Python dependencies
cd whatsapp-mcp/whatsapp-mcp-server && uv sync && cd ../..

# Build the Go bridge (with updated fork for compatibility)
cd whatsapp-mcp/whatsapp-bridge
git remote add shyndman https://github.com/shyndman/whatsapp-mcp.git 2>/dev/null || true
git fetch shyndman
git checkout shyndman/main -- .
go mod tidy
go build -o whatsapp-bridge main.go
cd ../..
```

### 4. Set Up Things MCP

```bash
cd ~/dev/github/clopca-assistant/things-mcp
uv sync
cd ..
```

Make sure Things3 is installed and **Enable Things URLs** is turned on in Things Settings → General.

### 5. Set Up Google Workspace

#### Create OAuth Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project (e.g., `opencode-assistant`)
3. Go to **APIs & Services → OAuth consent screen**
   - Select **External** → Create
   - Fill in app name, support email, developer email
   - Add your Gmail as a test user
4. Go to **APIs & Services → Credentials**
   - Create Credentials → OAuth client ID
   - Application type: **Desktop app**
   - Copy the **Client ID** and **Client Secret**

#### Enable APIs

Click each link to enable (make sure your project is selected):
- [Gmail API](https://console.cloud.google.com/flows/enableapi?apiid=gmail.googleapis.com)
- [Calendar API](https://console.cloud.google.com/flows/enableapi?apiid=calendar-json.googleapis.com)
- [Drive API](https://console.cloud.google.com/flows/enableapi?apiid=drive.googleapis.com)
- [Docs API](https://console.cloud.google.com/flows/enableapi?apiid=docs.googleapis.com)
- [Sheets API](https://console.cloud.google.com/flows/enableapi?apiid=sheets.googleapis.com)
- [Slides API](https://console.cloud.google.com/flows/enableapi?apiid=slides.googleapis.com)
- [Forms API](https://console.cloud.google.com/flows/enableapi?apiid=forms.googleapis.com)
- [Tasks API](https://console.cloud.google.com/flows/enableapi?apiid=tasks.googleapis.com)

#### Add Credentials to Config

Edit `opencode.json` and fill in:

```json
"GOOGLE_OAUTH_CLIENT_ID": "your-client-id.apps.googleusercontent.com",
"GOOGLE_OAUTH_CLIENT_SECRET": "your-client-secret",
"USER_GOOGLE_EMAIL": "your.email@gmail.com"
```

### 6. Connect WhatsApp

Run the bridge and scan the QR code:

```bash
bridge
```

1. Open WhatsApp on your phone
2. Go to **Settings → Linked Devices**
3. Tap **Link a Device**
4. Scan the QR code

The session stays linked for ~20 days.

### 7. Allow direnv

```bash
cd ~/dev/github/clopca-assistant
direnv allow
```

### 8. AWS Bedrock Setup (Optional)

If using AWS Bedrock instead of direct Anthropic API:

#### Add to ~/.zshrc

```bash
# AWS Bedrock for Claude
export AWS_BEARER_TOKEN_BEDROCK="your-bedrock-token-here"

# Uncomment these to enable Bedrock as default provider
# export CLAUDE_CODE_USE_BEDROCK=1
# export ANTHROPIC_MODEL="global.anthropic.claude-opus-4-5-20251101-v1:0"
```

Then reload:

```bash
source ~/.zshrc
```

#### Updating the Token

Bedrock tokens expire periodically. When you get a new token:

```bash
# Edit ~/.zshrc and update AWS_BEARER_TOKEN_BEDROCK
# Then reload:
source ~/.zshrc
```

Since OpenCode runs in the shell, it inherits environment variables directly from `~/.zshrc`.

## Usage

### Start Everything

```bash
cd ~/dev/github/clopca-assistant
assistant
```

### Example Commands in OpenCode

**Google Workspace:**
- "What's on my calendar today?"
- "Send an email to john@example.com about the meeting"
- "Find documents about project X"

**WhatsApp:**
- "Show my recent WhatsApp messages"
- "Send a message to John saying I'll be late"

**Things3:**
- "What's on my todo list today?"
- "Create a task to review the report"

## Folder Structure

```
clopca-assistant/
├── opencode.json           # MCP configuration
├── bin/
│   ├── assistant           # Start bridge + OpenCode
│   └── bridge              # Start WhatsApp bridge only
├── whatsapp-mcp/
│   ├── whatsapp-bridge/    # Go bridge (connects to WhatsApp)
│   └── whatsapp-mcp-server/ # Python MCP server
├── things-mcp/             # Things3 MCP server
└── .envrc                  # direnv config (adds bin to PATH)
```

## Troubleshooting

### WhatsApp "Client outdated" Error

The whatsmeow library needs periodic updates. Run:

```bash
cd whatsapp-mcp/whatsapp-bridge
git fetch shyndman
git checkout shyndman/main -- .
go mod tidy
go build -o whatsapp-bridge main.go
```

### WhatsApp Shows Empty

The bridge needs to be running. Start it with `bridge` or use `assistant`.

### Google OAuth Issues

- Make sure your email is added as a test user in OAuth consent screen
- Delete saved tokens and re-authenticate if needed
- Check that all required APIs are enabled

### Things MCP Not Working

- Ensure Things3 is installed
- Enable "Things URLs" in Things Settings → General

## Clawdbot Setup (WhatsApp AI Agent)

Clawdbot is a separate WhatsApp AI agent that runs independently from OpenCode.

### Installation

See [Clawdbot docs](https://docs.clawd.bot/install/installer) for installation.

### Configuration

Config file location: `~/.clawdbot/clawdbot.json`

### Bedrock Setup (AWS Claude API)

Clawdbot can use AWS Bedrock for Claude models. Setup:

#### 1. Get a Bedrock Token

Obtain an `AWS_BEARER_TOKEN_BEDROCK` from your AWS Bedrock access portal.

#### 2. Create the Environment File

```bash
# Create/edit ~/.clawdbot/.env
echo 'AWS_BEARER_TOKEN_BEDROCK="your-token-here"' > ~/.clawdbot/.env
```

#### 3. Configure the Provider in clawdbot.json

Add the `models.providers` section to `~/.clawdbot/clawdbot.json`:

```json
{
  "models": {
    "providers": {
      "amazon-bedrock": {
        "baseUrl": "https://bedrock-runtime.us-east-1.amazonaws.com",
        "api": "bedrock-converse-stream",
        "auth": "aws-sdk",
        "models": [
          {
            "id": "global.anthropic.claude-opus-4-5-20251101-v1:0",
            "name": "Claude Opus 4.5 (Bedrock)",
            "reasoning": true,
            "input": ["text"],
            "cost": { "input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0 },
            "contextWindow": 200000,
            "maxTokens": 8192
          }
        ]
      }
    }
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "amazon-bedrock/global.anthropic.claude-opus-4-5-20251101-v1:0"
      }
    }
  }
}
```

#### 4. Restart Clawdbot

```bash
clawdbot gateway restart
```

### Common Commands

| Command | Description |
|---------|-------------|
| `clawdbot gateway install` | Install as background service |
| `clawdbot gateway start` | Start the service |
| `clawdbot gateway stop` | Stop the service |
| `clawdbot gateway restart` | Restart (after config changes) |
| `clawdbot gateway status` | Check if running |
| `clawdbot gateway run` | Run in foreground (for debugging) |
| `clawdbot dashboard` | Open web dashboard |
| `clawdbot doctor` | Health check + fixes |
| `clawdbot logs` | View logs |

### Updating Bedrock Token

When the token expires (error: "security token expired"):

1. Get a new token from your Bedrock access portal
2. Update `~/.clawdbot/.env`:
   ```bash
   echo 'AWS_BEARER_TOKEN_BEDROCK="new-token-here"' > ~/.clawdbot/.env
   ```
3. Restart: `clawdbot gateway restart`

### Key Files

| File | Purpose |
|------|---------|
| `~/.clawdbot/clawdbot.json` | Main configuration |
| `~/.clawdbot/.env` | Environment variables (API keys, tokens) |
| `~/.clawdbot/logs/gateway.log` | Gateway logs |
| `~/Library/LaunchAgents/com.clawdbot.gateway.plist` | macOS service definition |

### Troubleshooting

**"Security token expired"**
- Get a new Bedrock token and update `~/.clawdbot/.env`

**Gateway not picking up env vars**
- LaunchAgent doesn't inherit shell env vars
- Always put tokens in `~/.clawdbot/.env`, not `~/.zshrc`

**Service not starting after stop**
- Run `clawdbot gateway install` to re-register the service

### References

- [Clawdbot Docs](https://docs.clawd.bot)
- [Bedrock Setup](https://docs.clawd.bot/bedrock)
- [Environment Variables](https://docs.clawd.bot/environment)

---

## References

- [Google Workspace MCP](https://github.com/taylorwilsdon/google_workspace_mcp)
- [WhatsApp MCP](https://github.com/lharries/whatsapp-mcp) (using [shyndman fork](https://github.com/shyndman/whatsapp-mcp) for compatibility)
- [Things MCP](https://github.com/hald/things-mcp)
- [OpenCode](https://opencode.ai)
- [direnv](https://direnv.net)
