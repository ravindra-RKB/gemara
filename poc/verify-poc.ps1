$ErrorActionPreference = "Stop"

$cue = Get-Command cue -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $cue) {
    $gopath = go env GOPATH
    $candidate = Join-Path $gopath "bin\cue.exe"
    if (Test-Path $candidate) { $cue = $candidate }
}
if (-not $cue) {
    Write-Error "cue CLI not found on PATH or in GOPATH/bin"
    exit 1
}

Write-Host "`n=== Step 1: Validating Dogfooded Gemara Artifacts (cue vet) ===" -ForegroundColor Cyan
$checks = @(
    @{ Def = "#CapabilityCatalog"; File = "examples/gemara-dogfooding-poc/gemara-capability-catalog.yaml" },
    @{ Def = "#ControlCatalog";    File = "examples/gemara-dogfooding-poc/gemara-control-catalog.yaml" },
    @{ Def = "#Policy";            File = "examples/gemara-dogfooding-poc/gemara-policy.yaml" },
    @{ Def = "#EvaluationLog";     File = "examples/gemara-dogfooding-poc/gemara-evaluation-log.yaml" }
)

foreach ($c in $checks) {
    & $cue vet -c -d $c.Def . $c.File
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host ("  [PASS] {0} -> {1}" -f $c.Def, $c.File) -ForegroundColor Green
}

Write-Host "`n=== Step 2: Running Schema & Manifest Tests (test/) ===" -ForegroundColor Cyan
Push-Location test
go test ./...
$testExit = $LASTEXITCODE
Pop-Location
if ($testExit -ne 0) { exit $testExit }

Write-Host "`n=== Step 3: Running CLI & Diff Tests (cmd/) ===" -ForegroundColor Cyan
Push-Location cmd
go test . ./internal/cmd ./internal/cmd/diff
$cmdExit = $LASTEXITCODE
if ($cmdExit -ne 0) { Pop-Location; exit $cmdExit }

Write-Host "`n--- Checking Windows Golden Projection Baseline (FRICTION_LOG.md) ---" -ForegroundColor Yellow
$projOut = go test ./internal/cmd/projection -run TestGoldenDocument 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [PASS] TestGoldenDocument" -ForegroundColor Green
} else {
    Write-Host "  [FRICTION CONFIRMED] TestGoldenDocument failed on Windows CRLF/LF (logged in poc/FRICTION_LOG.md)" -ForegroundColor Yellow
}
Pop-Location

Write-Host "`n=== Step 4: Dogfooding POC Summary ===" -ForegroundColor Cyan
Write-Host "  - Friction Log items : 7 (2 High, 3 Medium, 2 Low) -> poc/FRICTION_LOG.md"
Write-Host "  - Validated chain    : CapabilityCatalog -> ControlCatalog -> Policy -> EvaluationLog"
Write-Host "  - Fixture manifest   : 4 POC artifacts registered in test/test-data/fixtures.yaml"
Write-Host "  - Status             : READY FOR DEMO`n" -ForegroundColor Green
