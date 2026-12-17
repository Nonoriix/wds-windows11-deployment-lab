@echo off
rem ============================================================
rem Capture du disque Windows (C:) dans un fichier WIM, depuis WinPE.
rem A lancer dans l'invite de commandes de l'installeur Windows 11 (lecteur X:).
rem
rem ATTENTION : diskpart-master.txt EFFACE le disque 1.
rem Verifiez avec "list disk" que le disque 1 est bien le disque vide de stockage.
rem ============================================================

echo Disques detectes :
echo list disk | diskpart
echo.
set /p OK=Le disque 1 est-il bien le disque de stockage vide (O/N) ? 
if /i not "%OK%"=="O" goto :fin

diskpart /s "%~dp0diskpart-master.txt"

echo.
echo Verifiez que C: est bien le volume Windows (list vol ci-dessus).
set /p OK2=Lancer la capture de C: vers M:\win11.wim (O/N) ? 
if /i not "%OK2%"=="O" goto :fin

dism /Capture-Image /CaptureDir:C:\ /Name:win11 /ImageFile:M:\win11.wim

:fin
echo Termine.
