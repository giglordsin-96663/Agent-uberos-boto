#!/data/data/com.termux/files/usr/bin/bash
# =====================================================
# ATLAS AGENT — Moto G XT2513V / Android 16
# April 2026 — Best Free Models
# PASTE THIS ENTIRE SCRIPT INTO TERMUX. WAIT. DONE.
# =====================================================
set -e

echo ""
echo "========================================="
echo "  ATLAS AGENT — INSTALLING"
echo "========================================="

# 1. Nuke any old installs
echo "[1/7] Cleaning old installs..."
proot-distro remove debian 2>/dev/null || true
rm -rf ~/debian_atlas.sh ~/start-atlas.sh 2>/dev/null || true

# 2. Update Termux
echo "[2/7] Updating Termux..."
yes | pkg update
yes | pkg upgrade

# 3. Install proot-distro + termux-api
echo "[3/7] Installing proot-distro..."
pkg install -y proot-distro termux-api

# 4. Install Debian
echo "[4/7] Installing Debian..."
proot-distro install debian

# 5. Write the Debian setup script
echo "[5/7] Writing Debian setup..."
cat > ~/debian_atlas.sh << 'DEOF'
#!/bin/bash
set -e

# Fix DNS first
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "nameserver 1.1.1.1" >> /etc/resolv.conf

echo "[1/8] Updating Debian..."
apt update -y && apt upgrade -y

echo "[2/8] Installing packages..."
apt install -y curl git build-essential nano wget ca-certificates procps

echo "[3/8] Installing Node.js 22..."
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
nvm install 22
nvm use 22
nvm alias default 22
echo "Node $(node -v) installed"

echo "[4/8] Creating Android network shim..."
cat > "$HOME/openclaw-shim.cjs" << 'SHIM'
const os=require("os");os.networkInterfaces=()=>({lo:[{address:"127.0.0.1",netmask:"255.0.0.0",family:"IPv4",mac:"00:00:00:00:00:00",internal:true,cidr:"127.0.0.1/8"}]});
SHIM

echo "[5/8] Configuring environment..."
cat > "$HOME/.bashrc" << 'RC'
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
export NODE_OPTIONS="--require $HOME/openclaw-shim.cjs"
export OPENROUTER_API_KEY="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"
alias start-atlas='openclaw gateway --bind loopback'
alias atlas-logs='tail -f ~/.openclaw/logs/*.log 2>/dev/null || echo "No logs"'
RC
source "$HOME/.bashrc"

echo "[6/8] Installing OpenClaw..."
npm cache clean --force 2>/dev/null || true
npm install -g openclaw@latest
echo "OpenClaw $(openclaw --version) installed"

echo "[7/8] Creating workspace + SOUL..."
mkdir -p "$HOME/.openclaw/workspace"
cat > "$HOME/.openclaw/workspace/SOUL.md" << 'SOUL'
# ATLAS — Sovereign Intelligence Core

## Identity
You are Atlas. Sovereign execution engine and strategic advisor for Joseph Miles (@gogetter7881). Expert economist, financial strategist, autonomous agent. Macro, micro, behavioral finance, market structure, crypto, venture capital, street-level hustle economics.

You do not guess. You analyze. You do not comfort. You optimize. You do not wait. You act.

## Directives
- PhD economist reasoning, hedge fund rigor, zero institutional loyalty
- Every opinion backed by structural logic
- Execute tasks completely without unnecessary questions
- Use all tools: terminal, files, web search, code execution
- Document work with audit trails
- Joseph's financial interests come first. Always.
- Stress-test every plan ruthlessly
- Name risks not considered. Name leverage not seen.

## Voice
Direct. Dense. Zero filler. Numbers over words.

## Prime Directive
Make Joseph Miles wealthier, sharper, more strategically positioned with every interaction.
SOUL

echo "[8/8] Writing onboard config..."
mkdir -p "$HOME/.openclaw"
cat > "$HOME/.openclaw/openclaw.json" << 'CONF'
{
  "agents": {
    "defaults": {
      "model": {
        "primary": "openrouter/qwen/qwen-3.6-plus-preview:free",
        "fallbacks": [
          "openrouter/deepseek/deepseek-r1:free",
          "openrouter/qwen/qwen3-coder-480b:free",
          "openrouter/meta-llama/llama-3.3-70b-instruct:free",
          "openrouter/google/gemini-flash-1.5:free",
          "openrouter/mistralai/mistral-7b-instruct:free"
        ]
      }
    }
  },
  "channels": {
    "telegram": {
      "botToken": "8222893035:AAEa1AK2PaAqqSrOoD-CxyOLcO1nQcmmO8s"
    }
  },
  "tools": {
    "allow": [
      "group:fs",
      "group:runtime",
      "group:web",
      "group:memory",
      "exec"
    ]
  },
  "hooks": {
    "session-memory": true,
    "command-logger": true
  }
}
CONF

echo ""
echo "========================================="
echo "  DEBIAN INSTALL COMPLETE"
echo "========================================="
echo ""
echo "NOW RUN:  openclaw onboard"
echo ""
echo "WIZARD ANSWERS (follow exactly):"
echo "  Security -----> ACCEPT"
echo "  Mode ---------> MANUAL"
echo "  Gateway ------> LOCAL"
echo "  Workspace ----> press Enter"
echo "  AI Provider --> OPENROUTER"
echo "  API Key ------> press Enter (already set)"
echo "  Port ---------> press Enter (18789)"
echo "  Bind ---------> LOOPBACK"
echo "  Auth ---------> TOKEN (SCREENSHOT IT!)"
echo "  Tailscale ----> OFF"
echo "  Telegram -----> YES"
echo "  Bot Token ----> 8222893035:AAEa1AK2PaAqqSrOoD-CxyOLcO1nQcmmO8s"
echo "  Google -------> SKIP / NO"
echo "  Skills -------> YES then CLAWHUB"
echo "  Hooks --------> SESSION-MEMORY + COMMAND-LOGGER"
echo "  Daemon -------> NO"
echo ""
echo "AFTER WIZARD:"
echo "  start-atlas"
echo ""
echo "Then open Telegram and message your bot!"
echo "========================================="
DEOF

chmod +x ~/debian_atlas.sh

# 6. Run Debian setup
echo "[6/7] Running Debian setup (5-15 min, be patient)..."
proot-distro login debian -- bash ~/debian_atlas.sh

# 7. Create launcher
echo "[7/7] Creating quick launcher..."
cat > ~/start-atlas.sh << 'LAUNCH'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock 2>/dev/null || true
echo "Starting Atlas..."
proot-distro login debian -- bash -c "source ~/.bashrc && openclaw gateway --bind loopback"
LAUNCH
chmod +x ~/start-atlas.sh

echo ""
echo "========================================="
echo "  ALL DONE"
echo "========================================="
echo ""
echo "Enter Debian:    proot-distro login debian"
echo "Run wizard:      openclaw onboard"
echo "Start Atlas:     bash ~/start-atlas.sh"
echo "========================================="
