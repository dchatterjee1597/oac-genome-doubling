[CmdletBinding()]
param(
    [ValidateSet('demo', 'test', 'private', 'test-private', 'references', 'biology')]
    [string]$Mode = 'demo',
    [string]$Archive,
    [string]$Rscript,
    [string]$Python
)
$ErrorActionPreference = 'Stop'
$oldLocale = $env:LC_ALL
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    if (-not $Rscript) {
        $Rscript = (Get-Command Rscript.exe -ErrorAction SilentlyContinue).Source
        if (-not $Rscript) { $Rscript = Join-Path $env:ProgramFiles 'R\R-4.5.2\bin\Rscript.exe' }
    }
    $env:LC_ALL = 'C'
    if ($Mode -in 'private','test-private','references','biology') {
        if (-not $Python) {
            $Python = Join-Path $HOME '.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe'
            if (-not (Test-Path -LiteralPath $Python)) { $Python = 'python.exe' }
        }
        if ($Mode -eq 'references') {
            & $Python -B scripts/references.py
        } elseif ($Mode -in 'private','biology') {
            if (-not $Archive) { throw 'Supply the full original project directory with -Archive.' }
            $extra = @()
            if ($Mode -eq 'biology') { $extra = @('--biology') }
            & $Python -B scripts/private.py $Archive --rscript $Rscript @extra
        } else {
            & $Python -B tests/test_private.py
        }
    } elseif ($Mode -eq 'test') {
        & $Rscript --vanilla tests/run.R
    } else {
        & $Rscript --vanilla scripts/demo.R
    }
    if ($LASTEXITCODE -ne 0) { throw "Workflow failed with status $LASTEXITCODE" }
} finally {
    $env:LC_ALL = $oldLocale
    Pop-Location
}
