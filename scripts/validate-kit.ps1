#Requires -Version 5.1
<#
.SYNOPSIS
  Validates kit agents, skills, rules, and commands under .agents/.

.DESCRIPTION
  Fails (exit 1) if any file is missing required frontmatter keys.
  By default, warns when line count is below -MinLines (default 200).
  With -Strict, short files and skill quality issues can fail the run.

.PARAMETER Strict
  Treat warnings as failures where noted.

.PARAMETER MinLines
  Minimum line count for agents and skills (default 200).

.PARAMETER ExpectIde
  Optional: cursor | claude | none — verify projected layout exists at repo root.

.PARAMETER CheckCursorParity
  When set, require each .agents/agents/*.md to match .cursor/agents/<same name> byte-for-byte (SHA-256).

.EXAMPLE
  ./scripts/validate-kit.ps1
  ./scripts/validate-kit.ps1 -Strict
  ./scripts/validate-kit.ps1 -ExpectIde cursor
  ./scripts/validate-kit.ps1 -CheckCursorParity
#>
param(
  [switch]$Strict,
  [int]$MinLines = 200,
  [string]$ExpectIde = '',
  [switch]$CheckCursorParity
)

$ErrorActionPreference = 'Stop'
$KitRoot = Split-Path -Parent $PSScriptRoot
$AgentsRoot = Join-Path $KitRoot '.agents'
$failed = $false
$warnCount = 0

if (-not (Test-Path -LiteralPath $AgentsRoot)) {
  Write-Host "validate-kit: missing $AgentsRoot" -ForegroundColor Red
  exit 1
}

if ($env:VALIDATE_KIT_EXPECT_IDE -and -not $ExpectIde) {
  $ExpectIde = $env:VALIDATE_KIT_EXPECT_IDE
}

if ($env:VALIDATE_KIT_CHECK_CURSOR_PARITY -eq '1' -and -not $CheckCursorParity) {
  $CheckCursorParity = $true
}

function Test-Frontmatter([string]$path, [string[]]$required) {
  $t = Get-Content -LiteralPath $path -Raw
  foreach ($k in $required) {
    if ($t -notmatch "(?m)^${k}:\s*\S") {
      Write-Host "Missing or empty frontmatter key '$k' in $path" -ForegroundColor Red
      $script:failed = $true
    }
  }
}

function Get-LineCount([string]$path) {
  return (Get-Content -LiteralPath $path -ErrorAction Stop).Count
}

function Test-MinLines([string]$path, [string]$label) {
  try {
    $n = Get-LineCount $path
    if ($n -lt $MinLines) {
      $msg = "${label}: $n lines < ${MinLines} minimum - $path"
      Write-Warning $msg
      $script:warnCount++
      if ($Strict) {
        Write-Host "Strict mode: treating short file as failure." -ForegroundColor Red
        $script:failed = $true
      }
    }
  }
  catch {
    Write-Host "Could not read line count for ${path}: $_" -ForegroundColor Red
    $script:failed = $true
  }
}

function Test-SkillQuality([string]$path) {
  $raw = Get-Content -LiteralPath $path -Raw
  if ($raw -match '/Users/[^\s]+|/home/[^\s]+|C:\\Users\\') {
    Write-Warning "possible absolute path in $path"
    $script:warnCount++
    if ($Strict) { $script:failed = $true }
  }
  if ($raw -match '(?m)^description:\s*>-') {
    return
  }
  $m = [regex]::Match($raw, '(?m)^description:\s*(.+)$')
  if ($m.Success) {
    $d = $m.Groups[1].Value.Trim()
    if ($d.Length -lt 40) {
      Write-Warning ('description may be too vague or short on first line: ' + $path)
      $script:warnCount++
    }
  }
}

function Test-CursorAgentParity {
  if (-not $CheckCursorParity) {
    return
  }
  $cursorAgents = Join-Path $KitRoot '.cursor/agents'
  if (-not (Test-Path -LiteralPath $cursorAgents)) {
    Write-Host "validate-kit: -CheckCursorParity requires .cursor/agents (missing)" -ForegroundColor Red
    $script:failed = $true
    return
  }
  $agentFiles = @(Get-ChildItem -Path (Join-Path $AgentsRoot 'agents') -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object Name)
  foreach ($item in $agentFiles) {
    $src = $item.FullName
    $dest = Join-Path $cursorAgents $item.Name
    if (-not (Test-Path -LiteralPath $dest)) {
      Write-Host "validate-kit: missing Cursor projection for $($item.Name) — expected $dest" -ForegroundColor Red
      $script:failed = $true
      continue
    }
    $h1 = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
    $h2 = (Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
    if ($h1 -ne $h2) {
      Write-Host "validate-kit: agent parity mismatch for $($item.Name) — .agents/agents and .cursor/agents differ (re-copy from canonical)" -ForegroundColor Red
      $script:failed = $true
    }
  }
}

function Test-Layout {
  switch ($ExpectIde) {
    'cursor' {
      if (-not (Test-Path -LiteralPath (Join-Path $KitRoot '.cursor/agents'))) {
        Write-Host "validate-kit: expected .cursor/agents" -ForegroundColor Red
        $script:failed = $true
      }
      if (-not (Test-Path -LiteralPath (Join-Path $KitRoot '.cursor/rules'))) {
        Write-Host "validate-kit: expected .cursor/rules" -ForegroundColor Red
        $script:failed = $true
      }
      if (-not (Test-Path -LiteralPath (Join-Path $KitRoot '.cursor/skills'))) {
        Write-Host "validate-kit: expected .cursor/skills" -ForegroundColor Red
        $script:failed = $true
      }
    }
    'claude' {
      if (-not (Test-Path -LiteralPath (Join-Path $KitRoot '.claude/skills'))) {
        Write-Host "validate-kit: expected .claude/skills" -ForegroundColor Red
        $script:failed = $true
      }
    }
    '' { }
    'none' { }
    default { }
  }
}

Get-ChildItem -Path (Join-Path $AgentsRoot 'agents') -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object {
  Test-Frontmatter $_.FullName @('name', 'description')
  Test-MinLines $_.FullName 'agent'
}

Get-ChildItem -Path (Join-Path $AgentsRoot 'skills') -Recurse -Filter 'SKILL.md' -File | Sort-Object FullName | ForEach-Object {
  Test-Frontmatter $_.FullName @('name', 'description')
  Test-MinLines $_.FullName 'skill'
  Test-SkillQuality $_.FullName
}

Get-ChildItem -Path (Join-Path $AgentsRoot 'rules') -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object {
  Test-Frontmatter $_.FullName @('name', 'description')
}

Get-ChildItem -Path (Join-Path $AgentsRoot 'commands') -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object {
  Test-Frontmatter $_.FullName @('name', 'description')
}

Test-Layout
Test-CursorAgentParity

if ($failed) {
  exit 1
}

if ($warnCount -gt 0 -and -not $Strict) {
  Write-Host ('validate-kit: OK (with {0} warnings; use -Strict to fail on short files or quality)' -f $warnCount) -ForegroundColor Yellow
}
elseif ($Strict) {
  Write-Host "validate-kit: OK (strict: checks passed at MinLines=$MinLines)" -ForegroundColor Green
}
else {
  Write-Host "validate-kit: OK"
}
exit 0
