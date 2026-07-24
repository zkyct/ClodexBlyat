<#
.SYNOPSIS
  Тянет последнюю вики из GitHub (git pull). Дёшево по токенам: подтягивает готовое
  знание, чтобы модель читала index.md, а не выводила всё заново.
.EXAMPLE
  ./sync.ps1
#>
param(
    [string]$OutputRoot = "D:\Obsidian\планы заметки\LLM-Wiki"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path (Join-Path $OutputRoot ".git"))) {
    Write-Host "Нет git-репозитория в $OutputRoot."
    exit 1
}

$remote = git -C $OutputRoot remote
if ([string]::IsNullOrWhiteSpace($remote)) {
    Write-Host "Remote не привязан — синк локальный, тянуть нечего."
    exit 0
}

Write-Host "git pull (rebase, autostash)..."
git -C $OutputRoot pull --rebase --autostash
Write-Host "OK: вики синхронизирована с GitHub."
