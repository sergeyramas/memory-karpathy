# Architecture / Архитектура системы

> Персональная база знаний, компилируемая из AI-разговоров.
> Вдохновлено [Andrej Karpathy's LLM Knowledge Base](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).

## The Compiler Analogy / Аналогия компилятора

```
daily/          = source code       (разговоры — сырой материал)
LLM             = compiler          (извлекает и организует знания)
knowledge/      = executable        (структурированная, запрашиваемая база)
lint            = test suite        (проверки целостности)
queries         = runtime           (использование знаний)
```

## System Overview / Обзор системы

```
┌─────────────────────────────────────────────────────────────────┐
│                    YOUR WORK SESSION                            │
│                                                                 │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐                  │
│  │ Project A│    │ Project B│    │ Project C│  ...              │
│  │  (Ebay)  │    │(Betaline)│    │  (Bot)   │                  │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘                  │
│       │               │               │                         │
│       │  ./wiki ──────────────────────────── symlink            │
│       │               │               │         │               │
│       ▼               ▼               ▼         ▼               │
│  ┌─────────────────────────────────────────────────┐           │
│  │              Obsidian Vault                      │           │
│  │  /Users/user/Obsidian Vault/obsidian-ramos                      │           │
│  │                                                  │           │
│  │  index.md ── Master Index (retrieval mechanism)  │           │
│  │  log.md ──── Build Log (append-only)             │           │
│  │  concepts/ ─ Atomic knowledge articles           │           │
│  │  entities/ ─ People, tools, services             │           │
│  │  skills/ ─── Reusable patterns                   │           │
│  │  projects/ ─ Per-project knowledge               │           │
│  │  synthesis/  Cross-cutting insights              │           │
│  └──────────────────────┬──────────────────────────┘           │
│                         │                                       │
└─────────────────────────┼───────────────────────────────────────┘
                          │
          ┌───────────────┼───────────────┐
          │               │               │
          ▼               ▼               ▼
   ┌─────────────┐ ┌───────────┐ ┌──────────────┐
   │  Wiki Skills│ │ Compiler  │ │ Claude Memory│
   │  (14 skills)│ │ (hooks +  │ │ (.claude/    │
   │             │ │  scripts) │ │  projects/)  │
   └─────────────┘ └───────────┘ └──────────────┘
```

## Data Flow / Поток данных

```
                    ┌──────────────────────────────┐
                    │     Claude Code Session       │
                    └──────┬───────────────┬───────┘
                           │               │
                    START  │               │  END
                           ▼               ▼
              ┌────────────────┐  ┌─────────────────┐
              │ session-start  │  │  session-end     │
              │    hook        │  │    hook          │
              │                │  │                  │
              │ Reads:         │  │ Reads:           │
              │ - index.md     │  │ - transcript     │
              │ - daily log    │  │   (.jsonl)       │
              │                │  │                  │
              │ Injects into   │  │ Spawns:          │
              │ conversation   │  │ flush.py (bg)    │
              └────────────────┘  └────────┬────────┘
                                           │
                                           ▼
                                  ┌─────────────────┐
                                  │    flush.py      │
                                  │  (background)    │
                                  │                  │
                                  │ Claude Agent SDK │
                                  │ extracts key     │
                                  │ knowledge from   │
                                  │ conversation     │
                                  │                  │
                                  │ Appends to:      │
                                  │ daily/YYYY-MM-DD │
                                  └────────┬────────┘
                                           │
                                    after 18:00?
                                           │
                                    YES    ▼
                                  ┌─────────────────┐
                                  │   compile.py     │
                                  │  (background)    │
                                  │                  │
                                  │ Claude Agent SDK │
                                  │ compiles daily   │
                                  │ logs into wiki   │
                                  │ articles         │
                                  │                  │
                                  │ Creates/updates: │
                                  │ knowledge/       │
                                  │   concepts/      │
                                  │   connections/   │
                                  │   index.md       │
                                  └─────────────────┘


            ┌─────────────────┐
            │  pre-compact    │
            │    hook         │
            │                 │
            │ Same as         │   Fires BEFORE Claude Code
            │ session-end     │   auto-compacts context window.
            │ but fires when  │   Captures knowledge that would
            │ context fills   │   otherwise be lost to
            │                 │   summarization.
            └─────────────────┘
```

## Three Memory Layers / Три слоя памяти

```
Layer 1: Claude Native Memory
├── .claude/projects/<project>/memory/
├── MEMORY.md (index)
├── Auto-loaded per project
└── Good for: user prefs, project config, quick facts

Layer 2: Memory Compiler (Karpathy pattern)
├── Hooks: session-start → session-end → flush → compile
├── daily/ → knowledge/ (concepts, connections, qa)
├── Automatic capture + end-of-day compilation
└── Good for: lessons learned, decisions, patterns

Layer 3: Obsidian Wiki (Structured knowledge base)
├── Skills: wiki-update, wiki-query, wiki-lint, etc.
├── Manual trigger via /wiki-update
├── PARA structure (Projects/Areas/Resources)
└── Good for: project docs, SOPs, cross-project synthesis
```

## Wiki Skills / Навыки вики

| Skill | Purpose | Trigger |
|-------|---------|---------|
| `wiki-update` | Sync project knowledge to vault | `/wiki-update` |
| `wiki-query` | Ask questions to the knowledge base | `/wiki-query` |
| `wiki-lint` | Health checks (broken links, orphans) | `/wiki-lint` |
| `wiki-setup` | Initialize new vault | `/wiki-setup` |
| `wiki-status` | Show sync status and delta | `/wiki-status` |
| `wiki-export` | Export to JSON/GraphML/Neo4j | `/wiki-export` |
| `wiki-rebuild` | Archive and rebuild from scratch | `/wiki-rebuild` |
| `wiki-ingest` | Ingest external documents | `/wiki-ingest` |
| `data-ingest` | Ingest raw text/chat exports | `/data-ingest` |
| `claude-history-ingest` | Ingest Claude Code conversations | `/claude-history-ingest` |
| `cross-linker` | Find missing cross-references | `/cross-linker` |
| `tag-taxonomy` | Enforce consistent tagging | `/tag-taxonomy` |
| `llm-wiki` | Foundational knowledge distillation | `/llm-wiki` |
| `skill-creator` | Create/modify/measure skills | `/skill-creator` |

## Compiler Scripts / Скрипты компилятора

| Script | Purpose | Cost |
|--------|---------|------|
| `flush.py` | Extract knowledge from conversations | ~$0.02-0.05/session |
| `compile.py` | Compile daily logs into articles | ~$0.45-0.65/log |
| `query.py` | Index-guided retrieval (no RAG) | ~$0.15-0.25/query |
| `lint.py` | 7 health checks | ~$0.15-0.25 (with LLM) |

## Cross-Machine Pattern / Паттерн для нескольких машин

```
LOCAL MACHINE (Mac)                    VPS (Linux)
┌──────────────────────┐     ┌──────────────────────┐
│ ~/Antigraviti/Ebay/  │     │ /root/.openclaw/     │
│   wiki/ ─→ vault     │     │   wiki/ ─→ vault     │
│   AGENTS.md          │     │   AGENTS.md          │
│                      │     │                      │
│ ~/Obsidian Vault/obsidian-ramos/    │     │ /root/obsidian-ramos/│
│   (Obsidian vault)   │     │   (git clone)        │
│                      │     │                      │
│ ~/.claude-memory-    │     │ ~/.claude-memory-    │
│   compiler/          │     │   compiler/          │
│   (hooks + scripts)  │     │   (hooks + scripts)  │
└──────────────────────┘     └──────────────────────┘
         │                            │
         └────────── git sync ────────┘
```

Each project has:
- `AGENTS.md` — tells any AI agent where the wiki is and how to use it
- `wiki/` symlink — points to local vault path
- The symlink target differs per machine, but the rule `./wiki/index.md` is universal

## Page Format / Формат страниц

```yaml
---
title: Page Title
category: concepts          # concepts | entities | skills | projects | synthesis
tags: [tag1, tag2]
sources: [projects/ebay-automation]
summary: >-
  One-line description for index retrieval.
provenance:
  extracted: 0.6            # directly from code/docs
  inferred: 0.35            # reasoning about why
  ambiguous: 0.05           # conflicting sources
created: 2026-04-10
updated: 2026-04-10
---

# Page Title

Content with [[wikilinks]] to other pages.
```

## Why No RAG / Почему без RAG

At personal knowledge base scale (50-500 articles), the LLM reading a structured index outperforms cosine similarity. The LLM understands what the question is really asking and selects pages accordingly. Embeddings find similar words; the LLM finds relevant concepts.

Scale threshold: ~2,000+ articles / ~2M+ tokens — then add hybrid RAG.

## File Tree / Дерево файлов

```
memory-karpathy/
├── README.md                    # Instructions (human + agent)
├── ARCHITECTURE.md              # This file
├── setup.sh                     # One-click deployment
├── .gitignore
│
├── compiler/                    # Memory compiler engine
│   ├── AGENTS.md                # Full schema reference
│   ├── pyproject.toml           # Python dependencies
│   ├── hooks/
│   │   ├── session-start.py     # Injects knowledge into sessions
│   │   ├── session-end.py       # Captures conversations
│   │   └── pre-compact.py       # Safety net before compaction
│   └── scripts/
│       ├── compile.py           # Daily logs → knowledge articles
│       ├── flush.py             # Conversation → daily logs
│       ├── query.py             # Ask the knowledge base
│       ├── lint.py              # 7 health checks
│       ├── config.py            # Path constants
│       └── utils.py             # Shared helpers
│
├── skills/                      # 14 wiki manipulation skills
│   ├── wiki-update/             # Sync project to wiki
│   ├── wiki-query/              # Query knowledge base
│   ├── wiki-lint/               # Audit wiki health
│   ├── wiki-setup/              # Initialize vault
│   ├── wiki-status/             # Show sync delta
│   ├── wiki-export/             # Export to JSON/GraphML
│   ├── wiki-rebuild/            # Archive and rebuild
│   ├── wiki-ingest/             # Ingest documents
│   ├── data-ingest/             # Ingest raw text
│   ├── claude-history-ingest/   # Ingest Claude conversations
│   ├── cross-linker/            # Fix cross-references
│   ├── tag-taxonomy/            # Enforce tags
│   ├── llm-wiki/                # Knowledge distillation
│   └── skill-creator/           # Create/modify skills
│
├── vault/                       # Knowledge vault snapshot
│   ├── .manifest.json           # Ingestion tracking
│   ├── index.md                 # Master index
│   ├── log.md                   # Build log
│   ├── concepts/                # Atomic knowledge
│   ├── entities/                # People, tools
│   ├── skills/                  # Reusable patterns
│   └── projects/                # Per-project knowledge
│
├── templates/                   # Setup templates
│   └── .claude/
│       └── settings.json        # Hook configuration
│
└── docs/
    └── symlink-pattern.md       # Cross-machine wiki access
```
