#!/usr/bin/env bash
# ==============================================================================
# sync_agent_harness.sh
# 
# Synchronizes and maintains configuration alignment, custom skills, and MCP 
# configurations across Claude Code, Gemini/Antigravity CLI, and Codex CLI.
# ==============================================================================

set -euo pipefail

echo "========================================="
echo "🔄 Starting Agent Harness Synchronization"
echo "========================================="

# Paths
AGENT_SKILLS_DIR="$HOME/.agents/skills"
GOVERNANCE_FILE="$HOME/.agents/GOVERNANCE.md"

# 1. Ensure Hub Directories Exist
mkdir -p "$AGENT_SKILLS_DIR"

# 2. Synchronize Governance Rulebook links
echo "📄 Syncing Governance Rulebook links..."

# Gemini/Antigravity (use @ reference instead of symlink to prevent magpie overwrite penetration; D-2)
GEMINI_MD="$HOME/.gemini/GEMINI.md"
if [ -L "$GEMINI_MD" ]; then
  rm -f "$GEMINI_MD"
  printf "@~/.agents/GOVERNANCE.md\n@~/.agents/pstack-models.md\n" > "$GEMINI_MD"
  echo "  - Converted ~/.gemini/GEMINI.md from symlink to @ reference"
elif [ ! -f "$GEMINI_MD" ]; then
  mkdir -p "$(dirname "$GEMINI_MD")"
  printf "@~/.agents/GOVERNANCE.md\n@~/.agents/pstack-models.md\n" > "$GEMINI_MD"
  echo "  - Created ~/.gemini/GEMINI.md with @ references"
else
  echo "  - ~/.gemini/GEMINI.md already exists as regular file (preserved)"
fi

# Claude Code
CLAUDE_MD="$HOME/.claude/CLAUDE.md"
if [ -f "$CLAUDE_MD" ]; then
  if ! grep -q "@$GOVERNANCE_FILE" "$CLAUDE_MD"; then
    # Prepend reference
    printf "%s\n%s\n" "@$GOVERNANCE_FILE" "$(cat "$CLAUDE_MD")" > "$CLAUDE_MD"
    echo "  - Added GOVERNANCE.md reference to ~/.claude/CLAUDE.md"
  fi
else
  mkdir -p "$(dirname "$CLAUDE_MD")"
  echo -e "@$GOVERNANCE_FILE\n@RTK.md" > "$CLAUDE_MD"
  echo "  - Created ~/.claude/CLAUDE.md referencing GOVERNANCE.md"
fi

# Codex
CODEX_AGENTS="$HOME/.codex/AGENTS.md"
if [ -f "$CODEX_AGENTS" ]; then
  if ! grep -q "@$GOVERNANCE_FILE" "$CODEX_AGENTS"; then
    printf "%s\n%s\n" "@$GOVERNANCE_FILE" "$(cat "$CODEX_AGENTS")" > "$CODEX_AGENTS"
    echo "  - Added GOVERNANCE.md reference to ~/.codex/AGENTS.md"
  fi
else
  mkdir -p "$(dirname "$CODEX_AGENTS")"
  echo -e "@$GOVERNANCE_FILE\n@/Users/kucia/.codex/RTK.md\n@/Users/kucia/.codex/CODEX_GOVERNANCE.md" > "$CODEX_AGENTS"
  echo "  - Created ~/.codex/AGENTS.md referencing GOVERNANCE.md"
fi

# Hermes
HERMES_SOUL="$HOME/.hermes/SOUL.md"
if [ -f "$HERMES_SOUL" ]; then
  if ! grep -q "GOVERNANCE.md" "$HERMES_SOUL"; then
    echo "  - [WARNING] Hermes SOUL.md missing GOVERNANCE.md reference! Check ~/.hermes/SOUL.md"
  else
    echo "  - Hermes SOUL.md is correctly aligned with GOVERNANCE.md."
  fi
fi

# 3. Synchronize Skills from Repositories
echo "⚙️  Syncing agent skills..."

link_skill() {
  local src_dir="$1"
  local skill_name="$2"
  
  if [ -d "$src_dir" ] && [ -f "$src_dir/SKILL.md" ]; then
    ln -sfn "$src_dir" "$AGENT_SKILLS_DIR/$skill_name"
    echo "  [Skills] Linked: $skill_name"
  fi
}

# Sync core pstack quality skills across all active harnesses (ADR-V-098/099 visibility fix)
PSTACK_SKILLS_DIR="$HOME/.agents/vendor/pstack/skills"
if [ -d "$PSTACK_SKILLS_DIR" ]; then
  PSTACK_CORE_SKILLS=(
    poteto-mode setup-pstack create-verification-skill maintain-verification-skill
    interrogate arena blast-radius ketchup ketchup-video
    no-comments unslop tdd statechart create-formal-verification-skill
  )
  HARNESS_SKILL_DIRS=(
    "$HOME/.claude/skills"
    "$HOME/.codex/skills"
    "$HOME/.codebuddy/skills"
    "$HOME/.workbuddy/skills"
    "$HOME/.workbuddy-ai/skills"
    "$HOME/.hermes/skills/software-development"
    "$HOME/.gemini/config/skills"
    "$HOME/.gemini/skills"
  )
  for sname in "${PSTACK_CORE_SKILLS[@]}"; do
    src="$PSTACK_SKILLS_DIR/$sname"
    if [ -d "$src" ] && [ -f "$src/SKILL.md" ]; then
      link_skill "$src" "$sname"
      for hdir in "${HARNESS_SKILL_DIRS[@]}"; do
        mkdir -p "$hdir"
        ln -sfn "$src" "$hdir/$sname"
      done
    fi
  done
  echo "  [Skills] Synced ${#PSTACK_CORE_SKILLS[@]} core pstack skills across ${#HARNESS_SKILL_DIRS[@]} harness skill dirs"
fi

# Sync WorkBuddy skills (run-loop)
if [ -d "$HOME/.workbuddy/skills" ]; then
  for skill_path in "$HOME/.workbuddy/skills"/*; do
    if [ -d "$skill_path" ]; then
      name=$(basename "$skill_path")
      link_skill "$skill_path" "$name"
      mkdir -p "$HOME/.hermes/skills/software-development"
      ln -sfn "$skill_path" "$HOME/.hermes/skills/software-development/$name"
    fi
  done
fi

# Sync Superpowers skills
if [ -d "$HOME/.codex/superpowers/skills" ]; then
  for skill_path in "$HOME/.codex/superpowers/skills"/*; do
    if [ -d "$skill_path" ]; then
      name=$(basename "$skill_path")
      link_skill "$skill_path" "$name"
    fi
  done
fi

# Sync PUA skills
if [ -d "$HOME/.codex/pua/skills" ]; then
  for skill_path in "$HOME/.codex/pua/skills"/*; do
    if [ -d "$skill_path" ]; then
      name=$(basename "$skill_path")
      link_skill "$skill_path" "$name"
    fi
  done
fi

# Sync Awesome Claude Skills
AWESOME_CLAUDE_DIR="$HOME/awesome-claude-skills"
if [ -d "$AWESOME_CLAUDE_DIR" ]; then
  for skill_path in "$AWESOME_CLAUDE_DIR"/*; do
    if [ -d "$skill_path" ] && [ "$(basename "$skill_path")" != "composio-skills" ] && [ "$(basename "$skill_path")" != ".git" ]; then
      name=$(basename "$skill_path")
      link_skill "$skill_path" "$name"
    fi
  done
  
  # Link composio automation skills if present
  if [ -d "$AWESOME_CLAUDE_DIR/composio-skills" ]; then
    for comp_skill in "$AWESOME_CLAUDE_DIR/composio-skills"/*; do
      if [ -d "$comp_skill" ]; then
        name=$(basename "$comp_skill")
        link_skill "$comp_skill" "$name"
      fi
    done
  fi
fi

# 4. Verify Hooks & Config Files
echo "🛡️  Verifying CLI configuration files..."

# Check Gemini settings.json
GEMINI_SETTINGS="$HOME/.gemini/settings.json"
if [ -f "$GEMINI_SETTINGS" ]; then
  if grep -q "rtk hook gemini" "$GEMINI_SETTINGS"; then
    echo "  - [Hook] Gemini RTK Hook is correctly configured."
  else
    echo "  - [WARNING] Gemini RTK Hook is missing in settings.json!"
  fi
  if grep -q "scrapling" "$GEMINI_SETTINGS"; then
    echo "  - [MCP] Gemini Scrapling MCP is correctly configured."
  fi
  if grep -q "cloakbrowser" "$GEMINI_SETTINGS"; then
    echo "  - [MCP] Gemini CloakBrowser MCP is correctly configured."
  fi
fi

# Check Codex config.toml
CODEX_CONFIG="$HOME/.codex/config.toml"
if [ -f "$CODEX_CONFIG" ]; then
  if grep -q "scrapling" "$CODEX_CONFIG"; then
    echo "  - [MCP] Codex Scrapling MCP is correctly configured."
  fi
  if grep -q "cloakbrowser" "$CODEX_CONFIG"; then
    echo "  - [MCP] Codex CloakBrowser MCP is correctly configured."
  fi
fi

echo "========================================="
echo "✅ Synchronization Finished Successfully!"
echo "========================================="
