# Compiles the Arena Workflow Learning Loop software design from numbered markdown sections.
# Run from anywhere -- uses $PSScriptRoot for paths.
#
# Usage:   .\compile.ps1 [-Compiler <path to generate_dilon_doc.py>]
# Output:  docs/design/out/Arena_Workflow_Learning_Loop_Design.docx
#          docs/design/out/<name>.docx for each docs/design/workflows/<name>.md
#
# The Dilon document compiler is located, in order, from:
#   1. the -Compiler parameter
#   2. the DILON_DOC_COMPILER environment variable
#   3. the newest dilon-tools plugin install under %USERPROFILE%\.claude\plugins\cache
#   4. a dilon-claude-tools marketplace checkout under %USERPROFILE%\.claude\plugins\marketplaces
# so the script does not depend on one user's profile path or one plugin version.

param(
    [string]$Compiler = $env:DILON_DOC_COMPILER,
    [string]$DrawioExe = "C:\Program Files\draw.io\draw.io.exe"
)

$ErrorActionPreference = "Stop"

$DesignDir     = $PSScriptRoot
$DiagramsDir   = Join-Path $DesignDir "diagrams"
$PngDir        = Join-Path $DiagramsDir "png"
$WorkflowsDir  = Join-Path $DesignDir "workflows"
$OutDir        = Join-Path $DesignDir "out"
$TempFile      = Join-Path $OutDir "combined.md"
$OutputDoc     = Join-Path $OutDir "Arena_Workflow_Learning_Loop_Design.docx"

# Relative path of the compiler script inside either plugin layout.
$CompilerRelative = "skills\dilon-document-compiler\scripts\generate_dilon_doc.py"

function Find-DilonCompiler {
    # Newest installed version wins: sort the cache's version folders as versions, not text.
    $CacheRoot = Join-Path $env:USERPROFILE ".claude\plugins\cache\dilon-claude-tools\dilon-tools"
    if (Test-Path $CacheRoot) {
        $Newest = Get-ChildItem -Path $CacheRoot -Directory |
            Sort-Object { try { [version]$_.Name } catch { [version]"0.0" } } -Descending |
            Where-Object { Test-Path (Join-Path $_.FullName $CompilerRelative) } |
            Select-Object -First 1
        if ($Newest) { return Join-Path $Newest.FullName $CompilerRelative }
    }
    $MarketplaceCopy = Join-Path $env:USERPROFILE ".claude\plugins\marketplaces\dilon-claude-tools\$CompilerRelative"
    if (Test-Path $MarketplaceCopy) { return $MarketplaceCopy }
    return $null
}

function Invoke-DilonCompiler {
    # Compiles ONE Dilon markdown file to ONE docx with the Dilon document compiler.
    # Used for the main design document (after its sections are combined) and for each
    # workflow design document, so the two builds cannot drift apart.
    #
    # -WorkingDirectory is where the compiler runs. It matters because Pandoc resolves
    # local image references relative to its working directory: the main design runs
    # from docs/design/ so image paths in the markdown (diagrams/png/...) resolve, and
    # a workflow document runs from docs/design/workflows/ so its image paths are
    # relative to that file.
    #
    # The paths are passed as separate arguments through the call operator, never built
    # into a command string, so a crafted file name cannot inject a command.
    # A compiler failure throws with the input path, so the build stops and names the file.
    param(
        [string]$InputPath,
        [string]$OutputPath,
        [string]$WorkingDirectory
    )
    Push-Location $WorkingDirectory
    try {
        python -W "ignore::UserWarning" $Compiler $InputPath $OutputPath
        if ($LASTEXITCODE -ne 0) { throw "Compiler exited with code $LASTEXITCODE on $InputPath" }
    } finally {
        Pop-Location
    }
}

if (-not $Compiler) { $Compiler = Find-DilonCompiler }
if (-not $Compiler -or -not (Test-Path $Compiler)) {
    Write-Error "Dilon document compiler not found. Install the dilon-tools plugin, or pass -Compiler <path to generate_dilon_doc.py>, or set DILON_DOC_COMPILER."
    exit 1
}

if (-not (Test-Path $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir | Out-Null
}
if (-not (Test-Path $PngDir)) {
    New-Item -ItemType Directory -Path $PngDir | Out-Null
}

# Re-export every diagram source to PNG so the compiled document always reflects
# the current .drawio files. Fixed pixel width keeps images within the printed
# page's content width regardless of each diagram's native canvas size.
$DiagramFiles = Get-ChildItem -Path $DiagramsDir -Filter "*.drawio" -File -ErrorAction SilentlyContinue
if ($DiagramFiles -and $DiagramFiles.Count -gt 0) {
    # A missing draw.io fails the build instead of skipping the export. diagrams\png\ is
    # gitignored, so a fresh checkout has no PNG to fall back on, and skipping the export on
    # a machine that still holds an old PNG would silently build a docx with a stale diagram.
    $DiagramNames = ($DiagramFiles | ForEach-Object { $_.Name }) -join ", "
    if (-not (Test-Path $DrawioExe)) {
        Write-Error "draw.io desktop not found at $DrawioExe. These diagram sources need it to export to PNG: $DiagramNames. Install draw.io desktop or pass -DrawioExe <path to draw.io.exe>."
        exit 1
    }
    Write-Host "Exporting $($DiagramFiles.Count) diagram(s) to PNG..."
    foreach ($Diagram in $DiagramFiles) {
        $PngPath = Join-Path $PngDir ($Diagram.BaseName + ".png")
        # Remove the previous PNG first: a stale PNG must never stand in for a failed export.
        if (Test-Path -LiteralPath $PngPath) {
            Remove-Item -LiteralPath $PngPath -Force
        }
        # Piping the GUI executable's output makes PowerShell wait for draw.io to exit
        # before the PNG check below runs; without the pipe the call returns immediately.
        & $DrawioExe -x -f png --width 600 -o $PngPath $Diagram.FullName | Out-Null
        if (-not (Test-Path -LiteralPath $PngPath)) {
            Write-Error "draw.io did not export $($Diagram.Name) to $PngPath. Open the file in draw.io desktop to check it, then re-run."
            exit 1
        }
    }
}

# Collect .md files directly in docs/design/ (non-recursive: excludes out/, diagrams/, source/).
# Name order is document order: 00_meta.md (front matter) first, then NN_NN_<topic>.md.
$Files = Get-ChildItem -Path $DesignDir -Filter "*.md" -File |
    Sort-Object Name

if ($Files.Count -eq 0) {
    Write-Error "No markdown files found in $DesignDir"
    exit 1
}

Write-Host "Combining $($Files.Count) section files..."

$Parts = foreach ($File in $Files) {
    Get-Content $File.FullName -Raw -Encoding UTF8
}
$Combined = ($Parts -join "`n`n").TrimEnd() + "`n"
[System.IO.File]::WriteAllText($TempFile, $Combined, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Running dilonc ($Compiler)..."
Invoke-DilonCompiler -InputPath $TempFile -OutputPath $OutputDoc -WorkingDirectory $DesignDir

Write-Host "Output: $OutputDoc"

# Per-workflow design documents: each .md directly in workflows\ is a standalone Dilon
# document with its own front matter, signature page and revision history. It is compiled
# on its own to out\<BaseName>.docx, with the working directory set to workflows\ so image
# paths in a workflow document are relative to that file. The collection is non-recursive,
# and the main collection above is non-recursive too, so nothing in workflows\ ever
# reaches the main design document. TEMPLATE_workflow.md is compiled like any other, which
# exercises this path before any real workflow document exists.
if (Test-Path $WorkflowsDir) {
    $WorkflowFiles = @(Get-ChildItem -Path $WorkflowsDir -Filter "*.md" -File | Sort-Object Name)
    Write-Host "Compiling $($WorkflowFiles.Count) workflow document(s)..."

    # Every path this script itself writes. A workflow document whose output path equals one
    # of these would silently overwrite it (a workflow file named like the main design
    # document would replace the main docx), so the build stops with the file named instead.
    # Full paths are compared with -contains, which ignores case, because Windows file names
    # are case-insensitive.
    $ReservedOutputs = @($OutputDoc, $TempFile)
    foreach ($Diagram in $DiagramFiles) {
        $ReservedOutputs += Join-Path $PngDir ($Diagram.BaseName + ".png")
    }
    $ReservedFullPaths = @($ReservedOutputs | ForEach-Object { [System.IO.Path]::GetFullPath($_) })

    foreach ($WorkflowFile in $WorkflowFiles) {
        $WorkflowOutput = Join-Path $OutDir ($WorkflowFile.BaseName + ".docx")
        if ($ReservedFullPaths -contains [System.IO.Path]::GetFullPath($WorkflowOutput)) {
            Write-Error "Workflow document $($WorkflowFile.FullName) would write to $WorkflowOutput, which another build output already uses. Rename the workflow file."
            exit 1
        }
        Invoke-DilonCompiler -InputPath $WorkflowFile.FullName -OutputPath $WorkflowOutput -WorkingDirectory $WorkflowsDir
        Write-Host "Output: $WorkflowOutput"
    }
} else {
    Write-Host "No workflows folder at $WorkflowsDir; skipping workflow documents."
}
