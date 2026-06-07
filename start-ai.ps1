# start-ai.ps1 — Starts Ollama and Open WebUI, then opens the browser

$ollamaExe   = "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe"
$openWebUi   = "C:\Users\Nick Rizzo\AppData\Local\Programs\Python\Python311\Scripts\open-webui.exe"
$webUiPort   = 8080
$localUrl    = "http://localhost:$webUiPort"
$timeout     = 180  # seconds to wait for Open WebUI to be ready (first launch can be slow)

# Resolve Tailscale IP dynamically in case it ever changes
$tailscaleIp = (tailscale ip --4 2>$null).Trim()
$tailscaleUrl = if ($tailscaleIp) { "http://${tailscaleIp}:$webUiPort" } else { $null }

# --- Ollama ---
$ollamaRunning = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
if ($ollamaRunning) {
    Write-Host "Ollama is already running."
} else {
    Write-Host "Starting Ollama..."
    Start-Process -FilePath $ollamaExe -WindowStyle Hidden
    Start-Sleep -Seconds 3
}

# --- Open WebUI ---
$existingWebUi = netstat -ano | Select-String "0\.0\.0\.0:$webUiPort\s+.*LISTENING"
if ($existingWebUi) {
    Write-Host "Open WebUI is already running on port $webUiPort."
} else {
    Write-Host "Starting Open WebUI..."
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "& '$openWebUi' serve" -WindowStyle Minimized
}

# --- Wait until ready ---
Write-Host "Waiting for Open WebUI to be ready..."
$elapsed = 0
$ready   = $false
while (-not $ready -and $elapsed -lt $timeout) {
    Start-Sleep -Seconds 2
    $elapsed += 2
    try {
        $null = Invoke-WebRequest -Uri $localUrl -TimeoutSec 2 -ErrorAction Stop -UseBasicParsing
        $ready = $true
    } catch {
        # still starting up
    }
}

if ($ready) {
    Write-Host ""
    Write-Host "Open WebUI is ready!"
    Write-Host "  This PC   : $localUrl"
    if ($tailscaleUrl) {
        Write-Host "  Other devices (Tailscale): $tailscaleUrl"
    }
    Write-Host ""
    Start-Process $localUrl
} else {
    Write-Host "Timed out waiting for Open WebUI. Try opening $localUrl manually."
}
