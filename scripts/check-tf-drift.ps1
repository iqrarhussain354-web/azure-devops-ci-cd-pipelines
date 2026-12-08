<#
.SYNOPSIS
    Detects configuration drift between deployed Azure Landing Zone resources and Terraform state.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WorkingDirectory
)

$ErrorActionPreference = "Stop"
Push-Location $WorkingDirectory
try {
    terraform init -input=false | Out-Null
    terraform plan -detailed-exitcode -input=false
    switch ($LASTEXITCODE) {
        0 { Write-Host "No infrastructure drift detected." }
        2 {
            Write-Warning "Infrastructure drift detected in $WorkingDirectory!"
            exit 2
        }
        default {
            Write-Error "Terraform drift check failed with exit code $LASTEXITCODE"
            exit $LASTEXITCODE
        }
    }
} finally {
    Pop-Location
}
