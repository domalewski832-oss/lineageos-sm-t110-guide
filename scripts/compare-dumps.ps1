<#
.SYNOPSIS
  List every byte that differs between two partition dumps of the same size.
  Read-only. Use it to check that clearing the boot-mode flag changed only
  the expected byte(s).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\compare-dumps.ps1 -Before .\PARAM.img -After .\param-after.bin
#>
param(
    [Parameter(Mandatory = $true)][string]$Before,
    [Parameter(Mandatory = $true)][string]$After
)

$a = [System.IO.File]::ReadAllBytes((Resolve-Path $Before).Path)
$b = [System.IO.File]::ReadAllBytes((Resolve-Path $After).Path)
if ($a.Length -ne $b.Length) { "Sizes differ: $($a.Length) vs $($b.Length)"; exit 1 }

$diff = @()
for ($i = 0; $i -lt $a.Length; $i++) {
    if ($a[$i] -ne $b[$i]) { $diff += ("0x{0:x6}: {1:x2} -> {2:x2}" -f $i, $a[$i], $b[$i]) }
}
"Bytes changed: $($diff.Count)"
$diff
