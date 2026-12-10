
@echo off
setlocal

cd /d "%~dp0.."

set "RAIZ=%CD%"
set "BACKUP_RAIZ=%~dp0"
set "LOG_DIR=%BACKUP_RAIZ%logs"

if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmmss"') do set "DATA=%%i"

set "DESTINO=%BACKUP_RAIZ%%DATA%"
set "LOG=%LOG_DIR%\backup_%DATA%.log"

mkdir "%DESTINO%\banco" 2>nul
mkdir "%DESTINO%\arquivos\fotos_exclusivas" 2>nul
mkdir "%DESTINO%\arquivos\terapeutas" 2>nul

call :EXECUTAR > "%LOG%" 2>&1
set "RESULTADO=%ERRORLEVEL%"

echo.
if "%RESULTADO%"=="0" (
    echo BACKUP CONCLUIDO COM SUCESSO!
) else (
    echo ERRO NO BACKUP! Consulte o log:
    echo %LOG%
)

echo Backup: %DESTINO%
exit /b %RESULTADO%


:EXECUTAR

echo ========================================
echo ANAVRIN - BACKUP COMPLETO
echo Data: %DATA%
echo ========================================

echo.
echo [1/3] Backup PostgreSQL...

docker compose exec -T db pg_dump -U anavrin -d anavrin -F c > "%DESTINO%\banco\anavrin.dump"

if errorlevel 1 exit /b 1

for %%F in ("%DESTINO%\banco\anavrin.dump") do (
    if %%~zF LEQ 0 exit /b 1
)

echo Banco salvo com sucesso.

echo.
echo [2/3] Copiando fotos exclusivas...

robocopy "%RAIZ%\app\fotos_exclusivas" "%DESTINO%\arquivos\fotos_exclusivas" /E /R:2 /W:2

if errorlevel 8 exit /b 1

echo.
echo [3/3] Copiando fotos dos terapeutas...

robocopy "%RAIZ%\app\static\img\terapeutas\cadastradas" "%DESTINO%\arquivos\terapeutas" /E /R:2 /W:2

if errorlevel 8 exit /b 1

echo.
echo BACKUP FINALIZADO!
exit /b 0
