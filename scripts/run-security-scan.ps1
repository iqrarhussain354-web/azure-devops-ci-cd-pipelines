<#
.SYNOPSIS
    Runs static code analysis and secret/IaC security scanning during PR and CI gates.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetPath = "."
)

$ErrorActionPreference = "Stop"
Write-Host "Running PR/CI security scan against: $TargetPath"

# Check for accidental plaintext secrets or state files
$forbiddenPatterns = @(("github" + "_pat_"), ("BEGIN " + "RSA PRIVATE KEY"), ("Account" + "Key="))
$selfPath = $MyInvocation.MyCommand.Path
$files = Get-ChildItem -Path $TargetPath -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch "[\\/]\.git[\\/]" -and $_.FullName -ne $selfPath }

$findings = @()
foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    if (-not $content) { continue }
    foreach ($pattern in $forbiddenPatterns) {
        if ($content -match [regex]::Escape($pattern)) {
            $findings += "Potential secret pattern '$pattern' found in $($file.FullName)"
        }
    }
}

if ($findings.Count -gt 0) {
    $findings | ForEach-Object { Write-Error $_ }
    exit 1
}

if (Get-Command checkov -ErrorAction SilentlyContinue) {
    checkov -d $TargetPath --quiet
} else {
    Write-Host "Checkov not installed on runner; secret hygiene scan passed."
}
