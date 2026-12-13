@echo off
chcp 65001 >nul
setlocal EnableExtensions

:: === KONFIGURATION ===
set "REPO_URL=https://github.com/DeadOnKeyboard1/standards.git"
set "SRC_DIR=C:\Users\DeadOnKeyboard\Desktop\Skyrim fixes\_toolchain\address Librarys"
set "TARGET_SUBFOLDER=address Librarys"
set "COMMIT_MSG=Add/Update Address Libraries"
set "TEMP_DIR=%TEMP%\git_upload_standards"

:: === PRUEFUNGEN ===
where git >nul 2>&1
if errorlevel 1 (
    echo [FEHLER] Git wurde nicht gefunden. Bitte Git fuer Windows installieren.
    pause
    exit /b 1
)

if not exist "%SRC_DIR%" (
    echo [FEHLER] Quellordner nicht gefunden:
    echo %SRC_DIR%
    pause
    exit /b 1
)

if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"

echo [1/4] Klone Repository...
git clone "%REPO_URL%" "%TEMP_DIR%"
if errorlevel 1 (
    echo [FEHLER] Klonen fehlgeschlagen. URL oder GitHub-Login pruefen.
    pause
    exit /b 1
)

echo [2/4] Kopiere Dateien...
if "%TARGET_SUBFOLDER%"=="" (
    robocopy "%SRC_DIR%" "%TEMP_DIR%" /E /XD .git /NFL /NDL /NJH /NJS
) else (
    robocopy "%SRC_DIR%" "%TEMP_DIR%\%TARGET_SUBFOLDER%" /MIR /XD .git /NFL /NDL /NJH /NJS
)
if errorlevel 8 (
    echo [FEHLER] Kopieren mit Robocopy fehlgeschlagen.
    goto :cleanup_error
)

echo [3/4] Erstelle Commit...
pushd "%TEMP_DIR%"

:: Falls das Repo noch komplett leer ist, Branch auf main setzen
git rev-parse --verify HEAD >nul 2>&1
if errorlevel 1 (
    git checkout -B main >nul 2>&1
)

git add -A

:: Pruefen, ob es ueberhaupt Aenderungen gibt
git diff --cached --quiet
if not errorlevel 1 (
    echo [INFO] Keine neuen Aenderungen zum Hochladen gefunden.
    popd
    goto :cleanup_ok
)

git commit -m "%COMMIT_MSG%"
if errorlevel 1 (
    echo [FEHLER] Commit fehlgeschlagen. Sind git user.name und user.email gesetzt?
    popd
    goto :cleanup_error
)

echo [4/4] Lade auf GitHub hoch...
git push -u origin HEAD
if errorlevel 1 (
    echo [FEHLER] Push fehlgeschlagen.
    popd
    goto :cleanup_error
)

popd

:cleanup_ok
if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"
echo.
echo [FERTIG] Alle Dateien wurden erfolgreich hochgeladen.
pause
exit /b 0

:cleanup_error
if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"
echo.
pause
exit /b 1
