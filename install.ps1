[CmdletBinding()]
param(
    [Parameter(Position=0)][ValidateSet("list","install","update","remove")]
    [string] $Action = "list",
    [string] $Skill,
    [string] $Root
)
$ErrorActionPreference = "Stop"
$arguments = @((Join-Path $PSScriptRoot "scripts/install.py"), $Action)
if ($Skill) { $arguments += @("--skill", $Skill) }
if ($Root) { $arguments += @("--root", $Root) }
if (Get-Command py -CommandType Application -ErrorAction SilentlyContinue) {
    & py -3 @arguments
} elseif (Get-Command python3 -CommandType Application -ErrorAction SilentlyContinue) {
    & python3 @arguments
} else {
    & python @arguments
}
exit $LASTEXITCODE
