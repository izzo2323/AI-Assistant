# stop-ai.ps1 — Stops Open WebUI and Ollama

$webUiPort = 8080

# --- Open WebUI ---
Write-Host "Stopping Open WebUI..."
$listeners = netstat -ano | Select-String "TCP\s+0\.0\.0\.0:$webUiPort\s+.*LISTENING"
if ($listeners) {
    foreach ($line in $listeners) {
        $pid = ($line.ToString().Trim() -split "\s+")[-1]
        if ($pid -match "^\d+$") {
            Stop-Process -Id ([int]$pid) -Force -ErrorAction SilentlyContinue
            Write-Host "  Stopped process $pid (port $webUiPort)."
        }
    }
} else {
    Write-Host "  Open WebUI was not running."
}

# Close any minimized PowerShell windows running open-webui
Get-Process -Name "powershell" -ErrorAction SilentlyContinue | Where-Object {
    try { ($_.MainWindowTitle -eq "") -and ($_ | Get-Process) } catch { $false }
} | ForEach-Object {
    $cmdline = (Get-WmiObject Win32_Process -Filter "ProcessId=$($_.Id)").CommandLine
    if ($cmdline -like "*open-webui*") {
        $_ | Stop-Process -Force -ErrorAction SilentlyContinue
        Write-Host "  Closed Open WebUI terminal window."
    }
}

# --- Ollama ---
Write-Host "Stopping Ollama..."
$ollama = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
if ($ollama) {
    Stop-Process -Name "ollama" -Force -ErrorAction SilentlyContinue
    Write-Host "  Ollama stopped."
} else {
    Write-Host "  Ollama was not running."
}

Write-Host "All done. AI assistant is shut down."
