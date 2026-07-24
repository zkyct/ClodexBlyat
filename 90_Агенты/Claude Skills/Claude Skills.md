---
type: claude-skills-library
updated: 2026-07-24
tags:
  - claude
  - skills
---

# Библиотека skills Claude

Скиллы для **Claude Code**. Синхронизируются с GitHub вместе с [[Codex Skills]]; личные заметки vault не публикуются.

## Скиллы

- **llm-wiki** — построение вики-слоя знаний в Obsidian из больших массивов данных (комментарии, отзывы, чаты). Один раз чистит и структурирует данные в связанные страницы с графом (кластеры, вопросы, идеи контента, риски), дальше работает по summary и графу. Локальный git-автосейв.
- **nether-improve** — «Улучшатель Рома Райт»: превращает сырые запросы, идеи и черновики в качественные, готовые к работе промты для ChatGPT / Claude / Gemini / Cursor / Midjourney / n8n.

## Файлы

- `llm-wiki/SKILL.md` — основной скилл, плюс:
  - `page-templates/` — шаблоны страниц (кластер, вопрос, идея контента, риск, источник);
  - `reference/` — мастер-промт и шаблон `CLAUDE.md`;
  - `scripts/` — `new-project.ps1`, `save.ps1`, `sync.ps1`.
- `nether-improve/SKILL.md`

## Связанное

- [[Codex Skills]]
- [[_MOC]]
