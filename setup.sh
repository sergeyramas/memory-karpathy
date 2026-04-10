#!/usr/bin/env bash
set -euo pipefail

# Memory Karpathy — One-click setup
# Устанавливает компилятор памяти, навыки вики и подключает vault

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_DIR="$SCRIPT_DIR/vault"
COMPILER_DIR="$SCRIPT_DIR/compiler"
SKILLS_DIR="$SCRIPT_DIR/skills"
CLAUDE_DIR="$HOME/.claude"
CLAUDE_SKILLS_DIR="$CLAUDE_DIR/skills"

echo "=== Memory Karpathy Setup ==="
echo ""

# 1. Check prerequisites
echo "[1/6] Checking prerequisites..."

if ! command -v uv &>/dev/null; then
    echo "  Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
fi

if ! command -v claude &>/dev/null; then
    echo "  WARNING: Claude Code CLI not found. Hooks won't work without it."
    echo "  Install: https://claude.ai/code"
fi

echo "  OK"

# 2. Create obsidian-wiki config
echo "[2/6] Configuring wiki paths..."

WIKI_CONFIG_DIR="$HOME/.obsidian-wiki"
mkdir -p "$WIKI_CONFIG_DIR"

if [ -f "$WIKI_CONFIG_DIR/config" ]; then
    echo "  Config exists at $WIKI_CONFIG_DIR/config"
    source "$WIKI_CONFIG_DIR/config"
    echo "  Vault: $OBSIDIAN_VAULT_PATH"
else
    cat > "$WIKI_CONFIG_DIR/config" << EOF
OBSIDIAN_VAULT_PATH=$VAULT_DIR
OBSIDIAN_WIKI_REPO=$SCRIPT_DIR
EOF
    echo "  Created $WIKI_CONFIG_DIR/config"
    echo "  Vault: $VAULT_DIR"
fi

# 3. Install compiler Python environment
echo "[3/6] Installing compiler dependencies..."

cd "$COMPILER_DIR"
if [ ! -d ".venv" ]; then
    uv venv
fi
uv pip install -e . 2>/dev/null || uv pip install claude-agent-sdk python-dotenv tzdata
echo "  OK"

# 4. Symlink skills to Claude Code
echo "[4/6] Linking skills to Claude Code..."

mkdir -p "$CLAUDE_SKILLS_DIR"

for skill_dir in "$SKILLS_DIR"/*/; do
    skill_name=$(basename "$skill_dir")
    target="$CLAUDE_SKILLS_DIR/$skill_name"
    if [ -L "$target" ] || [ -d "$target" ]; then
        rm -rf "$target"
    fi
    ln -s "$skill_dir" "$target"
    echo "  Linked: $skill_name"
done

# 5. Configure hooks
echo "[5/6] Configuring Claude Code hooks..."

SETTINGS_FILE="$CLAUDE_DIR/settings.json"

if [ -f "$SETTINGS_FILE" ]; then
    echo "  Settings file exists. Checking hooks..."
    if grep -q "session-start.py" "$SETTINGS_FILE" 2>/dev/null; then
        echo "  Hooks already configured. Skipping."
    else
        echo "  WARNING: settings.json exists but hooks not found."
        echo "  Add manually from templates/.claude/settings.json"
    fi
else
    mkdir -p "$CLAUDE_DIR"
    cp "$SCRIPT_DIR/templates/.claude/settings.json" "$SETTINGS_FILE"
    echo "  Created $SETTINGS_FILE with hooks"
fi

# 6. Create compiler directories
echo "[6/6] Creating compiler directories..."

mkdir -p "$COMPILER_DIR/daily"
mkdir -p "$COMPILER_DIR/knowledge/concepts"
mkdir -p "$COMPILER_DIR/knowledge/connections"
mkdir -p "$COMPILER_DIR/knowledge/qa"
mkdir -p "$COMPILER_DIR/reports"

# Create initial files if missing
if [ ! -f "$COMPILER_DIR/knowledge/index.md" ]; then
    cat > "$COMPILER_DIR/knowledge/index.md" << 'EOF'
# Knowledge Base Index

| Article | Summary | Compiled From | Updated |
|---------|---------|---------------|---------|
EOF
fi

if [ ! -f "$COMPILER_DIR/knowledge/log.md" ]; then
    echo "# Build Log" > "$COMPILER_DIR/knowledge/log.md"
fi

echo "  OK"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "What's installed:"
echo "  Vault:    $VAULT_DIR"
echo "  Compiler: $COMPILER_DIR"
echo "  Skills:   $CLAUDE_SKILLS_DIR ($(ls -1 "$CLAUDE_SKILLS_DIR" | wc -l | tr -d ' ') skills)"
echo ""
echo "Next steps:"
echo "  1. Open vault/ in Obsidian for visual browsing"
echo "  2. Start a Claude Code session — hooks will auto-capture knowledge"
echo "  3. In any project: ln -s $VAULT_DIR ./wiki"
echo "  4. Add AGENTS.md to your project (see docs/symlink-pattern.md)"
echo ""
echo "Manual commands:"
echo "  cd $COMPILER_DIR && uv run python scripts/compile.py     # compile daily logs"
echo "  cd $COMPILER_DIR && uv run python scripts/query.py '...' # ask questions"
echo "  cd $COMPILER_DIR && uv run python scripts/lint.py        # health check"
