#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='5.0.0' }
<#
.SYNOPSIS
  Pester 5 tests for scripts/validate-kit.ps1
.DESCRIPTION
  Run with: Invoke-Pester ./tests/validate-kit.Tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot   = Split-Path -Parent $PSScriptRoot
    $script:ScriptPath = Join-Path $script:RepoRoot 'scripts/validate-kit.ps1'

    # Helper: create a temporary directory
    function New-TempKit {
        $t = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
        New-Item -ItemType Directory -Path $t | Out-Null
        $t
    }

    # Helper: write a valid agent file (padded to MinLines)
    function Add-ValidAgent {
        param([string]$Root, [string]$Name = 'test-agent', [int]$Lines = 205)
        $dir = Join-Path $Root '.agents/agents'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $f = Join-Path $dir "$Name.md"
        $content  = "---`nname: $Name`ndescription: A well-described agent used for Pester testing purposes.`n---`n"
        $content += ("filler line`n" * $Lines)
        Set-Content -LiteralPath $f -Value $content -NoNewline
        $f
    }

    # Helper: write a valid skill file
    function Add-ValidSkill {
        param([string]$Root, [string]$Name = 'test-skill', [int]$Lines = 205)
        $dir = Join-Path $Root ".agents/skills/$Name"
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $f = Join-Path $dir 'SKILL.md'
        $content  = "---`nname: $Name`ndescription: A well-described skill used for Pester testing purposes here.`n---`n"
        $content += ("filler line`n" * $Lines)
        Set-Content -LiteralPath $f -Value $content -NoNewline
        $f
    }

    # Helper: write a valid rule file
    function Add-ValidRule {
        param([string]$Root, [string]$Name = 'test-rule')
        $dir = Join-Path $Root '.agents/rules'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $f = Join-Path $dir "$Name.md"
        Set-Content -LiteralPath $f -Value "---`nname: $Name`ndescription: A rule for Pester testing.`n---`n"
        $f
    }

    # Helper: write a valid command file
    function Add-ValidCommand {
        param([string]$Root, [string]$Name = 'test-command')
        $dir = Join-Path $Root '.agents/commands'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $f = Join-Path $dir "$Name.md"
        Set-Content -LiteralPath $f -Value "---`nname: $Name`ndescription: A command for Pester testing.`n---`n"
        $f
    }

    # Helper: invoke the script against a fixture root; returns output + exit code
    function Invoke-Validator {
        param([string]$FixtureRoot, [string[]]$ExtraArgs = @())

        # The script resolves its own root as Split-Path -Parent $PSScriptRoot,
        # so we put a copy of the script inside a scripts/ subfolder of the fixture.
        $fakeScripts = Join-Path $FixtureRoot 'scripts'
        New-Item -ItemType Directory -Path $fakeScripts -Force | Out-Null
        Copy-Item -LiteralPath $script:ScriptPath -Destination (Join-Path $fakeScripts 'validate-kit.ps1') -Force

        $fakePsd = Join-Path $fakeScripts 'validate-kit.ps1'
        $result = @{
            Output   = ''
            ExitCode = 0
        }
        try {
            # Run the script with -File (correct named-param binding).
            # To also capture stream 3 (Write-Warning), we spawn an inner pwsh
            # via -Command that itself calls pwsh -File and merges 3>&1 2>&1.
            # The inner pwsh exit code propagates via $LASTEXITCODE.
            $escapedPath = $fakePsd -replace '"', '\"'
            $innerArgs   = $ExtraArgs -join ' '
            $cmd = "pwsh -NoProfile -NonInteractive -File `"$escapedPath`" $innerArgs 3>&1 2>&1; exit `$LASTEXITCODE"
            $result.Output = & pwsh -NoProfile -NonInteractive -Command $cmd | Out-String
            $result.ExitCode = $LASTEXITCODE
        }
        catch {
            $result.Output   = $_.ToString()
            $result.ExitCode = 1
        }
        $result
    }

    # Cleanup helper
    function Remove-TempKit { param([string]$Path) Remove-Item -Recurse -Force -LiteralPath $Path -ErrorAction SilentlyContinue }
}

Describe 'validate-kit.ps1' {

    Context 'Missing .agents directory' {
        It 'exits 1 when .agents is absent' {
            $t = New-TempKit
            try {
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }
    }

    Context 'Valid kit' {
        It 'exits 0 for a fully valid kit' {
            $t = New-TempKit
            try {
                Add-ValidAgent   $t | Out-Null
                Add-ValidSkill   $t | Out-Null
                Add-ValidRule    $t | Out-Null
                Add-ValidCommand $t | Out-Null
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 0
                $r.Output   | Should -Match 'OK'
            } finally { Remove-TempKit $t }
        }
    }

    Context 'Frontmatter validation' {
        It 'fails when agent is missing name' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/agents'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`ndescription: Has description but no name field here.`n---`n" + ("filler`n" * 205)
                Set-Content -LiteralPath (Join-Path $dir 'bad.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
                $r.Output   | Should -Match "(?i)name"
            } finally { Remove-TempKit $t }
        }

        It 'fails when agent is missing description' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/agents'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`nname: no-desc`n---`n" + ("filler`n" * 205)
                Set-Content -LiteralPath (Join-Path $dir 'nodesc.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
                $r.Output   | Should -Match "(?i)description"
            } finally { Remove-TempKit $t }
        }

        It 'fails when skill is missing name' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/skills/bad-skill'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`ndescription: Skill missing its name field in frontmatter for testing.`n---`n" + ("filler`n" * 205)
                Set-Content -LiteralPath (Join-Path $dir 'SKILL.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }

        It 'fails when rule is missing name' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $dir = Join-Path $t '.agents/rules'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                Set-Content -LiteralPath (Join-Path $dir 'norule.md') -Value "---`ndescription: Rule with no name.`n---`n"
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }

        It 'fails when command is missing description' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $dir = Join-Path $t '.agents/commands'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                Set-Content -LiteralPath (Join-Path $dir 'nocmd.md') -Value "---`nname: nocmd`n---`n"
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }
    }

    Context 'Line-count thresholds' {
        It 'warns but exits 0 for a short agent (default, non-strict)' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/agents'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`nname: short`ndescription: Short agent that triggers line-count warning in tests.`n---`n"
                Set-Content -LiteralPath (Join-Path $dir 'short.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.ExitCode | Should -Be 0
                $r.Output   | Should -Match "(?i)warning|lines"
            } finally { Remove-TempKit $t }
        }

        It 'exits 1 for a short agent in strict mode' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/agents'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`nname: short`ndescription: Short agent for strict-mode failure testing purposes.`n---`n"
                Set-Content -LiteralPath (Join-Path $dir 'short.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-Strict')
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }

        It 'passes short file when -MinLines is set lower' {
            $t = New-TempKit
            try {
                $dir = Join-Path $t '.agents/agents'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`nname: tiny`ndescription: Tiny agent for custom MinLines threshold testing.`n---`n" + ("filler`n" * 5)
                Set-Content -LiteralPath (Join-Path $dir 'tiny.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-MinLines', '3')
                $r.Output | Should -Not -Match "(?i)warning.*lines"
            } finally { Remove-TempKit $t }
        }
    }

    Context 'Skill quality checks' {
        It 'warns when skill contains absolute path' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $dir = Join-Path $t '.agents/skills/badpath'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content  = "---`nname: badpath`ndescription: Skill with absolute path reference for quality check testing.`n---`n"
                $content += "See /Users/someone/project for details.`n" + ("filler`n" * 205)
                Set-Content -LiteralPath (Join-Path $dir 'SKILL.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.Output | Should -Match "(?i)absolute path|warning"
            } finally { Remove-TempKit $t }
        }

        It 'warns when skill description is too short' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $dir = Join-Path $t '.agents/skills/vague'
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                $content = "---`nname: vague`ndescription: Too short.`n---`n" + ("filler`n" * 205)
                Set-Content -LiteralPath (Join-Path $dir 'SKILL.md') -Value $content -NoNewline
                $r = Invoke-Validator -FixtureRoot $t
                $r.Output | Should -Match "(?i)description.*vague|too vague|warning"
            } finally { Remove-TempKit $t }
        }
    }

    Context '-ExpectIde layout checks' {
        It 'fails for cursor when .cursor dirs are missing' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-ExpectIde', 'cursor')
                $r.ExitCode | Should -Be 1
                $r.Output   | Should -Match "(?i)cursor|expected"
            } finally { Remove-TempKit $t }
        }

        It 'passes for cursor when all .cursor dirs exist' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                foreach ($d in @('.cursor/agents', '.cursor/rules', '.cursor/skills')) {
                    New-Item -ItemType Directory -Path (Join-Path $t $d) -Force | Out-Null
                }
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-ExpectIde', 'cursor')
                $r.ExitCode | Should -Be 0
            } finally { Remove-TempKit $t }
        }

        It 'fails for claude when .claude/skills is missing' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-ExpectIde', 'claude')
                $r.ExitCode | Should -Be 1
            } finally { Remove-TempKit $t }
        }

        It 'passes for claude when .claude/skills exists' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                New-Item -ItemType Directory -Path (Join-Path $t '.claude/skills') -Force | Out-Null
                $r = Invoke-Validator -FixtureRoot $t -ExtraArgs @('-ExpectIde', 'claude')
                $r.ExitCode | Should -Be 0
            } finally { Remove-TempKit $t }
        }
    }

    Context 'VALIDATE_KIT_EXPECT_IDE env var' {
        It 'reads ExpectIde from environment variable' {
            $t = New-TempKit
            try {
                Add-ValidAgent $t | Out-Null
                # Set env var before invoking — the script checks it when -ExpectIde is empty
                $fakeScripts = Join-Path $t 'scripts'
                New-Item -ItemType Directory -Path $fakeScripts -Force | Out-Null
                Copy-Item -LiteralPath $script:ScriptPath -Destination (Join-Path $fakeScripts 'validate-kit.ps1') -Force
                $fakePsd = (Join-Path $fakeScripts 'validate-kit.ps1') -replace "'", "''"
                $out = & pwsh -NoProfile -NonInteractive -Command `
                    "`$env:VALIDATE_KIT_EXPECT_IDE = 'cursor'; & '$fakePsd' 3>&1 2>&1" | Out-String
                $out | Should -Match "(?i)cursor|expected"
            } finally { Remove-TempKit $t }
        }
    }
}
