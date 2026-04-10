---
title: Claude Code File History Recovery
aliases: [file recovery, rollback, restore]
tags: [skill, claude-code, recovery, file-history]
summary: Claude Code хранит историю файлов в ~/.claude/file-history/. Можно восстановить любую версию файла из прошлого, даже если git не зафиксировал.
sources:
  - "~/.claude/projects/-Users-user-Antigraviti-Betaline-NEW-V1/10d8467e-0134-4713-8360-3559a1616252.jsonl"
created: 2026-04-09
updated: 2026-04-09
provenance: inferred
---

# Claude Code File History Recovery

Claude Code автоматически сохраняет версии файлов при каждом редактировании.

## Где хранится

```
~/.claude/file-history/
└── <project>/<filename>/
    ├── v1_<timestamp>.bak
    ├── v2_<timestamp>.bak
    └── ...
```

## Когда использовать

Когда файл случайно перезаписан внешним инструментом (Tilda export, другой агент, скрипт) и git-история не помогает.

## Как восстановить

1. Найти файл в истории: `ls ~/.claude/file-history/<project>/<filename>/`
2. Определить нужную версию по timestamp
3. Скопировать в нужное место или сохранить как `filename_restored.ext` для сравнения

## Реальный случай (Betaline, 2026-03)

- `index.html` перезаписан с 8547 до 4463 строк около 10:24
- Claude Code сохранил v13 (02:25 ночи) и v14 (10:24)
- Восстановлен из v13 → все ночные правки восстановлены

> ⚠️ **Всегда сначала** сохраняй восстановленный файл под другим именем (`index_restored_HHMM.html`) и только потом заменяй оригинал — чтобы можно было сравнить.

## Related

- [[projects/betaline/betaline]]
- [[concepts/Karpathy-LLM-Wiki]]
