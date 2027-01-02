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
  .\scripts\init-project.ps1 -Name MyNewApp -Platform web -GitInit
  .\scripts\init-project.ps1 -Name MyNewApp -Platform web,backend -GitInit
  .\scripts\init-project.ps1 -TargetPath D:\Projects\MyNewApp -Platform ai-agent -GitInit -Force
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

    # Optional platform key(s) to pre-fill Platform and Workflow Playbook in .ai/PROJECT_CONTEXT.md.
    # Supports both PowerShell array syntax and comma-separated strings (e.g. via powershell.exe -File).
    [ArgumentCompleter({
        param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
        @('web', 'backend', 'android', 'ios', 'desktop', 'cli', 'automation', 'extension', 'ai-agent') |
            Where-Object { $_ -like "$wordToComplete*" } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
    })]
    [ValidateScript({
        $valid = @('web', 'backend', 'android', 'ios', 'desktop', 'cli', 'automation', 'extension', 'ai-agent')
        $parts = @($_ -split ',')
        foreach ($part in $parts) {
            $trimmed = $part.Trim()
            if ([string]::IsNullOrEmpty($trimmed) -or ($trimmed -notin $valid)) {
                throw "Invalid -Platform value '$trimmed'. Allowed values: $($valid -join ', ')."
            }
        }
        $true
    })]
    [string[]]$Platform,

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
$projectLeafName = Split-Path -Leaf $destRoot

$platformMap = @{
    'web'        = @{ Display = 'Web App';           Playbook = '.ai/workflows/web-app.md' }
    'backend'    = @{ Display = 'Backend API';       Playbook = '.ai/workflows/backend-api.md' }
    'android'    = @{ Display = 'Android App';       Playbook = '.ai/workflows/android-app.md' }
    'ios'        = @{ Display = 'iOS App';           Playbook = '.ai/workflows/ios-app.md' }
    'desktop'    = @{ Display = 'Desktop App';       Playbook = '.ai/workflows/desktop-app.md' }
    'cli'        = @{ Display = 'CLI Tool';          Playbook = '.ai/workflows/cli-tool.md' }
    'automation' = @{ Display = 'Automation Script'; Playbook = '.ai/workflows/automation-script.md' }
    'extension'  = @{ Display = 'Browser Extension'; Playbook = '.ai/workflows/browser-extension.md' }
    'ai-agent'   = @{ Display = 'AI Agent / MCP';    Playbook = '.ai/workflows/ai-agent-mcp.md' }
}

$selectedPlatforms = New-Object System.Collections.Generic.List[string]
$seenPlatforms = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($p in $Platform) {
    foreach ($token in ($p -split ',')) {
        $trimmed = $token.Trim()
        if (-not [string]::IsNullOrWhiteSpace($trimmed)) {
            $key = $trimmed.ToLowerInvariant()
            if ($seenPlatforms.Add($key)) {
                $selectedPlatforms.Add($key)
            }
        }
    }
}

$platformDisplayNames = ($selectedPlatforms | ForEach-Object { $platformMap[$_].Display }) -join ', '
$platformPlaybooks = ($selectedPlatforms | ForEach-Object { $platformMap[$_].Playbook }) -join ', '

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
    if ($selectedPlatforms.Count -gt 0) {
        Write-Host "  Platform : $platformDisplayNames"
        Write-Host "  Playbook : $platformPlaybooks"
    }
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

    # Ensure .ai/PROJECT_CONTEXT.md starts at Version : 0.0.1 and pre-fills project name / platform metadata
    $contextPath = Join-Path $destRoot '.ai\PROJECT_CONTEXT.md'
    if (Test-Path -LiteralPath $contextPath -PathType Leaf) {
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $content = [IO.File]::ReadAllText($contextPath, $utf8NoBom)
        $updated = $content

        # Use ASCII/Unicode escapes so Windows PowerShell 5.1 behaves identically without a UTF-8 BOM.
        $projectLabel = "T$([char]0x00EA)n project"
        $platformLabel = "N$([char]0x1EC1)n t$([char]0x1EA3)ng $([char]0x0111)$([char]0x00ED)ch (Platform)"

        $updated = [regex]::Replace(
            $updated,
            '(?m)^T\u00EAn project\s*:\s*\[\u0110i\u1EC1n t\u00EAn project\][ \t]*(?=\r?$)',
            ("{0}   : {1}" -f $projectLabel, $projectLeafName.Replace('$', '$$'))
        )
        $updated = [regex]::Replace($updated, '(?m)^Version\s*:[^\r\n]*', 'Version       : 0.0.1')

        if ($selectedPlatforms.Count -gt 0) {
            $updated = [regex]::Replace(
                $updated,
                '(?m)^N\u1EC1n t\u1EA3ng \u0111\u00EDch \(Platform\):[^\r\n]*',
                ("{0}: {1}" -f $platformLabel, $platformDisplayNames.Replace('$', '$$'))
            )
            $updated = [regex]::Replace(
                $updated,
                '(?m)^Workflow Playbook\s*:[^\r\n]*',
                ("Workflow Playbook       : {0}" -f $platformPlaybooks.Replace('$', '$$'))
            )
        }

        if ($updated -ne $content) {
            [IO.File]::WriteAllText($contextPath, $updated, $utf8NoBom)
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
Write-Host "  2. Run a kickoff prompt so the AI conducts the multiple-choice kickoff interview (.ai/KICKOFF_QUESTIONS.md), loads matching playbook(s) from .ai/workflows/, and fills .ai/PROJECT_CONTEXT.md."
Write-Host "  3. Confirm Version starts at 0.0.1 in .ai/PROJECT_CONTEXT.md and your stack manifest, append stack-specific entries to .gitignore, and start building!"
