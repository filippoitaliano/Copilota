# PreToolUse hook: blocks git mutations.
# Claude Code passes the tool payload as JSON on stdin (not as parameters).
# Exit code 2 blocks the tool call and feeds stderr back to the model.

$raw = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    # Unparsable payload: do not block.
    exit 0
}

$toolName = $payload.tool_name
if ($toolName -ne 'Bash' -and $toolName -ne 'PowerShell') { exit 0 }

$command = $payload.tool_input.command
if ([string]::IsNullOrWhiteSpace($command)) { exit 0 }

# Allow a read-only git subset; block every other git invocation.
$gitMutationPattern = '(?i)(^|[\s;&|(])(git|git\.exe)\s+(?!status\b|diff\b|show\b|log\b|rev-parse\b|blame\b|ls-files\b|cat-file\b|grep\b)'

if ($command -match $gitMutationPattern) {
    [Console]::Error.WriteLine("Blocked command: git mutation is outside the runtime contract of this system.")
    exit 2
}

exit 0
