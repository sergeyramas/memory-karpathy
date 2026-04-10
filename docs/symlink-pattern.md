# Cross-Machine Wiki Access via Symlinks

## Problem

AI agents need to read the wiki from any project directory. The vault path differs per machine:
- Mac: `/Users/user/Obsidian Vault/obsidian-ramos`
- VPS: `/root/obsidian-ramos`

## Solution

Every project gets a `wiki/` symlink pointing to the local vault path.

```bash
# Mac
cd ~/Antigraviti/Ebay
ln -s "/Users/user/Obsidian Vault/obsidian-ramos" ./wiki

# VPS
cd /root/.openclaw/workspace/ebay_automation
ln -s /root/obsidian-ramos ./wiki
```

## AGENTS.md Template

Put this in each project root:

```markdown
# AGENTS.md

## Wiki Integration

wiki_path: ./wiki

Read these files first:
- `./wiki/index.md` — knowledge base index
- `./wiki/projects/<project>/...` — project-specific knowledge
- `./wiki/log.md` — recent changes
```

The rule `./wiki/index.md` works on every machine regardless of OS or user.

## Setup on a new machine

1. Clone the vault: `git clone <vault-repo> "~/Obsidian Vault/obsidian-ramos"`
2. In each project: `ln -s "~/Obsidian Vault/obsidian-ramos" ./wiki`
3. Add `wiki` to `.gitignore` (it's a local symlink, not committed)

## Syncing the vault

Use git to sync vault between machines:

```bash
# After wiki-update on Mac
cd "~/Obsidian Vault/obsidian-ramos" && git add -A && git commit -m "wiki sync" && git push

# On VPS
cd "~/Obsidian Vault/obsidian-ramos" && git pull
```

Or automate with a cron job / post-session hook.
