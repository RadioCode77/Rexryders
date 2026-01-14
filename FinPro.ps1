#Automated Window Security Audit#

$Desktop = [Environment]::GetFolderPath("Desktop")
$HtmlReport = "$Desktop\Windows_Security_Audit_Report.html"
$PdfReport  = "$Desktop\Windows_Security_Audit_Report.pdf"

#HTML 
function Start-Report {
@"
<html>
<head>
<title>Windows Security Audit Report</title>
<style>
body { font-family: Segoe UI; }
h1 { color: #1F618D; }
h2 { color: #117864; }
.good { color: green; }
.warn { color: orange; }
.bad { color: red; }
table { border-collapse: collapse; width: 100%; }
th, td { border: 1px solid black; padding: 6px; }
th { background-color: #D6EAF8; }
</style>
</head>
<body>

<h1>Windows Security Audit Report</h1>
<p><b>Date:</b> $(Get-Date)</p>
<hr>
"@ | Out-File $HtmlReport
}

#(1)Windows Firewall Status
function Check-Firewall {
"<h2>1. Windows Firewall Status</h2>" | Out-File $HtmlReport -Append
$fw = Get-NetFirewallProfile
$fw | ConvertTo-Html -Fragment | Out-File $HtmlReport -Append

if ($fw.Enabled -contains $false) {
"<p class='bad'>⚠ Firewall is disabled on one or more profiles</p>" | Out-File $HtmlReport -Append
} else {
"<p class='good'>✔ Firewall is enabled on all profiles</p>" | Out-File $HtmlReport -Append
}
}

#(2)Windows Defender/Antivirus Status
function Check-Antivirus {
"<h2>2. Antivirus Status</h2>" | Out-File $HtmlReport -Append
try {
    $av = Get-MpComputerStatus -ErrorAction Stop
}
catch {
    "<p class='warn'>⚠ Windows Defender is not available on this system.</p>" |
    Out-File $HtmlReport -Append
    return
}

$av | Select AntivirusEnabled, RealTimeProtectionEnabled |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append

if ($av.AntivirusEnabled -and $av.RealTimeProtectionEnabled) {
"<p class='good'>✔ Antivirus protection is active</p>" | Out-File $HtmlReport -Append
} else {
"<p class='bad'>⚠ Antivirus protection is not fully enabled</p>" | Out-File $HtmlReport -Append
}
}

#(3)Windows Update & Patch StaTus
function Check-Updates {
"<h2>3. Windows Update & Patch Status</h2>" | Out-File $HtmlReport -Append
Get-HotFix | Sort InstalledOn -Descending |
Select -First 5 |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(4)Local User Accounts Enumeration
function Check-Users {
"<h2>4. Local User Accounts</h2>" | Out-File $HtmlReport -Append
Get-LocalUser | Select Name, Enabled, LastLogon |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(5)Administrator Privilege Detection
function Check-Admins {
"<h2>5. Administrator Privileges</h2>" | Out-File $HtmlReport -Append
Get-LocalGroupMember Administrators |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(6)Password Policy Audit
function Check-PasswordPolicy {
"<h2>6. Password Policy</h2><pre>" | Out-File $HtmlReport -Append
net accounts | Out-File $HtmlReport -Append
"</pre>" | Out-File $HtmlReport -Append
}

#(7)Open NetWork PortS Scan
function Check-OpenPorts {
"<h2>7. Open Network Ports</h2>" | Out-File $HtmlReport -Append
Get-NetTCPConnection -State Listen |
Select LocalPort, OwningProcess |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(8)Running Services Audit
function Check-Services {            
"<h2>8. Running Services</h2>" | Out-File $HtmlReport -Append
Get-Service -ErrorAction SilentlyContinue |
Where-Object Status -eq Running
Select Name, DisplayName |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(9)Suspicious Processes Detection
function Check-Processes {
"<h2>9. Suspicious Processes</h2>" | Out-File $HtmlReport -Append
$procs = Get-Process | Where CPU -gt 150

if ($procs) {
$procs | Select Name, CPU |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
"<p class='warn'>⚠ High CPU processes detected</p>" | Out-File $HtmlReport -Append
} else {
"<p class='good'>✔ No suspicious processes detected</p>" | Out-File $HtmlReport -Append
}
}

#(10)Security Event Logs Analysis
function Check-Logs {
"<h2>10. Security Event Logs</h2>" | Out-File $HtmlReport -Append
Get-EventLog Security -Newest 7 |
Select TimeGenerated, EventID, EntryType |
ConvertTo-Html -Fragment | Out-File $HtmlReport -Append
}

#(11) GeneRate Automatic Report
function End-Report {
"</body></html>" | Out-File $HtmlReport -Append
}

#STRUCTURE
Start-Report
Check-Firewall
Check-Antivirus
Check-Updates
Check-Users
Check-Admins
Check-PasswordPolicy
Check-OpenPorts
Check-Services
Check-Processes
Check-Logs
End-Report


$Edge = "C:\Program Files (x86)\Microsoft\Edge\Application\143.0.3650.75\msedge.exe"
& "$Edge" --headless --print-to-pdf="$PdfReport" "$HtmlReport"


Write-Host "Audit completed successfully"
Write-Host "PDF Report saved on Desktop"
