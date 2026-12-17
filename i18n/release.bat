@echo off
rem Compile i18n\fr.ts en i18n\fr.qm
rem lrelease doit être installé
rem Pour une installation sur windows (avec powershell):
rem   & "C:\Program Files\QGIS 4.4.0\apps\Python312\python.exe" -m venv "$env:USERPROFILE\qt-tools"
rem   & "$env:USERPROFILE\qt-tools\Scripts\python.exe" -m pip install pyside6-essentials
setlocal

set "TS_FILE=%~dp0fr.ts"
set "QM_FILE=%~dp0fr.qm"

if not defined LRELEASE (
    if exist "%USERPROFILE%\qt-tools\Lib\site-packages\PySide6\lrelease.exe" (
        set "LRELEASE=%USERPROFILE%\qt-tools\Lib\site-packages\PySide6\lrelease.exe"
    ) else (
        where lrelease >nul 2>&1 && set "LRELEASE=lrelease"
    )
)

if not defined LRELEASE (
    echo lrelease introuvable. Voir les instructions d'installation en tete de ce fichier,
    echo ou utiliser Qt Linguist : Fichier ^> Publier.
    exit /b 1
)

"%LRELEASE%" "%TS_FILE%" -qm "%QM_FILE%"
if errorlevel 1 (
    echo Echec de lrelease.
    exit /b 1
)

echo.
echo fr.qm genere. Redemarrer QGIS ou recharger le plugin, puis committer fr.ts et fr.qm.
endlocal
