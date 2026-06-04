param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ClaudeArgs
)

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$claude = Get-Command claude -ErrorAction SilentlyContinue

if (-not $claude) {
    Write-Error "Claude CLI non trovato nel PATH."
    exit 1
}

$baseArgs = @(
    "--cwd", $repoRoot.Path,
    "--agent", "plan-maker",
    "--permission-mode", "plan",
    "--agents", ".claude/agents/internal/planning"
)

& $claude.Source @baseArgs @ClaudeArgs
exit $LASTEXITCODE