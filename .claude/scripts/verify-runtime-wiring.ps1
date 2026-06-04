param()

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$settingsPath = Join-Path $repoRoot '.claude\settings.json'
$requiredPaths = @(
    '.claude\CLAUDE.md',
    '.claude\settings.json',
    '.claude\hooks\block-git-mutation.ps1',
    '.claude\hooks\validate-plan-write.ps1',
    '.claude\scripts\launch-plan-maker.ps1',
    '.claude\scripts\launch-implementation-orchestrator.ps1',
    '.claude\scripts\launch-pr-reviewer.ps1',
    '.claude\agents\plan-maker.md',
    '.claude\agents\implementation-orchestrator.md',
    '.claude\agents\pr-reviewer.md',
    '.claude\agents\internal\planning',
    '.claude\agents\internal\implementation',
    '.claude\agents\internal\review',
    '.claude\docs\agent-inventory.md',
    '.claude\docs\mapping-table.md',
    '.claude\docs\preservation-matrix.md',
    '.claude\docs\validation-corpus.md',
    '.claude\rules\behavioral-text-surfaces.md',
    '.claude\rules\descriptive-text-surfaces.md',
    '.claude\rules\plans-format.md',
    '.claude\rules\claude-package-authoring.md'
)

$scriptPaths = @(
    '.claude\hooks\block-git-mutation.ps1',
    '.claude\hooks\validate-plan-write.ps1',
    '.claude\scripts\launch-plan-maker.ps1',
    '.claude\scripts\launch-implementation-orchestrator.ps1',
    '.claude\scripts\launch-pr-reviewer.ps1',
    '.claude\scripts\verify-runtime-wiring.ps1'
)

$errors = New-Object System.Collections.Generic.List[string]

foreach ($relativePath in $requiredPaths) {
    $fullPath = Join-Path $repoRoot $relativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        $errors.Add("Missing required file: $relativePath")
    }
}

if (-not (Test-Path -LiteralPath $settingsPath)) {
    $errors.Add('Missing .claude/settings.json')
} else {
    try {
        $settings = Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json -Depth 10
        if ($settings.plansDirectory -ne './plans') {
            $errors.Add("settings.json must set plansDirectory to './plans'.")
        }

        if ($settings.permissions.primaryAgents.'plan-maker'.permissionMode -ne 'plan') {
            $errors.Add("settings.json must set plan-maker permissionMode to 'plan'.")
        }

        if ($settings.permissions.primaryAgents.'implementation-orchestrator'.permissionMode -ne 'workspace-write') {
            $errors.Add("settings.json must set implementation-orchestrator permissionMode to 'workspace-write'.")
        }

        if ($settings.permissions.primaryAgents.'pr-reviewer'.permissionMode -ne 'read-only') {
            $errors.Add("settings.json must set pr-reviewer permissionMode to 'read-only'.")
        }

        $denyRule = $settings.permissions.deny | Where-Object {
            $_.tool -eq 'Shell' -and $_.commandPattern -match 'git'
        }
        if (-not $denyRule) {
            $errors.Add('settings.json must deny git commit/push shell mutations.')
        } else {
            $pattern = $denyRule.commandPattern
            if ($pattern -notmatch '\(git\|git\\\.exe\)') {
                $errors.Add('Git deny pattern should cover both git and git.exe variants.')
            }
            $testBlockCommit = 'git commit' -match $pattern
            $testAllowStatus = 'git status' -notmatch $pattern
            if (-not $testBlockCommit -or -not $testAllowStatus) {
                $errors.Add('Git deny pattern does not correctly block mutations while allowing read-only commands.')
            }
        }

        $preHook = $settings.hooks.PreToolUse | Where-Object {
            $_.matcher -eq 'Shell' -and $_.command -match 'block-git-mutation'
        }
        if (-not $preHook) {
            $errors.Add('settings.json must reference the git mutation pre-hook.')
        }

        $postHook = $settings.hooks.PostToolUse | Where-Object {
            $_.matcher -eq 'Write' -and $_.command -match 'validate-plan-write'
        }
        if (-not $postHook) {
            $errors.Add('settings.json must reference the plan validation post-hook on Write tool.')
        }
    } catch {
        $errors.Add("settings.json is not valid JSON: $($_.Exception.Message)")
    }
}

$requiredInternalAgents = @(
    '.claude\agents\internal\planning\bugfix-plan-maker.md',
    '.claude\agents\internal\planning\simple-delivery-plan-maker.md',
    '.claude\agents\internal\planning\complex-delivery-plan-maker.md',
    '.claude\agents\internal\planning\architectural-delivery-plan-maker.md',
    '.claude\agents\internal\planning\exploration-plan-maker.md',
    '.claude\agents\internal\planning\technical-proof-of-concept-plan-maker.md',
    '.claude\agents\internal\planning\planning-devils-advocate.md',
    '.claude\agents\internal\implementation\react-typescript-frontend-developer.md',
    '.claude\agents\internal\implementation\dotnet-csharp-backend-developer.md',
    '.claude\agents\internal\implementation\rest-developer.md',
    '.claude\agents\internal\implementation\infrastructure-orchestrator.md',
    '.claude\agents\internal\implementation\technical-text-developer.md',
    '.claude\agents\internal\implementation\development-devils-advocate.md',
    '.claude\agents\internal\review\product-manager.md',
    '.claude\agents\internal\review\tech-lead.md',
    '.claude\agents\internal\review\developer-domain-expert.md',
    '.claude\agents\internal\review\coding-standards-reviewer.md',
    '.claude\agents\internal\review\logical-implementation-reviewer.md',
    '.claude\agents\internal\review\review-devils-advocate.md'
)
foreach ($relPath in $requiredInternalAgents) {
    $fullPath = Join-Path $repoRoot $relPath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        $errors.Add("Missing required internal agent: $relPath")
    }
}

foreach ($relativePath in $scriptPaths) {
    $fullPath = Join-Path $repoRoot $relativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        continue
    }

    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($fullPath, [ref]$tokens, [ref]$parseErrors) | Out-Null
    if ($parseErrors -and $parseErrors.Count -gt 0) {
        $messages = ($parseErrors | ForEach-Object { $_.Message }) -join '; '
        $errors.Add("PowerShell parse error in $relativePath: $messages")
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { [Console]::Error.WriteLine($_) }
    exit 1
}

[Console]::Out.WriteLine('Claude package wiring looks structurally consistent.')
exit 0