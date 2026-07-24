<#
.SYNOPSIS
  Разворачивает скелет LLM-Wiki проекта (папки + CLAUDE.md + шаблоны + стабы).
  Токены не тратятся — всё делает скрипт.
.EXAMPLE
  ./new-project.ps1 -ProjectSlug "neuropros-comments-wiki"
#>
param(
    [Parameter(Mandatory = $true)][string]$ProjectSlug,
    [string]$OutputRoot = "D:\Obsidian\планы заметки\LLM-Wiki",
    [string]$SkillRoot  = "C:\Users\Артём\.claude\skills\llm-wiki",
    [string]$Goal = "<заполни: что нужно понять по комментариям>"
)

$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$root = Join-Path $OutputRoot $ProjectSlug
$today = Get-Date -Format "yyyy-MM-dd"

if (Test-Path $root) {
    Write-Host "ВНИМАНИЕ: проект уже существует: $root (скелет не перезаписывается)"
}

$dirs = @(
    "raw\sources", "raw\assets",
    "wiki", "wiki\concepts", "wiki\entities", "wiki\sources", "wiki\clusters",
    "wiki\questions", "wiki\comparisons", "wiki\content-ideas", "wiki\risks",
    "templates"
)
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path (Join-Path $root $d) | Out-Null }

# CLAUDE.md из шаблона с подстановкой
$claudeSrc = Join-Path $SkillRoot "reference\claude-md-template.md"
$claude = (Get-Content -LiteralPath $claudeSrc -Raw -Encoding UTF8).Replace("{{PROJECT}}", $ProjectSlug).Replace("{{DATE}}", $today)
if ($Goal -notmatch "^<") { $claude = $claude.Replace("<заполни при старте: что нужно понять>", $Goal) }
[System.IO.File]::WriteAllText((Join-Path $root "CLAUDE.md"), $claude, $utf8)

# Шаблоны страниц -> templates/  (подставляем дату)
Get-ChildItem -LiteralPath (Join-Path $SkillRoot "page-templates") -Filter *.md | ForEach-Object {
    $t = (Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8).Replace("{{DATE}}", $today)
    [System.IO.File]::WriteAllText((Join-Path $root "templates\$($_.Name)"), $t, $utf8)
}

function New-Stub($rel, $content) {
    $p = Join-Path $root $rel
    if (-not (Test-Path $p)) { [System.IO.File]::WriteAllText($p, $content, $utf8) }
}

New-Stub "wiki\index.md" @"
# $ProjectSlug — LLM Wiki

> Точка входа. Читай ЭТОТ файл первым, потом только нужные страницы.

## Статус
- создано: $today
- goal: $Goal
- источников: 0
- проанализировано комментов: 0

## Карта
- [[dataset-profile]]
- [[audience-map]]
- [[methodology]]
- [[log]]

## Кластеры

## Вопросы (must_answer)

## Идеи контента

## Риски
"@

New-Stub "wiki\log.md" "# Analysis Log`r`n"
New-Stub "wiki\audience-map.md" "# Audience Map`r`n"
New-Stub "wiki\methodology.md" "# Methodology`r`n`r`nКак строилась вики: батчи, таксономия, допущения.`r`n"
New-Stub "wiki\dataset-profile.md" @"
# Dataset Profile

## Sources
| Source | File | Rows | Date Range | Fields | Quality |
| --- | --- | --- | --- | --- | --- |

## Totals
- total comments:
- unique authors:
- date range:
- platforms:

## Limits
- что датасет может доказать:
- что не может:
- biases / missing data:
"@
New-Stub "raw\sources\README.md" "# Raw sources`r`n`r`nСсылки на исходные пути экспортов. raw/ — read-only. Оригиналы не менять.`r`n`r`n- <source_name>: <путь к файлу>`r`n"

Write-Host ""
Write-Host "OK: скелет создан -> $root"
Get-ChildItem -LiteralPath $root -Recurse -Directory | Select-Object -ExpandProperty FullName | ForEach-Object { $_.Replace($OutputRoot, "LLM-Wiki") }
