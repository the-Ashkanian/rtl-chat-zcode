# RTL Patch for ZCode - run this after every ZCode update
# Right-click -> Run with PowerShell (as Administrator)

$ZCodeDir = "$env:LOCALAPPDATA\Programs\ZCode"
$AsarPath = "$ZCodeDir\resources\app.asar"
$PatchScript = "$ZCodeDir\rtl\asar-work\patch-asar.mjs"
$ExtDir = "$ZCodeDir\rtl\extension"

# Check admin
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    $result = [System.Windows.Forms.MessageBox]::Show(
        "This script needs Administrator rights to modify app.asar.`n`nPlease right-click the script and choose 'Run as Administrator'.",
        "RTL Patch - Need Admin",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    exit 1
}

Add-Type -AssemblyName System.Windows.Forms

# Check ZCode is closed
$procs = Get-Process -Name "ZCode" -ErrorAction SilentlyContinue
if ($procs) {
    $result = [System.Windows.Forms.MessageBox]::Show(
        "ZCode is currently running.`n`nPlease close ZCode first (right-click tray icon -> Quit), then click OK to retry.",
        "RTL Patch - Close ZCode First",
        [System.Windows.Forms.MessageBoxButtons]::OKCancel,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    if ($result -eq 'Cancel') { exit 0 }

    $procs = Get-Process -Name "ZCode" -ErrorAction SilentlyContinue
    if ($procs) {
        [System.Windows.Forms.MessageBox]::Show("ZCode is still running. Please close it and run the script again.", "RTL Patch", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        exit 1
    }
}

# Check files exist
if (-not (Test-Path $AsarPath)) {
    [System.Windows.Forms.MessageBox]::Show("app.asar not found at:`n$AsarPath`n`nIs ZCode installed?", "RTL Patch - Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    exit 1
}
if (-not (Test-Path $PatchScript)) {
    [System.Windows.Forms.MessageBox]::Show("patch-asar.mjs not found at:`n$PatchScript`n`nMake sure the rtl folder is inside the ZCode directory.", "RTL Patch - Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    exit 1
}

# Delete old backup so a fresh one is made for this ZCode version
$backupPath = "$ZCodeDir\rtl\asar-work\app.asar.bak"
if (Test-Path $backupPath) {
    Remove-Item $backupPath -Force
}

# Run the patch
$env:ZCODE_ASAR = $AsarPath
$output = node $PatchScript --apply 2>&1 | Out-String

if ($output -match "APPLY DONE") {
    [System.Windows.Forms.MessageBox]::Show(
        "RTL patch applied successfully!`n`nYou can now open ZCode.`nPersian/Arabic messages will appear right-aligned.",
        "RTL Patch - Done",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    )
} elseif ($output -match "already patched") {
    [System.Windows.Forms.MessageBox]::Show(
        "ZCode is already patched with RTL support.`nNo changes were needed.",
        "RTL Patch - Already Applied",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    )
} else {
    [System.Windows.Forms.MessageBox]::Show(
        "Patch failed. Output:`n`n$output",
        "RTL Patch - Error",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
    exit 1
}
