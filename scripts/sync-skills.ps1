<#
.SYNOPSIS
  Sync .agents/skills (and optionally AI rules/workflows) from this template to downstream projects.

.DESCRIPTION
  By default, copies every skill in <template>/.agents/skills into each target project
  (overwrites same-named files, never deletes project-specific skills).
  Optional switches allow syncing root AI rule files (-IncludeRules) and reusable
  workflow docs (-IncludeWorkflow, including .ai/workflows/*.md) without ever touching
  .ai/PROJECT_CONTEXT.md or .ai/LESSONS_LEARNED.md in target projects.
  Optionally stages and commits ONLY the synced paths and pushes.

.EXAMPLE
  .\scripts\sync-skills.ps1 -DryRun                                   # preview skills sync
  .\scripts\sync-skills.ps1                                           # copy skills only
  .\scripts\sync-skills.ps1 -IncludeRules -IncludeWorkflow -DryRun    # preview full AI sync
  .\scripts\sync-skills.ps1 -Projects MyApp -IncludeRules -Commit     # sync skills + rules and commit
  .\scripts\sync-skills.ps1 -Commit -Push                             # copy skills + commit + push
#>
[CmdletBinding()]
param(
    # Project folder names (siblings of the template) or absolute paths.
    [string[]]$Projects = @('WebCrawler', 'BrianWebTemplate', 'BrianTripPlanning', 'TaskPlanning', 'TangVk2010', 'BrianEnglishLearning', 'KaraokeTGB', 'roab-tv', 'backup-antigravity'),
    [switch]$IncludeRules,
    [switch]$IncludeWorkflow,
    [switch]$Commit,
    [switch]$Push,
    [switch]$DryRun,
    [string]$Message = 'chore(ai): sync skills from AIAppTemplateGB'
)

$ErrorActionPreference = 'Stop'
$templateRoot = Split-Path -Parent $PSScriptRoot
$skillsSource = Join-Path $templateRoot '.agents\skills'
$workspace = Split-Path -Parent $templateRoot

function Invoke-Git {
    param(
        [string]$RepoRoot,
        [string[]]$GitArgs
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & git -C $RepoRoot @GitArgs 2>&1
        return [pscustomobject]@{
            ExitCode = $LASTEXITCODE
            Output   = (($output | ForEach-Object { $_.ToString() }) -join "`n").Trim()
        }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

$normalizedProjects = New-Object System.Collections.Generic.List[string]
$seenProjects = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($entry in $Projects) {
    foreach ($part in @($entry -split ',')) {
        $trimmed = $part.Trim()
        if (-not [string]::IsNullOrEmpty($trimmed) -and $seenProjects.Add($trimmed)) {
            $normalizedProjects.Add($trimmed)
        }
    }
}

if (-not (Test-Path -LiteralPath $skillsSource)) { throw "Source not found: $skillsSource" }
if ($Push -and -not $Commit) { $Commit = $true }
if (-not $PSBoundParameters.ContainsKey('Message') -and ($IncludeRules -or $IncludeWorkflow)) {
    $Message = 'chore(ai): sync AI template files from AIAppTemplateGB'
}

$ruleRelPaths = @(
    'AGENTS.md',
    'CLAUDE.md',
    'CODEX.md',
    '.cursorrules',
    '.github/copilot-instructions.md'
)

# Never include .ai/PROJECT_CONTEXT.md or .ai/LESSONS_LEARNED.md here.
$workflowRelPaths = @(
    '.ai/AI_WORKFLOW.md',
    '.ai/KICKOFF_QUESTIONS.md',
    '.ai/TASTESKILL.md',
    '.ai/TEMPLATE_SPEC.md'
)

$plannedFiles = New-Object System.Collections.Generic.List[string]
$missingSourceFiles = New-Object System.Collections.Generic.List[string]
$workflowsSource = Join-Path $templateRoot '.ai\workflows'
$workflowPlaybooks = @()
$hasWorkflowPlaybooks = $false

if ($IncludeRules) {
    foreach ($rel in $ruleRelPaths) {
        $srcFile = Join-Path $templateRoot ($rel -replace '/', '\')
        if (Test-Path -LiteralPath $srcFile -PathType Leaf) {
            $plannedFiles.Add($rel)
        }
        else {
            $missingSourceFiles.Add($rel)
        }
    }
}

if ($IncludeWorkflow) {
    foreach ($rel in $workflowRelPaths) {
        $srcFile = Join-Path $templateRoot ($rel -replace '/', '\')
        if (Test-Path -LiteralPath $srcFile -PathType Leaf) {
            $plannedFiles.Add($rel)
        }
        else {
            $missingSourceFiles.Add($rel)
        }
    }

    if (Test-Path -LiteralPath $workflowsSource -PathType Container) {
        $workflowPlaybooks = @(Get-ChildItem -LiteralPath $workflowsSource -Filter '*.md' -File)
        if ($workflowPlaybooks.Count -gt 0) {
            $hasWorkflowPlaybooks = $true
        }
        else {
            $missingSourceFiles.Add('.ai/workflows/*.md')
        }
    }
    else {
        $missingSourceFiles.Add('.ai/workflows/')
    }
}

if ($missingSourceFiles.Count -gt 0) {
    Write-Warning ("Skipping missing template files: {0}" -f ($missingSourceFiles -join ', '))
}

$scopeList = New-Object System.Collections.Generic.List[string]
$scopeList.Add('.agents/skills')
if ($IncludeRules) { $scopeList.Add('rules') }
if ($IncludeWorkflow) { $scopeList.Add('workflow') }
$scopeSummary = $scopeList -join '+'

$previewPaths = New-Object System.Collections.Generic.List[string]
$previewPaths.Add('.agents/skills/')
foreach ($rel in $plannedFiles) { $previewPaths.Add($rel) }
if ($hasWorkflowPlaybooks) { $previewPaths.Add('.ai/workflows/') }

$results = foreach ($p in $normalizedProjects) {
    $root = if ([IO.Path]::IsPathRooted($p)) { $p } else { Join-Path $workspace $p }
    $name = Split-Path -Leaf $root
    $status = 'ok'

    if (-not (Test-Path -LiteralPath $root)) {
        [pscustomobject]@{ Project = $name; Scope = $scopeSummary; Status = 'SKIP: folder not found' }
        continue
    }

    if ($DryRun) {
        $actionNote = if ($Commit) {
            if ($Push) { 'sync + commit + push' } else { 'sync + commit' }
        }
        else {
            'sync'
        }
        [pscustomobject]@{
            Project = $name
            Scope   = $scopeSummary
            Status  = "DRY-RUN ($actionNote): $($previewPaths -join ', ') -> $root"
        }
        continue
    }

    try {
        $syncedGitPaths = New-Object System.Collections.Generic.List[string]

        # 1. Always sync .agents/skills/
        $skillsDest = Join-Path $root '.agents\skills'
        New-Item -ItemType Directory -Path $skillsDest -Force | Out-Null
        Copy-Item -Path (Join-Path $skillsSource '*') -Destination $skillsDest -Recurse -Force
        $syncedGitPaths.Add('.agents/skills')

        # 2. Opt-in: rules and/or workflow files (never PROJECT_CONTEXT.md or LESSONS_LEARNED.md)
        foreach ($rel in $plannedFiles) {
            $relWin = $rel -replace '/', '\'
            $srcFile = Join-Path $templateRoot $relWin
            $destFile = Join-Path $root $relWin
            $destParent = Split-Path -Parent $destFile
            if (-not (Test-Path -LiteralPath $destParent)) {
                New-Item -ItemType Directory -Path $destParent -Force | Out-Null
            }
            Copy-Item -LiteralPath $srcFile -Destination $destFile -Force
            $syncedGitPaths.Add($rel)
        }

        if ($hasWorkflowPlaybooks) {
            $workflowsDest = Join-Path $root '.ai\workflows'
            New-Item -ItemType Directory -Path $workflowsDest -Force | Out-Null
            foreach ($playbook in $workflowPlaybooks) {
                Copy-Item -LiteralPath $playbook.FullName -Destination (Join-Path $workflowsDest $playbook.Name) -Force
            }
            $syncedGitPaths.Add('.ai/workflows')
        }

        $gitPathArgs = $syncedGitPaths.ToArray()

        if ($Commit) {
            if (-not (Test-Path -LiteralPath (Join-Path $root '.git'))) {
                $status = 'copied (not a git repo, commit skipped)'
            }
            else {
                $addRes = Invoke-Git -RepoRoot $root -GitArgs (@('add', '--') + $gitPathArgs)
                if ($addRes.ExitCode -ne 0) { throw "git add failed: $($addRes.Output)" }

                $diffRes = Invoke-Git -RepoRoot $root -GitArgs (@('diff', '--cached', '--quiet', '--') + $gitPathArgs)
                if ($diffRes.ExitCode -eq 0) {
                    $status = 'up-to-date (no changes)'
                }
                elseif ($diffRes.ExitCode -ne 1) {
                    throw "git diff failed: $($diffRes.Output)"
                }
                else {
                    # Path-limited commit: never sweeps up unrelated staged files.
                    $commitRes = Invoke-Git -RepoRoot $root -GitArgs (@('commit', '-m', $Message, '--') + $gitPathArgs)
                    if ($commitRes.ExitCode -ne 0) { throw "git commit failed: $($commitRes.Output)" }
                    $status = 'committed'
                    if ($Push) {
                        $pushRes = Invoke-Git -RepoRoot $root -GitArgs @('push')
                        if ($pushRes.ExitCode -ne 0) { throw "git push failed: $($pushRes.Output)" }
                        $status = 'committed + pushed'
                    }
                }
            }
        }
        else {
            $status = 'copied'
        }
    }
    catch {
        $status = "ERROR: $($_.Exception.Message)"
    }
    [pscustomobject]@{ Project = $name; Scope = $scopeSummary; Status = $status }
}

$results | Format-Table -AutoSize -Wrap
