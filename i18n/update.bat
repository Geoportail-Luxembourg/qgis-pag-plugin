@echo off
rem Met a jour i18n\fr.ts a partir des sources du plugin (.py et .ui) avec pylupdate6.
rem Lancer avec update.bat            (QGIS 4.4.0 par defaut)
setlocal

if not defined QGIS_ROOT set "QGIS_ROOT=C:\Program Files\QGIS 4.4.0"
set "PLUGIN_DIR=%~dp0.."
set "TS_FILE=%~dp0fr.ts"

if not exist "%QGIS_ROOT%\bin\python-qgis.bat" (
    echo QGIS introuvable : "%QGIS_ROOT%". Definir QGIS_ROOT.
    exit /b 1
)

rem module Python pylupdate6
call "%QGIS_ROOT%\bin\python-qgis.bat" -m PyQt6.lupdate.pylupdate ^
    --exclude "dist" ^
    --exclude "resources.py" ^
    --ts "%TS_FILE%" ^
    "%PLUGIN_DIR%"
if errorlevel 1 (
    echo Echec de pylupdate6.
    exit /b 1
)

echo.
echo fr.ts mis a jour. Traduire les nouvelles chaines dans Qt Linguist, puis lancer release.bat.
endlocal
