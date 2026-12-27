[CmdletBinding()]
param(
    [Parameter(Position=0)][ValidateSet("list","doctor","install","check","update","remove","restore")]
    [string] $Action = "list",
    [ValidateNotNullOrEmpty()][string] $Skill,
    [ValidateNotNullOrEmpty()][string] $Root,
    [ValidateNotNullOrEmpty()][string] $Backup,
    [switch] $DryRun
)
$ErrorActionPreference = "Stop"
$arguments = @("-I", (Join-Path $PSScriptRoot "scripts/install.py"), $Action.ToLowerInvariant())
if ($Skill) { $arguments += @("--skill", $Skill) }
if ($Root) { $arguments += @("--root", $Root) }
if ($Backup) { $arguments += @("--backup", $Backup) }
if ($DryRun) { $arguments += "--dry-run" }
if ($env:PYTHON) {
    & $env:PYTHON @arguments
} elseif (Get-Command py -CommandType Application -ErrorAction SilentlyContinue) {
    & py -3 @arguments
} elseif (Get-Command python3 -CommandType Application -ErrorAction SilentlyContinue) {
    & python3 @arguments
} else {
    & python @arguments
}
exit $LASTEXITCODE
