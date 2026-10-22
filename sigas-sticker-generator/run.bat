@echo off
title SIGAS - Sticker Generator Web Server
cd /d "%~dp0"
echo ========================================================
echo  SIGAS IoT - QR Code & Sticker Generator
echo ========================================================
echo  Menjalankan web generator...
python server.py
if errorlevel 1 (
    echo.
    echo Python tidak terdeteksi, membuka langsung via browser...
    start index.html
)
pause
