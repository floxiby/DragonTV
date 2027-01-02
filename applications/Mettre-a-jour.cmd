@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Mettre-a-jour.ps1"
if errorlevel 1 echo Echec. Voir le message ci-dessus.
pause
