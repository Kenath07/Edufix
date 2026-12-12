# Load .env and run EduFix locally (Windows PowerShell).
# Usage:  .\dev.ps1            -> mvn spring-boot:run
#         .\dev.ps1 war        -> run packaged WAR
param([string]$Mode = "run")

$envFile = Join-Path $PSScriptRoot ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            [Environment]::SetEnvironmentVariable($parts[0].Trim(), $parts[1].Trim(), "Process")
            Write-Host "loaded $($parts[0].Trim())"
        }
    }
} else {
    Write-Warning ".env not found - create it from .env.example"
}

if ($Mode -eq "war") {
    java -jar (Join-Path $PSScriptRoot "target\edufix.war")
} else {
    Push-Location $PSScriptRoot
    .\mvnw.cmd spring-boot:run
    Pop-Location
}
