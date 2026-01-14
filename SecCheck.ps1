# ==============================
# Windows Security Audit Script
# ==============================
# Author: Entry-Level Cybersecurity Audit
# Purpose: Perform automated Windows security auditing
# ==============================

# Output report file
$reportFile = "C:\SecurityAuditReport.txt"
"Windows Security Audit Report - $(Get-Date)" | Out-File $reportFile
"`n==============================`n" | Out-File $reportFile -Append

# ------------------------------
# 1. Windows Firewall Status
# ------------------------------
"1. Windows Firewall Status:`n" | Out-File $reportFile -Append
Get-NetFirewallProfile | Select-Object Name, Enabled | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 2. Windows Defender / Antivirus Status
# ------------------------------
"2. Windows Defender / Antivirus Status:`n" | Out-File $reportFile -Append
Get-MpComputerStatus | Select-Object AMServiceEnabled, AntispywareEnabled, AntivirusEnabled, RealTimeProtectionEnabled | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 3. Windows Update & Patch Status
# ------------------------------
"3. Windows Update Status:`n" | Out-File $reportFile -Append
Get-WindowsUpdateLog -ErrorAction SilentlyContinue | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 4. Local User Accounts Enumeration
# ------------------------------
"4. Local User Accounts:`n" | Out-File $reportFile -Append
Get-LocalUser | Select-Object Name, Enabled, LastLogon | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 5. Administrator Privilege Detection
# ------------------------------
"5. Users with Administrator Privileges:`n" | Out-File $reportFile -Append
Get-LocalGroupMember -Group "Administrators" | Select-Object Name, ObjectClass | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 6. Password Policy Audit
# ------------------------------
"6. Password Policy:`n" | Out-File $reportFile -Append
net accounts | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 7. Open Network Ports Scan
# ------------------------------
"7. Open Network Ports:`n" | Out-File $reportFile -Append
Get-NetTCPConnection | Where-Object {$_.State -eq "Listen"} | Select-Object LocalAddress, LocalPort, State | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 8. Running Services Audit
# ------------------------------
"8. Running Services:`n" | Out-File $reportFile -Append
Get-Service | Where-Object {$_.Status -eq "Running"} | Select-Object Name, DisplayName, Status | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 9. Suspicious Processes Detection
# ------------------------------
"9. Suspicious Processes:`n" | Out-File $reportFile -Append
Get-Process | Where-Object {$_.CPU -gt 100} | Select-Object Name, Id, CPU | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 10. Security Event Logs Analysis
# ------------------------------
"10. Recent Security Event Logs:`n" | Out-File $reportFile -Append
Get-EventLog -LogName Security -Newest 10 | Select-Object TimeGenerated, EntryType, EventID, Message | Out-File $reportFile -Append
"`n" | Out-File $reportFile -Append

# ------------------------------
# 11. Automatic Report Generation
# ------------------------------
"11. Report Generated at $(Get-Date)`n" | Out-File $reportFile -Append
"==============================`n" | Out-File $reportFile -Append

Write-Host "Security Audit Completed! Report saved to $reportFile"
