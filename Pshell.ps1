$networks = netsh wlan show profiles | Select-String "All User Profiles"
foreach ($net in $networks) {
    $name = ($net -split ":")[1].Trim()
    Write-Host "Wi-Fi: $name"
    netsh wlan show profile name="$name" key=clear | Select-String "key content"
    Write-Host ""
}