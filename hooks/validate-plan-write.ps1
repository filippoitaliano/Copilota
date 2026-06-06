# PostToolUse hook: validates plan files written under plans/.
# Claude Code passes the tool payload as JSON on stdin (not as parameters).
# The Write tool always provides an absolute file_path, so no path parsing is needed.
# Exit code 2 surfaces the validation message back to the model.

$raw = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    exit 0
}

$filePath = $payload.tool_input.file_path
if ([string]::IsNullOrWhiteSpace($filePath)) { exit 0 }

$normalized = $filePath.Replace('/', '\')

# Only validate Markdown files inside a plans/ directory.
if ($normalized -notmatch '\\plans\\' -or -not $normalized.EndsWith('.md')) { exit 0 }

function Test-PlanFile {
    param([string]$PlanPath)

    $name = [System.IO.Path]::GetFileName($PlanPath)
    if ($name -notmatch '^\d{10}_[a-z0-9-]+\.md$') {
        throw "Invalid plan file name '$name'. Expected format 1715257440_nome-breve.md"
    }

    if (-not (Test-Path -LiteralPath $PlanPath)) {
        throw "Plan file '$PlanPath' does not exist after write."
    }

    $content = Get-Content -LiteralPath $PlanPath -TotalCount 40
    if (-not $content -or $content[0] -notmatch '^Ultima versione: ') {
        throw "Plan file '$PlanPath' is missing the required first line 'Ultima versione: ...'."
    }

    $sectionHeader = $content | Where-Object { $_ -match '^## ' } | Select-Object -First 1
    if ($sectionHeader -notmatch '^## Stato Ask Question(?: e gate)?$') {
        throw "Plan file '$PlanPath' must expose the gate section as the first second-level heading."
    }
}

try {
    Test-PlanFile -PlanPath $normalized
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}

exit 0
