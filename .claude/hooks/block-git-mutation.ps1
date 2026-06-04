param(
    [string]$ToolName,
    [string]$Command,
    [string]$Payload
)

$gitMutationPattern = '(?i)(git|git\.exe)\s+(?!status\b|diff\b|show\b|log\b|rev-parse\b|blame\b|ls-files\b|cat-file\b|grep\b)'

if ($Command -match $gitMutationPattern) {
    Write-Error "Blocked command: git mutation is outside the runtime contract of this system."
    exit 1
}

exit 0