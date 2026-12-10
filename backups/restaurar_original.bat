
@echo off
chcp 65001 >nul
title ANAVRIN - Restauracao Completa

cd /d "%~dp0.."

set "RAIZ=%CD%"
set "BACKUP_RAIZ=%~dp0"

echo.
echo ==========================================
echo       ANAVRIN - RESTAURACAO
echo ==========================================
echo.

set /p "BACKUP_DIR=Informe o caminho completo da pasta do backup: "

if not exist "%BACKUP_DIR%\banco\anavrin.dump" (
    echo.
    echo ERRO: Arquivo anavrin.dump nao encontrado!
    pause
    exit /b 1
)

if not exist "%BACKUP_DIR%\arquivos\fotos_exclusivas" (
    echo ERRO: Pasta de fotos exclusivas nao encontrada!
    pause
    exit /b 1
)

if not exist "%BACKUP_DIR%\arquivos\terapeutas" (
    echo ERRO: Pasta de terapeutas nao encontrada!
    pause
    exit /b 1
)

echo.
echo Backup selecionado:
echo %BACKUP_DIR%
echo.
echo ATENCAO: O banco atual sera substituido.
echo Uma copia de seguranca sera criada antes.
echo.

set /p "CONFIRMA=Deseja continuar? (S/N): "

if /i not "%CONFIRMA%"=="S" (
    echo Restauracao cancelada.
    pause
    exit /b 0
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmmss"') do set "DATA=%%i"

set "SEGURANCA=%BACKUP_RAIZ%seguranca_antes_restauracao_%DATA%"

mkdir "%SEGURANCA%\banco" 2>nul
mkdir "%SEGURANCA%\arquivos\fotos_exclusivas" 2>nul
mkdir "%SEGURANCA%\arquivos\terapeutas" 2>nul

echo.
echo [1/5] Parando o site...

docker compose stop web

if errorlevel 1 (
    echo ERRO ao parar o site.
    pause
    exit /b 1
)

echo.
echo [2/5] Salvando banco atual...

docker compose exec -T db pg_dump -U anavrin -d anavrin -F c > "%SEGURANCA%\banco\anavrin.dump"

if errorlevel 1 (
    echo ERRO ao salvar banco atual.
    docker compose start web
    pause
    exit /b 1
)

for %%F in ("%SEGURANCA%\banco\anavrin.dump") do (
    if %%~zF LEQ 0 (
        echo ERRO: Backup de seguranca vazio.
        docker compose start web
        pause
        exit /b 1
    )
)

echo.
echo [3/5] Salvando fotografias atuais...

robocopy "%RAIZ%\app\fotos_exclusivas" "%SEGURANCA%\arquivos\fotos_exclusivas" /E /R:2 /W:2

if errorlevel 8 (
    echo ERRO ao salvar fotos exclusivas.
    docker compose start web
    pause
    exit /b 1
)

robocopy "%RAIZ%\app\static\img\terapeutas\cadastradas" "%SEGURANCA%\arquivos\terapeutas" /E /R:2 /W:2

if errorlevel 8 (
    echo ERRO ao salvar fotos dos terapeutas.
    docker compose start web
    pause
    exit /b 1
)

echo.
echo [4/5] Restaurando banco PostgreSQL...

docker compose exec -T db pg_restore -U anavrin -d anavrin --clean --if-exists --no-owner --no-privileges --exit-on-error < "%BACKUP_DIR%\banco\anavrin.dump"

if errorlevel 1 (
    echo.
    echo ERRO durante a restauracao do banco!
    echo A copia de seguranca esta em:
    echo %SEGURANCA%
    docker compose start web
    pause
    exit /b 1
)

echo.
echo [5/5] Restaurando fotografias...

robocopy "%BACKUP_DIR%\arquivos\fotos_exclusivas" "%RAIZ%\app\fotos_exclusivas" /E /R:2 /W:2

if errorlevel 8 (
    echo ERRO ao restaurar fotos exclusivas.
    docker compose start web
    pause
    exit /b 1
)

robocopy "%BACKUP_DIR%\arquivos\terapeutas" "%RAIZ%\app\static\img\terapeutas\cadastradas" /E /R:2 /W:2

if errorlevel 8 (
    echo ERRO ao restaurar fotos dos terapeutas.
    docker compose start web
    pause
    exit /b 1
)

echo.
echo Iniciando o site...

docker compose start web

echo.
echo ==========================================
echo       RESTAURACAO CONCLUIDA!
echo ==========================================
echo.
echo Backup utilizado:
echo %BACKUP_DIR%
echo.
echo Copia de seguranca anterior:
echo %SEGURANCA%
echo.

pause
