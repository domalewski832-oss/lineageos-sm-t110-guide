<#
.SYNOPSIS
  Locate samsung_bootmode_setting.inf in a dump of the PARAM partition
  of a Samsung Galaxy Tab 3 Lite 7.0 (SM-T110). Read-only.

.DESCRIPTION
  PARAM (mmcblk0p8) holds a small Samsung "J4FS" file system. Each file uses
  two 0x800-byte pages: a header page (magic 0x12345678 at +0x08, data length
  at +0x1C, file name at +0x20) and a data page right after it, which is a
  copy of the header whose first bytes are replaced by the file's data.
  When samsung_bootmode_setting.inf holds 00 00 00 01, S-Boot always boots
  the recovery ("RECOVERY_BY_PARAM").

  This script only reads the dump you give it. It prints the data offset
  (hex and decimal), the current value and the SHA-256 of the dump, to use
  with clear-bootmode-flag.sh.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\find-bootmode-flag.ps1 -Path .\PARAM.img
#>
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$Name = "samsung_bootmode_setting.inf"
)

$full = (Resolve-Path $Path).Path
$b = [System.IO.File]::ReadAllBytes($full)
$magic = [uint32]0x12345678

function Get-EntryName([int]$o) {
    $start = $o + 0x20
    $end = $start
    while ($end -lt $start + 64 -and $end -lt $b.Length -and $b[$end] -ne 0) { $end++ }
    return [System.Text.Encoding]::ASCII.GetString($b, $start, $end - $start)
}

$found = @()
for ($o = 0; $o + 0x1000 -le $b.Length; $o += 0x800) {
    if ([BitConverter]::ToUInt32($b, $o + 8) -ne $magic) { continue }
    if ((Get-EntryName $o) -ne $Name) { continue }
    $d = $o + 0x800
    if ((Get-EntryName $d) -ne $Name) { continue }
    $len = [BitConverter]::ToUInt32($b, $o + 0x1C)
    $n = [Math]::Min([int]$len, 16)
    $value = (0..($n - 1) | ForEach-Object { "{0:x2}" -f $b[$d + $_] }) -join " "
    $found += [pscustomobject]@{
        HeaderHex = "0x{0:x6}" -f $o
        DataHex   = "0x{0:x6}" -f $d
        DataDec   = $d
        Length    = $len
        Value     = $value
    }
}

$sha = (Get-FileHash $full -Algorithm SHA256).Hash.ToLower()
"Dump    : $full ($($b.Length) bytes)"
"SHA-256 : $sha"
"Entries named '$Name' : $($found.Count)"
$found | Format-Table -AutoSize | Out-String

if ($found.Count -ne 1) {
    "Expected exactly one entry. Do not write anything; check the dump by hand."
    exit 1
}
$f = $found[0]
if ($f.Length -ne 4) { "Unexpected data length ($($f.Length)). Do not write anything."; exit 1 }
switch ($f.Value) {
    "00 00 00 01" {
        "Flag is SET: the bootloader will keep booting the recovery."
        "To clear it from TWRP (the script checks the whole partition against this dump first):"
        "  adb push clear-bootmode-flag.sh /tmp/"
        "  adb shell sh /tmp/clear-bootmode-flag.sh $($f.DataDec) $sha"
    }
    "00 00 00 00" { "Flag is clear: nothing to do." }
    default       { "Unknown value '$($f.Value)'. Do not write anything." ; exit 1 }
}
