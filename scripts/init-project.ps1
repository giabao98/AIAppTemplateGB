<#
.SYNOPSIS
  Bootstrap a new project from AIAppTemplateGB.

.DESCRIPTION
  Copies the AI brain (.agents/, .ai/), tool adapters (AGENTS.md, CLAUDE.md, CODEX.md,
  .cursorrules, .github/copilot-instructions.md), and root scaffolding (.gitignore,
  CHANGELOG.md, README.md) into a new project directory while excluding .git/ and scripts/.
  Refuses to write into an existing non-empty directory unless -Force is set.
  Ensures .ai/PROJECT_CONTEXT.md starts at Version : 0.0.1.

.EXAMPLE
  .\scripts\init-project.ps1 -Name MyNewApp -DryRun
  .\scripts\init-project.ps1 -Name MyNewApp -GitInit
  .\scripts\init-project.ps1 -TargetPath D:\Projects\MyNewApp -GitInit -Force
#>
[CmdletBinding(DefaultParameterSetName = 'ByName')]
param(
    # Sibling folder name created next to AIAppTemplateGB.
    [Parameter(Mandatory = $true, ParameterSetName = 'ByName', Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Name,

    # Explicit target directory path.
    [Parameter(Mandatory = $true, ParameterSetName = 'ByPath')]
    [ValidateNotNullOrEmpty()]
    [string]$TargetPath,

    [switch]$GitInit,
    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$templateRoot = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$workspace = Split-Path -Parent $templateRoot

$rawTarget = if ($PSCmdlet.ParameterSetName -eq 'ByPath') {
    if ([IO.Path]::IsPathRooted($TargetPath)) { $TargetPath } else { Join-Path (Get-Location).Path $TargetPath }
}
else {
    Join-Path $workspace $Name
}
$destRoot = [IO.Path]::GetFullPath($rawTarget)

if ($destRoot.TrimEnd('\') -ieq $templateRoot.TrimEnd('\')) {
    throw "Target directory cannot be the template repository itself: $destRoot"
}

if (Test-Path -LiteralPath $destRoot) {
    if (-not (Test-Path -LiteralPath $destRoot -PathType Container)) {
        throw "Target path exists and is not a directory: $destRoot"
    }
    $existingItems = @(Get-ChildItem -LiteralPath $destRoot -Force)
    if ($existingItems.Count -gt 0 -and -not $Force) {
        throw "Target directory is not empty: $destRoot. Use -Force to overwrite existing template files."
    }
}

$copyDirs = @('.agents', '.ai')
$copyFiles = @(
    '.github/copilot-instructions.md',
    'AGENTS.md',
    'CLAUDE.md',
    'CODEX.md',
    '.cursorrules',
    '.gitignore',
    'CHANGELOG.md',
    'README.md'
)

$presentDirs = New-Object System.Collections.Generic.List[string]
$presentFiles = New-Object System.Collections.Generic.List[string]
$missingItems = New-Object System.Collections.Generic.List[string]

foreach ($d in $copyDirs) {
    $src = Join-Path $templateRoot $d
    if (Test-Path -LiteralPath $src -PathType Container) {
        $presentDirs.Add($d)
    }
    else {
        $missingItems.Add("$d/")
    }
}

foreach ($f in $copyFiles) {
    $src = Join-Path $templateRoot ($f -replace '/', '\')
    if (Test-Path -LiteralPath $src -PathType Leaf) {
        $presentFiles.Add($f)
    }
    else {
        $missingItems.Add($f)
    }
}

if ($missingItems.Count -gt 0) {
    Write-Warning ("Missing in template (skipped): {0}" -f ($missingItems -join ', '))
}

if ($DryRun) {
    Write-Host "[DRY-RUN] Would initialize project at: $destRoot"
    Write-Host "  Excluded : .git/, scripts/"
    Write-Host ("  Dirs     : {0}" -f (($presentDirs | ForEach-Object { "$_/" }) -join ', '))
    Write-Host ("  Files    : {0}" -f ($presentFiles -join ', '))
    Write-Host "  Verify   : Ensure .ai/PROJECT_CONTEXT.md starts at Version : 0.0.1"
    if ($GitInit) {
        Write-Host "  Git      : Would run 'git init' in $destRoot"
    }
}
else {
    New-Item -ItemType Directory -Path $destRoot -Force | Out-Null

    foreach ($d in $presentDirs) {
        $srcDir = Join-Path $templateRoot $d
        $destDir = Join-Path $destRoot $d
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        Copy-Item -Path (Join-Path $srcDir '*') -Destination $destDir -Recurse -Force
    }

    foreach ($f in $presentFiles) {
        $relWin = $f -replace '/', '\'
        $srcFile = Join-Path $templateRoot $relWin
        $destFile = Join-Path $destRoot $relWin
        $destParent = Split-Path -Parent $destFile
        if (-not (Test-Path -LiteralPath $destParent)) {
            New-Item -ItemType Directory -Path $destParent -Force | Out-Null
        }
        Copy-Item -LiteralPath $srcFile -Destination $destFile -Force
    }

    # Ensure .ai/PROJECT_CONTEXT.md always begins at Version : 0.0.1
    $contextPath = Join-Path $destRoot '.ai\PROJECT_CONTEXT.md'
    if (Test-Path -LiteralPath $contextPath -PathType Leaf) {
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $content = [IO.File]::ReadAllText($contextPath, $utf8NoBom)
        if ($content -match '(?m)^Version\s*:.*$') {
            $updated = [regex]::Replace($content, '(?m)^Version\s*:.*$', 'Version       : 0.0.1')
            if ($updated -ne $content) {
                [IO.File]::WriteAllText($contextPath, $updated, $utf8NoBom)
            }
        }
    }

    if ($GitInit) {
        if (-not (Test-Path -LiteralPath (Join-Path $destRoot '.git'))) {
            git -C $destRoot init | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "git init failed in $destRoot" }
            Write-Host "Initialized git repository in $destRoot"
        }
        else {
            Write-Host "Git repository already exists in $destRoot (skipped git init)"
        }
    }

    Write-Host "Project initialized at: $destRoot"
}

Write-Host ""
Write-Host "Next Kickoff Steps:"
Write-Host "  1. Open $destRoot in your AI IDE (Cursor, VS Code, Claude Code, Codex, or Antigravity)."
Write-Host "  2. Run a kickoff prompt so the AI interviews you (Tech Stack, Platform, Roles, Special Requirements) and fills .ai/PROJECT_CONTEXT.md."
Write-Host "  3. Confirm Version starts at 0.0.1 in .ai/PROJECT_CONTEXT.md and your stack manifest, append stack-specific entries to .gitignore, and start building!"
