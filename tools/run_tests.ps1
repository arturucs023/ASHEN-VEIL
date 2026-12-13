param(
    [string]$Godot = "godot"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

$commands = @(
    @("--script", "res://tests/test_runner.gd"),
    @("--script", "res://tests/integration/combat_flow.gd"),
    @("res://tests/integration/level_flow.tscn"),
    @("--script", "res://tests/integration/qa_audit.gd")
)

foreach ($arguments in $commands) {
    $label = $arguments -join " "
    Write-Host ""
    Write-Host "=== $label ==="
    & $Godot --headless --path $root @arguments
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Falló: $label (exit $LASTEXITCODE)"
        exit $LASTEXITCODE
    }
}

Write-Host ""
Write-Host "Todas las suites pasaron."
