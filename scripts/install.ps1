#Requires -Version 5.1
<#
.SYNOPSIS
  Installs the portable kit into Target/.agents/ and optionally projects agents/skills/rules into IDE-native paths (e.g. .cursor/agents, .cursor/skills, .cursor/rules for Cursor).

.DESCRIPTION
  See docs/INSTALL.md and docs/IDE-ARTIFACTS.md. Dry-run performs no filesystem changes (no mkdir).

.PARAMETER Target
  Destination repository root (required).

.PARAMETER Mode
  Copy or Symlink the entire .agents tree (default Copy).

.PARAMETER WithDocs
  Copy handbook docs/ to Target/docs and root AGENTS.md, README.md when present.

.PARAMETER Ide
  none | cursor | vscode | code-insiders | claude | copilot | codex | gemini | windsurf | opencode | antigravity | generic

.PARAMETER IdeMode
  Copy or Symlink for projected vendor folders (default Copy).

.PARAMETER NoInteractive
  Do not prompt; use environment GLOBAL_AGENT_KIT_IDE or 'none'.

.PARAMETER NoAutoDetect
  Skip auto-detection when Ide is unset.

.PARAMETER DryRun
  Print actions only; no changes.

.PARAMETER Force
  Replace existing destinations.
#>
param(
  [Parameter(Mandatory = $true)]
  [string] $Target,
  [ValidateSet('Copy', 'Symlink')]
  [string] $Mode = 'Copy',
  [ValidateSet('Copy', 'Symlink')]
  [string] $IdeMode = 'Copy',
  [string] $Ide = '',
  [switch] $WithDocs,
  [switch] $DryRun,
  [switch] $Force,
  [switch] $NoInteractive,
  [switch] $NoAutoDetect
)

$ErrorActionPreference = 'Stop'
$KitRoot = Split-Path -Parent $PSScriptRoot
$KitAgents = Join-Path $KitRoot '.agents'

if (-not (Test-Path -LiteralPath $KitAgents)) {
  throw "Missing kit portable tree: $KitAgents"
}

$useAutoDetect = -not $NoAutoDetect

function Write-Log([string]$Message) {
  if ($DryRun) { Write-Host "[dry-run] $Message" }
  else { Write-Host $Message }
}

function Get-NormalizedIdeName([string]$s) {
  if ([string]::IsNullOrWhiteSpace($s)) { return 'none' }
  return $s.Trim().ToLowerInvariant()
}

function Get-IdeFromTargetContext([string]$resolvedTarget) {
  if ($env:CURSOR_TRACE_ID -or $env:CURSOR_AGENT) { return 'cursor' }
  if (Test-Path -LiteralPath (Join-Path $resolvedTarget '.cursor')) { return 'cursor' }
  if (Test-Path -LiteralPath (Join-Path $resolvedTarget '.claude')) { return 'claude' }
  if (Test-Path -LiteralPath (Join-Path $resolvedTarget '.github/skills')) { return 'copilot' }
  return 'generic'
}

function Install-RemoveIfNeeded([string]$Dst) {
  if (Test-Path -LiteralPath $Dst) {
    if (-not $Force) {
      throw "Destination exists (use -Force): $Dst"
    }
    Write-Log "Remove $Dst"
    if (-not $DryRun) { Remove-Item -LiteralPath $Dst -Recurse -Force }
  }
}

function Install-DirCopyOrLink {
  param(
    [string]$Src,
    [string]$Dst,
    [bool]$UseSymlink
  )
  if (-not (Test-Path -LiteralPath $Src)) {
    throw "Missing source: $Src"
  }
  Install-RemoveIfNeeded $Dst
  $parent = Split-Path -Parent $Dst
  if (-not (Test-Path -LiteralPath $parent)) {
    if (-not $DryRun) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    else { Write-Log "Create directory $parent" }
  }
  if ($UseSymlink) {
    Write-Log "Symlink $Dst -> $Src"
    if (-not $DryRun) {
      try {
        New-Item -ItemType SymbolicLink -Path $Dst -Target (Resolve-Path $Src).Path | Out-Null
      } catch {
        Write-Warning "Symlink failed: $($_.Exception.Message). Try -IdeMode Copy or run as Administrator."
        throw
      }
    }
  } else {
    Write-Log "Copy $Src -> $Dst"
    if (-not $DryRun) {
      New-Item -ItemType Directory -Path $Dst -Force | Out-Null
      Get-ChildItem -LiteralPath $Src -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $Dst $_.Name) -Recurse -Force
      }
    }
  }
}

function Install-PortableKit {
  param([string]$ResolvedTarget)
  $dst = Join-Path $ResolvedTarget '.agents'
  Install-RemoveIfNeeded $dst
  if ($Mode -eq 'Symlink') {
    Write-Log "Symlink $dst -> $KitAgents"
    if (-not $DryRun) {
      $parent = Split-Path -Parent $dst
      if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
      New-Item -ItemType SymbolicLink -Path $dst -Target (Resolve-Path $KitAgents).Path -Force | Out-Null
    }
  } else {
    Write-Log "Copy $KitAgents -> $dst"
    if (-not $DryRun) {
      New-Item -ItemType Directory -Path $dst -Force | Out-Null
      Get-ChildItem -LiteralPath $KitAgents -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $dst $_.Name) -Recurse -Force
      }
    }
  }
}

function Install-WithDocs {
  param([string]$ResolvedTarget)
  $docSrc = Join-Path $KitRoot 'docs'
  $docDst = Join-Path $ResolvedTarget 'docs'
  if (Test-Path -LiteralPath $docSrc) {
    Install-DirCopyOrLink -Src $docSrc -Dst $docDst -UseSymlink $false
  }
  foreach ($f in @('AGENTS.md', 'README.md')) {
    $fs = Join-Path $KitRoot $f
    $fd = Join-Path $ResolvedTarget $f
    if (Test-Path -LiteralPath $fs) {
      if ((Test-Path -LiteralPath $fd) -and -not $Force) { throw "Destination exists (use -Force): $fd" }
      Write-Log "Copy $fs -> $fd"
      if (-not $DryRun) { Copy-Item -LiteralPath $fs -Destination $fd -Force }
    }
  }
}

function Resolve-Ide {
  param([string]$ResolvedTarget)
  $i = $Ide
  if ([string]::IsNullOrWhiteSpace($i) -and $useAutoDetect) {
    $det = Get-IdeFromTargetContext $ResolvedTarget
    if ($det -ne 'generic') {
      Write-Host "Auto-detected IDE: $det"
      $i = $det
    }
  }
  if ([string]::IsNullOrWhiteSpace($i)) {
    if ($NoInteractive) {
      $i = if ($env:GLOBAL_AGENT_KIT_IDE) { $env:GLOBAL_AGENT_KIT_IDE } else { 'none' }
    } else {
      Write-Host "Which IDE or agent stack should receive projected skills/rules?"
      Write-Host "  none generic codex cursor vscode code-insiders claude copilot gemini windsurf opencode antigravity"
      $i = Read-Host "> "
      if ([string]::IsNullOrWhiteSpace($i)) { $i = 'none' }
    }
  }
  return (Get-NormalizedIdeName $i)
}

function Invoke-Projection {
  param(
    [string]$ResolvedTarget,
    [string]$Id,
    [bool]$UseSymlink
  )
  $base = Join-Path $ResolvedTarget '.agents'
  switch ($Id) {
    'none' { }
    'generic' { }
    'codex' { }
    'cursor' {
      # Cursor subagents: https://cursor.com/docs/agent/subagents — project-local definitions under .cursor/agents/
      Install-DirCopyOrLink -Src (Join-Path $base 'agents') -Dst (Join-Path $ResolvedTarget '.cursor/agents') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'rules') -Dst (Join-Path $ResolvedTarget '.cursor/rules') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.cursor/skills') -UseSymlink $UseSymlink
    }
    'vscode' {
      Install-DirCopyOrLink -Src (Join-Path $base 'agents') -Dst (Join-Path $ResolvedTarget '.cursor/agents') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'rules') -Dst (Join-Path $ResolvedTarget '.cursor/rules') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.cursor/skills') -UseSymlink $UseSymlink
    }
    'code-insiders' {
      Install-DirCopyOrLink -Src (Join-Path $base 'agents') -Dst (Join-Path $ResolvedTarget '.cursor/agents') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'rules') -Dst (Join-Path $ResolvedTarget '.cursor/rules') -UseSymlink $UseSymlink
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.cursor/skills') -UseSymlink $UseSymlink
    }
    'claude' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.claude/skills') -UseSymlink $UseSymlink
    }
    'copilot' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.github/skills') -UseSymlink $UseSymlink
    }
    'gemini' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.gemini/skills') -UseSymlink $UseSymlink
    }
    'windsurf' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.windsurf/skills') -UseSymlink $UseSymlink
    }
    'opencode' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.opencode/skills') -UseSymlink $UseSymlink
    }
    'antigravity' {
      Install-DirCopyOrLink -Src (Join-Path $base 'skills') -Dst (Join-Path $ResolvedTarget '.agent/skills') -UseSymlink $UseSymlink
    }
    default { throw "Unknown -Ide: $Id" }
  }
}

$Target = $Target.TrimEnd('\', '/')

if (-not $DryRun) {
  if (-not (Test-Path -LiteralPath $Target)) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
  }
  $Target = (Resolve-Path -LiteralPath $Target).Path
} else {
  if (Test-Path -LiteralPath $Target) {
    $Target = (Resolve-Path -LiteralPath $Target).Path
  }
}

$resolvedIde = Resolve-Ide -ResolvedTarget $Target
Install-PortableKit -ResolvedTarget $Target

if ($WithDocs) {
  Install-WithDocs -ResolvedTarget $Target
}

$projLink = ($IdeMode -eq 'Symlink')
if ($resolvedIde -notin @('none', 'generic', 'codex')) {
  Invoke-Projection -ResolvedTarget $Target -Id $resolvedIde -UseSymlink $projLink
}

$stubPath = Join-Path $Target 'AGENTS.kit-stub.md'
$stubBody = @"
# Kit merge stub (generated)

This file was created by ``global-agent-kit`` install. Merge the ideas below into your project's ``AGENTS.md`` (or keep this file and reference it).

- Portable kit under: ``.agents/`` (``agents/``, ``skills/``, ``rules/``, ``commands/``, ``templates/``)
- IDE projection: ``$resolvedIde`` (see ``docs/IDE-ARTIFACTS.md``)
$(if ($WithDocs) { "- Handbook copied to repo root: ``docs/``, ``AGENTS.md``, ``README.md`` when present`n" })
- **Precedence:** Your project rules win over kit defaults.
- **Pointer:** See kit ``docs/KIT.md`` and ``docs/INSTALL.md``.

Remove this stub when no longer needed.
"@

if (Test-Path -LiteralPath $stubPath) {
  if (-not $Force) { Write-Warning "Skip existing AGENTS.kit-stub.md (use -Force to replace)." }
  else {
    Write-Log "Write $stubPath"
    if (-not $DryRun) { Set-Content -LiteralPath $stubPath -Value $stubBody -Encoding utf8 }
  }
} else {
  Write-Log "Write $stubPath"
  if (-not $DryRun) { Set-Content -LiteralPath $stubPath -Value $stubBody -Encoding utf8 }
}

Write-Host "Done. Target: $Target  IDE: $resolvedIde"
