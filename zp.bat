@echo off
set OUTDIR=C:\Users\jaysm\source\repos\Releases
powershell -ExecutionPolicy Bypass -File "%~dp0ZipProject.ps1" -ProjectDir "." -OutDir "%OUTDIR%" -NamePrefix "SL002"
echo pause
