$token = "8408105512:AAFQsN9txQbSto4LERny_LTG_MUr11cGyRY"
$chatID = "5026299037"
$message = "im just testing this bot to know if it is working $(Get-Date)"
$uri = "https://api.telegram.org/bot$token/sendMessage"
Invoke-RestMethod -Uri $uri -Method POST -Body @{
    chat_id = $chatID
    text = $message
} | Out-Null

Write-Host "power shell has successfully sent your message"