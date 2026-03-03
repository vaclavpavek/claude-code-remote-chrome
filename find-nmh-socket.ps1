#!/usr/bin/env pwsh
# find-nmh-socket.ps1 — locate the Claude NMH socket on the Windows host
#
# Run this while `claude --chrome` is active on Windows to find where the
# Native Messaging Host creates its IPC endpoint. Useful for debugging when
# bridge-host.ps1 reports "Pipe not found".

Write-Host "`n[1] C:\tmp\" -ForegroundColor Cyan
Get-ChildItem "C:\tmp\" -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*claude*" -or $_.Extension -eq ".sock" } |
    Select-Object FullName, LastWriteTime

Write-Host "`n[2] %TEMP% ($env:TEMP)" -ForegroundColor Cyan
Get-ChildItem $env:TEMP -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*claude*" -or $_.Extension -eq ".sock" } |
    Select-Object FullName, LastWriteTime

Write-Host "`n[3] %LOCALAPPDATA% ($env:LOCALAPPDATA)" -ForegroundColor Cyan
Get-ChildItem $env:LOCALAPPDATA -Recurse -Depth 4 -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*claude-mcp*" -or $_.Extension -eq ".sock" } |
    Select-Object FullName, LastWriteTime

Write-Host "`n[4] %USERPROFILE% ($env:USERPROFILE)" -ForegroundColor Cyan
Get-ChildItem $env:USERPROFILE -Recurse -Depth 3 -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*claude-mcp*" -or $_.Extension -eq ".sock" } |
    Select-Object FullName, LastWriteTime

Write-Host "`n[5] Windows Named Pipes" -ForegroundColor Cyan
try {
    [System.IO.Directory]::GetFiles('\\\\.\\.\\pipe\\') |
        Where-Object { $_ -like "*claude*" } |
        ForEach-Object { Write-Host $_ }
} catch { Write-Host "(error reading pipes: $_)" }

Write-Host "`nDone." -ForegroundColor Green
