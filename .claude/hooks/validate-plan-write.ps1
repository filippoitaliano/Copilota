param(
    [string]$Path
)

function Get-TargetPaths {
    param(
        [string]$ExplicitPath,
        [string]$RawInput
    )

    $items = New-Object System.Collections.Generic.List[string]

    if (-not [string]::IsNullOrWhiteSpace($ExplicitPath)) {
        $items.Add($ExplicitPath)
    }

    if (-not [string]::IsNullOrWhiteSpace($RawInput)) {
        $matches = [regex]::Matches($RawInput, '([A-Za-z]:\\[^"''\s]+|\.?\\?[^"''\s]+\.md|[^"''\s]+\.md)')
        foreach ($match in $matches) {
            $items.Add($match.Value)
        }
    }

    return $items | Select-Object -Unique
}

function Resolve-PlanPaths {
    param(
        [string[]]$Candidates,
        [string]$RepoRoot
    )

    $results = New-Object System.Collections.Generic.List[string]

    foreach ($candidate in $Candidates) {
        if ([string]::IsNullOrWhiteSpace($candidate)) {
            continue
        }

        $normalized = $candidate.Replace('/', '\\')
        $fullPath = $normalized
        if (-not [System.IO.Path]::IsPathRooted($fullPath)) {
            $fullPath = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot $normalized))
        }

        if ($fullPath -match '\\plans\\' -and $fullPath.EndsWith('.md')) {
            $results.Add($fullPath)
        }
    }

    return $results | Select-Object -Unique
}

function Test-PlanFile {
    param(
        [string]$PlanPath
    )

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

$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$targets = Get-TargetPaths -ExplicitPath $Path -RawInput $null
$planPaths = Resolve-PlanPaths -Candidates $targets -RepoRoot $repoRoot

foreach ($planPath in $planPaths) {
    Test-PlanFile -PlanPath $planPath
}

exit 0