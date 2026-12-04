@echo off
setlocal EnableExtensions
REM Qwen3.8 27B + DFlash2 draft on one 24 GB GPU (llama.cpp b12931).
REM Settings come from config.bat written by install.ps1.

cd /d "%~dp0"
if not exist "%~dp0config.bat" (
  echo ERROR: config.bat not found. Run install.ps1 first.
  pause
  exit /b 1
)
call "%~dp0config.bat"
set "HOST=127.0.0.1"
set "KV=q4_0"

for %%F in ("%LLAMA_BIN%\llama-server.exe" "%TARGET_MODEL%" "%DRAFT_MODEL%") do (
  if not exist %%F (
    echo ERROR: missing %%F
    pause
    exit /b 1
  )
)

echo Stopping other llama-server processes so only one large model uses the GPU...
taskkill /IM llama-server.exe /F >nul 2>nul
timeout /t 3 /nobreak >nul

echo.
echo Starting Qwen3.8 27B + DFlash2
echo   API:     http://%HOST%:%PORT%/v1   model: %ALIAS%
echo   Model:   %TARGET_MODEL%
echo   Draft:   %DRAFT_MODEL%
echo   Context: %CTX% tokens, KV %KV%
echo Keep this window open. Ctrl+C to stop.
echo.

start "" /min powershell.exe -NoLogo -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0trim-ram.ps1" -Port %PORT%

"%LLAMA_BIN%\llama-server.exe" ^
  -m "%TARGET_MODEL%" ^
  -c %CTX% ^
  -b 2048 ^
  -ub 1024 ^
  -ngl 99 ^
  -fa on ^
  -ctk %KV% ^
  -ctv %KV% ^
  --spec-type draft-dflash2 ^
  -md "%DRAFT_MODEL%" ^
  -ngld 99 ^
  --spec-draft-n-max 7 ^
  --temp 1.0 ^
  --top-p 0.95 ^
  --top-k 20 ^
  --min-p 0.0 ^
  --presence-penalty 0.0 ^
  --repeat-penalty 1.0 ^
  --jinja ^
  --host %HOST% ^
  --port %PORT% ^
  -np 1 ^
  -t 4 ^
  -tb 4 ^
  --cache-ram 512 ^
  -a %ALIAS% ^
  --metrics

echo.
echo llama-server exited with code %ERRORLEVEL%.
pause
