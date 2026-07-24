<#
.SYNOPSIS
  Сохраняет вики: git add/commit и push в GitHub (по умолчанию). Память между
  сессиями. Сырьё в коммит не попадает (.gitignore).
.NOTES
  Remote — ПУБЛИЧНЫЙ репо. Перед push реальных данных проекта спрашивай пользователя.
.EXAMPLE
  ./save.ps1 -Message "ingest neuropros: 1200 comments, 8 clusters"
  ./save.ps1 -Message "wip" -NoPush   # только локальный коммит
#>
param(
    [string]$OutputRoot = "D:\Obsidian\планы заметки\LLM-Wiki",
    [string]$Message = "",
    [switch]$NoPush
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path (Join-Path $OutputRoot ".git"))) {
    Write-Host "Репозиторий не инициализирован в $OutputRoot."
    exit 1
}

git -C $OutputRoot add -A
$status = git -C $OutputRoot status --porcelain

if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Нечего коммитить."
} else {
    if ([string]::IsNullOrWhiteSpace($Message)) {
        $Message = "wiki update " + (Get-Date -Format "yyyy-MM-dd HH:mm")
    }
    git -C $OutputRoot commit -m $Message | Out-Null
    Write-Host "Коммит: $Message"
}

if (-not $NoPush) {
    $remote = git -C $OutputRoot remote
    if ([string]::IsNullOrWhiteSpace($remote)) {
        Write-Host "Remote не привязан — только локальный коммит."
    } else {
        Write-Host "Пушу в GitHub..."
        git -C $OutputRoot push
    }
}
