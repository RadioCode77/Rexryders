$token = "8408105512:AAFQsN9txQbSto4LERny_LTG_MUr11cGyRY"
$chatID = "5026299037"
$telegramUrl = "https://api.telegram.org/bot$token/sendMessage"

2references
function Send-TelegramMessage {
    param ($message)
    Invoke-RestMethod -Uri $telegramUrl -Method Post -Body @{
        chat_id = $chatID
        text = $message
    }
}
$existingDrives = Get-Volume | Where-Object { $_.DriveType -eq 'Removable'} | Select-Object -ExpandProperty DriveLetter

Write-Host "Monitoring to know when a USB stick is inserted... press ctrl+c to stop"

while ($true) {
    $currentDrives = Get-Volume | Where-Object { $_.DriveType -eq 'Removable' } | Select-Object -ExpandProperty DriveLetter
    $newDrives = $currentDrives | Where-Object { $existingDrives -notcontains $_ }

    foreach ($drive in $newDrives) {
        Send-TelegramMessage -message "At your system A USB drive '${drive}:'was inserted exactly at $(Get-Date)"
        Write-Host "Detected USB: $drive"
    }
    $existingDrives = $currentDrives

    Start-Sleep -Seconds 3
}