# Compiles the Arena Workflow Learning Loop software design from numbered markdown sections.
# Run from anywhere -- uses $PSScriptRoot for paths.
#
# Usage:   .\compile.ps1 [-Compiler <path to generate_dilon_doc.py>]
# Output:  docs/design/out/Arena_Workflow_Learning_Loop_Design.docx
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

$DesignDir   = $PSScriptRoot
$DiagramsDir = Join-Path $DesignDir "diagrams"
$PngDir      = Join-Path $DiagramsDir "png"
$OutDir      = Join-Path $DesignDir "out"
$TempFile    = Join-Path $OutDir "combined.md"
$OutputDoc   = Join-Path $OutDir "Arena_Workflow_Learning_Loop_Design.docx"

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
    if (-not (Test-Path $DrawioExe)) {
        Write-Error "draw.io desktop not found at $DrawioExe -- install it or pass -DrawioExe."
        exit 1
    }
    Write-Host "Exporting $($DiagramFiles.Count) diagram(s) to PNG..."
    foreach ($Diagram in $DiagramFiles) {
        $PngPath = Join-Path $PngDir ($Diagram.BaseName + ".png")
        & $DrawioExe -x -f png --width 600 -o $PngPath $Diagram.FullName | Out-Null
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
# Run from docs/design/ so relative image paths in the markdown (diagrams/png/...) resolve correctly,
# since Pandoc resolves local image references relative to its working directory.
Push-Location $DesignDir
try {
    python -W "ignore::UserWarning" $Compiler $TempFile $OutputDoc
    if ($LASTEXITCODE -ne 0) { throw "Compiler exited with code $LASTEXITCODE" }
} finally {
    Pop-Location
}

Write-Host "Output: $OutputDoc"
