# Usage: powershell -File game/tools/check.ps1 [-Scene N] [-Auto] [-Frames 6000]
# Runs the game headless (bounded by frame count), prints errors + story log lines.
param([int]$Scene = 1, [switch]$Auto, [int]$Frames = 6000)
$root = Split-Path (Split-Path $PSScriptRoot)
$g = Join-Path $root "Godot_v4.3-stable_win64_console.exe"
$args2 = @("--headless", "--path", $root, "--quit-after", "$Frames", "--", "--scene=$Scene")
if ($Auto) { $args2 += "--auto" }
# dummy-renderer noise (headless has no meshes) is filtered out
& $g @args2 2>&1 | ForEach-Object { "$_" } |
  Where-Object { $_ -notmatch 'Parameter "m" is null|mesh_storage\.h|dummy' } |
  Where-Object { $_ -match "ERROR|SCRIPT|WARNING: .*res://game|SCENE|TEST OK|THE END|SHOT|at: .*res://" } | Select-Object -First 60
