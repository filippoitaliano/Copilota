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
    "--agent", "pr-reviewer",
    "--permission-mode", "read-only",
    "--agents", ".claude/agents/internal/review"
)

& $claude.Source @baseArgs @ClaudeArgs
exit $LASTEXITCODE