@echo off
rem ===========================================================================
rem  package.bat - construit le zip d'installation du plugin PAG Luxembourg
rem
rem  Usage    : double-clic, ou .\package.bat depuis ce dossier
rem  Resultat : dist\PagLuxembourg-<version>.zip, version lue dans metadata.txt
rem             Un zip existant de la meme version est remplace.
rem  Detail   : README.md, section Compilation
rem ===========================================================================
setlocal


rem ===========================================================================
rem  Paramètres (seule partie a modifier)
rem ===========================================================================

rem Dossier du plugin : celui qui contient ce script
for %%d in ("%~dp0.") do set "SOURCE=%%~fd"

rem Nom du dossier racine dans le zip, et debut du nom du zip.
rem Sans point : Python ne pourrait pas importer le plugin.
set "NOM_PLUGIN=PagLuxembourg"

rem Dossier ou le zip est cree (exclu du zip)
set "SORTIE=%SOURCE%\dist"

rem Dossiers exclus du zip, un par ligne :
rem   nom seul            : exclu partout dans le plugin
rem   "%SOURCE%\chemin"   : exclu a cet endroit seulement
set DOSSIERS_EXCLUS=.git .vs .vscode __pycache__
set DOSSIERS_EXCLUS=%DOSSIERS_EXCLUS% "%SOURCE%\.settings"
set DOSSIERS_EXCLUS=%DOSSIERS_EXCLUS% "%SOURCE%\admin"
set DOSSIERS_EXCLUS=%DOSSIERS_EXCLUS% "%SOURCE%\help\source"
set DOSSIERS_EXCLUS=%DOSSIERS_EXCLUS% "%SORTIE%"

rem Fichiers exclus du zip, meme principe
set FICHIERS_EXCLUS=*.pyc
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\.gitignore"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\.gitattributes"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\.project"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\.pydevproject"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\pylintrc"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\package.bat"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\help\make.bat"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\help\Makefile"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\i18n\release.bat"
set FICHIERS_EXCLUS=%FICHIERS_EXCLUS% "%SOURCE%\i18n\update.bat"


rem ===========================================================================
rem  TRAITEMENT
rem ===========================================================================
set "CODE_RETOUR=1"
set "TEMPORAIRE=%TEMP%\pag_package_%RANDOM%%RANDOM%"
set "COPIE=%TEMPORAIRE%\%NOM_PLUGIN%"
rem tar de Windows appele explicitement : un tar GNU (Git, MSYS) ne sait pas faire de zip
set "TAR=%SystemRoot%\System32\tar.exe"

rem --- 1. Lecture de la version dans metadata.txt ----------------------------
set "VERSION="
for /f "tokens=2 delims==" %%v in ('findstr /b /c:"version=" "%SOURCE%\metadata.txt"') do set "VERSION=%%v"
if not defined VERSION (
    echo ERREUR : version= introuvable dans metadata.txt.
    goto :fin
)
set "ZIP=%SORTIE%\%NOM_PLUGIN%-%VERSION%.zip"

rem --- 2. Copie du plugin dans un dossier temporaire, sans les exclusions ----
rem  /R:1 /W:1               : un fichier verrouille fait echouer la copie au lieu de la bloquer
rem  /NFL /NDL /NJH /NJS /NP : n'affiche que les erreurs
echo Copie des fichiers du plugin (version %VERSION%)...
robocopy "%SOURCE%" "%COPIE%" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP /XD %DOSSIERS_EXCLUS% /XF %FICHIERS_EXCLUS%
if errorlevel 8 (
    echo ERREUR : echec de la copie des fichiers, voir le message ci-dessus.
    goto :fin
)

rem Nombre de fichiers copies, affiche a la fin
for /f %%n in ('dir /s /b /a-d "%COPIE%" ^| find /c /v ""') do set "NOMBRE=%%n"

rem --- 3. Creation du zip -----------------------------------------------------
"%TAR%" -a -c -f "%TEMPORAIRE%\plugin.zip" -C "%TEMPORAIRE%" "%NOM_PLUGIN%"
if errorlevel 1 (
    echo ERREUR : echec de la creation du zip.
    goto :fin
)

rem --- 4. Remplacement du zip de la meme version dans le dossier de sortie ---
if not exist "%SORTIE%\" mkdir "%SORTIE%"
move /y "%TEMPORAIRE%\plugin.zip" "%ZIP%" >nul
if errorlevel 1 (
    echo ERREUR : impossible d'ecrire "%ZIP%", fichier ouvert ailleurs ?
    goto :fin
)
echo Zip pret : "%ZIP%" (%NOMBRE% fichiers)
set "CODE_RETOUR=0"


:fin
rem --- Suppression du dossier temporaire, puis pause pour lire le resultat ---
if exist "%TEMPORAIRE%\" rd /s /q "%TEMPORAIRE%"
pause
exit /b %CODE_RETOUR%
