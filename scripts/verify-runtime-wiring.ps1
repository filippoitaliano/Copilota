param()

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$settingsPath = Join-Path $repoRoot 'settings.json'
$requiredPaths = @(
    'CLAUDE.md',
    'settings.json',
    'hooks\block-git-mutation.ps1',
    'hooks\validate-plan-write.ps1',
    'agents\plan-maker.md',
    'agents\implementation-orchestrator.md',
    'agents\pr-reviewer.md',
    'agents\internal\planning',
    'agents\internal\implementation',
    'agents\internal\review',
    'docs\agent-inventory.md',
    'docs\mapping-table.md',
    'docs\preservation-matrix.md',
    'docs\validation-corpus.md',
    'rules\behavioral-text-surfaces.md',
    'rules\descriptive-text-surfaces.md',
    'rules\plans-format.md',
    'rules\claude-package-authoring.md'
)

$scriptPaths = @(
    'hooks\block-git-mutation.ps1',
    'hooks\validate-plan-write.ps1',
    'scripts\verify-runtime-wiring.ps1'
)

$errors = New-Object System.Collections.Generic.List[string]

foreach ($relativePath in $requiredPaths) {
    $fullPath = Join-Path $repoRoot $relativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        $errors.Add("Missing required file: $relativePath")
    }
}

if (-not (Test-Path -LiteralPath $settingsPath)) {
    $errors.Add('Missing settings.json')
} else {
    try {
        $settings = Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json
        $denyRules = @($settings.permissions.deny)
        $blocksCommit = $denyRules | Where-Object { $_ -match 'git commit' }
        $blocksPush = $denyRules | Where-Object { $_ -match 'git push' }
        if (-not $blocksCommit -or -not $blocksPush) {
            $errors.Add('settings.json must deny git commit and git push.')
        }

        $preHook = $settings.hooks.PreToolUse | Where-Object {
            $_.matcher -eq 'Bash' -and ($_.hooks | Where-Object { $_.command -match 'block-git-mutation' })
        }
        if (-not $preHook) {
            $errors.Add('settings.json must reference the git mutation pre-hook on the Bash matcher.')
        }

        $postHook = $settings.hooks.PostToolUse | Where-Object {
            $_.matcher -eq 'Write' -and ($_.hooks | Where-Object { $_.command -match 'validate-plan-write' })
        }
        if (-not $postHook) {
            $errors.Add('settings.json must reference the plan validation post-hook on the Write tool.')
        }
    } catch {
        $errors.Add("settings.json is not valid JSON: $($_.Exception.Message)")
    }
}

$requiredInternalAgents = @(
    'agents\internal\planning\bugfix-plan-maker.md',
    'agents\internal\planning\simple-delivery-plan-maker.md',
    'agents\internal\planning\complex-delivery-plan-maker.md',
    'agents\internal\planning\architectural-delivery-plan-maker.md',
    'agents\internal\planning\exploration-plan-maker.md',
    'agents\internal\planning\technical-proof-of-concept-plan-maker.md',
    'agents\internal\planning\planning-devils-advocate.md',
    'agents\internal\implementation\react-typescript-frontend-developer.md',
    'agents\internal\implementation\dotnet-csharp-backend-developer.md',
    'agents\internal\implementation\rest-developer.md',
    'agents\internal\implementation\infrastructure-orchestrator.md',
    'agents\internal\implementation\technical-text-developer.md',
    'agents\internal\implementation\development-devils-advocate.md',
    'agents\internal\review\product-manager.md',
    'agents\internal\review\tech-lead.md',
    'agents\internal\review\developer-domain-expert.md',
    'agents\internal\review\coding-standards-reviewer.md',
    'agents\internal\review\logical-implementation-reviewer.md',
    'agents\internal\review\review-devils-advocate.md'
)
foreach ($relPath in $requiredInternalAgents) {
    $fullPath = Join-Path $repoRoot $relPath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        $errors.Add("Missing required internal agent: $relPath")
    }
}

$agentsRoot = Join-Path $repoRoot 'agents'
if (Test-Path -LiteralPath $agentsRoot) {
    foreach ($agentFile in Get-ChildItem -LiteralPath $agentsRoot -Recurse -Filter '*.md') {
        $expectedName = [System.IO.Path]::GetFileNameWithoutExtension($agentFile.Name)
        $head = Get-Content -LiteralPath $agentFile.FullName -TotalCount 10
        $nameLine = $head | Where-Object { $_ -match '^\s*name\s*:' } | Select-Object -First 1
        if (-not $nameLine) {
            $errors.Add("Agent '$($agentFile.Name)' is missing a 'name:' frontmatter field.")
        } elseif ($nameLine -notmatch ("^\s*name\s*:\s*" + [regex]::Escape($expectedName) + "\s*$")) {
            $errors.Add("Agent '$($agentFile.Name)' name field must equal '$expectedName'.")
        }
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
        $errors.Add("PowerShell parse error in ${relativePath}: $messages")
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { [Console]::Error.WriteLine($_) }
    exit 1
}

[Console]::Out.WriteLine('Claude package wiring looks structurally consistent.')
exit 0
