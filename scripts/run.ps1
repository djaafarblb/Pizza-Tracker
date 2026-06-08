$ErrorActionPreference = "Stop"

#region agent log
function Write-DebugLog {
    param(
        [string]$HypothesisId,
        [string]$Location,
        [string]$Message,
        [hashtable]$Data
    )
    $entry = @{
        sessionId    = "f74ce1"
        runId        = "pre-fix"
        hypothesisId = $HypothesisId
        location     = $Location
        message      = $Message
        data         = $Data
        timestamp    = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    } | ConvertTo-Json -Compress
    $logPath = Join-Path (Split-Path -Parent $PSScriptRoot) "debug-f74ce1.log"
    Add-Content -Path $logPath -Value $entry
}
#endregion

# Ensure sqlite3 (go-sqlite3) can load by enabling CGO.
$env:CGO_ENABLED = "1"
#region agent log
$gccCmd = Get-Command gcc -ErrorAction SilentlyContinue
if (-not $gccCmd) {
    $altGcc = Get-Command x86_64-w64-mingw32-gcc -ErrorAction SilentlyContinue
    if ($altGcc) {
        $env:CC = $altGcc.Source
        $gccCmd = $altGcc
        Write-DebugLog -HypothesisId "H5" -Location "scripts/run.ps1:31" -Message "Using alternate MinGW gcc as CC" -Data @{
            cc = $env:CC
        }
    }
}
Write-DebugLog -HypothesisId "H1" -Location "scripts/run.ps1:24" -Message "Environment prepared" -Data @{
    cgoEnabled = $env:CGO_ENABLED
    cc         = (go env CC)
    hasGccCmd  = [bool]$gccCmd
}
#endregion

#region agent log
if (-not $gccCmd) {
    Write-DebugLog -HypothesisId "H2" -Location "scripts/run.ps1:34" -Message "gcc command not found in PATH" -Data @{
        path = $env:Path
    }
    Write-Error "gcc not found in PATH. Install a C compiler (e.g. MSYS2/MinGW) and retry."
}
#endregion

#region agent log
Write-DebugLog -HypothesisId "H3" -Location "scripts/run.ps1:42" -Message "Launching go run" -Data @{
    command = "go run ./cmd"
}
#endregion
go run ./cmd
