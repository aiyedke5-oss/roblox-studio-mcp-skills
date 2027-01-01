# Examples: ./install.ps1 -Version
#           ./install.ps1 install -Client both
[CmdletBinding(DefaultParameterSetName="Action")]
param(
    [Parameter(ParameterSetName="Version",Mandatory)][switch] $Version,
    [Parameter(ParameterSetName="Action",Position=0)][ValidateSet("list","doctor","install","check","update","remove","restore")]
    [string] $Action = "list",
    [Parameter(ParameterSetName="Action")][ValidateSet("codex","claude","both")][string] $Client,
    [Parameter(ParameterSetName="Action")][ValidateNotNullOrEmpty()][string] $Project,
    [Parameter(ParameterSetName="Action")][ValidateNotNullOrEmpty()][string] $Skill,
    [Parameter(ParameterSetName="Action")][ValidateNotNullOrEmpty()][string] $Root,
    [Parameter(ParameterSetName="Action")][ValidateNotNullOrEmpty()][string] $Backup,
    [Parameter(ParameterSetName="Action")][switch] $DryRun
)
$ErrorActionPreference = "Stop"
$entry = Join-Path $PSScriptRoot "scripts/install.py"
if (-not (Test-Path -LiteralPath $entry -PathType Leaf)) {
    throw "Extract the entire release ZIP before running install.ps1. Missing scripts/install.py."
}
$command = if ($Version) { "--version" } else { $Action.ToLowerInvariant() }
$arguments = @("-I", "-B", $entry, $command)
if ($Client) { $arguments += @("--client", $Client.ToLowerInvariant()) }
if ($Project) { $arguments += @("--project", $Project) }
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
} elseif (Get-Command python -CommandType Application -ErrorAction SilentlyContinue) {
    & python @arguments
} else {
    throw "Install Python 3.12 or newer, or set PYTHON to the interpreter path."
}
exit $LASTEXITCODE
