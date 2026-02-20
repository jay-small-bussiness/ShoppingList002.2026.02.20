param(
  [Parameter(Mandatory=$true)]
  [string]$ProjectDir,                  # Example: C:\Dev\ShoppingList002
  [string]$OutDir = "$env:USERPROFILE\Desktop\zips",
  [string]$NamePrefix = "ShoppingList002",
  [switch]$ExcludeSln                    # Add this switch if you want to exclude .sln
)

# ---- Preparation ------------------------------------------------------------
if (-not (Test-Path $ProjectDir)) { throw "ProjectDir not found: $ProjectDir" }
$ProjectDir = (Resolve-Path $ProjectDir).Path
$timestamp   = (Get-Date -Format "yyyy-MM-dd_HHmm")
$zipName     = "$NamePrefix`_$timestamp.zip"
$destZipPath = Join-Path $OutDir $zipName

# Temporary directory
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ZipProject_" + [System.Guid]::NewGuid())
$tempSrc  = Join-Path $tempRoot "src"
New-Item -ItemType Directory -Path $tempSrc | Out-Null
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# ---- Copy with exclusions ---------------------------------------------------
# Exclude bin/obj/.git/.vs folders and some files
$xd = @("bin","obj",".git",".vs")
$xf = @("*.pdb","*.user","*.suo")

if ($ExcludeSln) { $xf += "*.sln" }

$rc = robocopy $ProjectDir $tempSrc /MIR /XD $xd /XF $xf /R:0 /W:0 /NFL /NDL /NJH /NJS /NP
if ($LASTEXITCODE -gt 1) { throw "robocopy failed with code: $LASTEXITCODE" }

# ---- Zip --------------------------------------------------------------------
if (Test-Path $destZipPath) { Remove-Item $destZipPath -Force }

Compress-Archive -Path (Join-Path $tempSrc '*') -DestinationPath $destZipPath

# ---- Cleanup ----------------------------------------------------------------
Remove-Item $tempRoot -Recurse -Force

Write-Host "ZIP created: $destZipPath"
