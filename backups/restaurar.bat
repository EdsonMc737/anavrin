
@echo off
chcp 65001 >nul
setlocal EnableExtensions

title ANAVRIN - Restauracao Segura

cd /d "%~dp0.."
set "RAIZ=%CD%"
set "BACKUP_RAIZ=%~dp0"

echo.
echo ==========================================
echo       ANAVRIN - RESTAURACAO SEGURA
echo ==========================================
echo.

set /p "BACKUP_DIR=Informe o caminho completo da pasta do backup: "

if not exist "%BACKUP_DIR%\banco\anavrin.dump" (
    echo ERRO: Backup do banco nao encontrado.
    pause
    exit /b 1
)

if not exist "%BACKUP_DIR%\arquivos\fotos_exclusivas" (
    echo ERRO: Pasta de fotos exclusivas nao encontrada.
    pause
    exit /b 1
)

if not exist "%BACKUP_DIR%\arquivos\terapeutas" (
    echo ERRO: Pasta de terapeutas nao encontrada.
    pause
    exit /b 1
)

for %%F in ("%BACKUP_DIR%\banco\anavrin.dump") do (
    if %%~zF LEQ 0 (
        echo ERRO: Arquivo do banco vazio.
        pause
        exit /b 1
    )
)

echo.
echo Validando arquivo PostgreSQL...

docker compose exec -T db pg_restore --list < "%BACKUP_DIR%\banco\anavrin.dump" >nul

if errorlevel 1 (
    echo ERRO: Backup PostgreSQL invalido.
    pause
    exit /b 1
)

echo Backup validado!

echo.
echo ATENCAO: O banco e as fotografias atuais
echo serao substituidos pelo backup escolhido.
echo Uma copia de seguranca sera criada antes.
echo.

set /p "CONFIRMA=Confirma a restauracao? (S/N): "

if /i not "%CONFIRMA%"=="S" (
    echo Restauracao cancelada.
    pause
    exit /b 0
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmmss"') do set "DATA=%%i"

set "SEGURANCA=%BACKUP_RAIZ%seguranca_antes_restauracao_%DATA%"
set "LOG=%SEGURANCA%\restauracao.log"

mkdir "%SEGURANCA%\banco" 2>nul
mkdir "%SEGURANCA%\arquivos\fotos_exclusivas" 2>nul
mkdir "%SEGURANCA%\arquivos\terapeutas" 2>nul

echo Restauracao iniciada em %DATA% > "%LOG%"

echo.
echo [1/6] Verificando PostgreSQL...

docker compose exec -T db pg_isready -U anavrin -d anavrin

if errorlevel 1 goto ERRO_INICIAL

echo.
echo [2/6] Parando o site...

docker compose stop web >> "%LOG%" 2>&1

if errorlevel 1 goto ERRO_INICIAL

echo.
echo [3/6] Criando copia de seguranca do banco...

docker compose exec -T db pg_dump -U anavrin -d anavrin -F c > "%SEGURANCA%\banco\anavrin.dump" 2>> "%LOG%"

if errorlevel 1 goto ERRO_INICIAL

for %%F in ("%SEGURANCA%\banco\anavrin.dump") do (
    if %%~zF LEQ 0 goto ERRO_INICIAL
)

echo.
echo Salvando fotografias atuais...

robocopy "%RAIZ%\app\fotos_exclusivas" "%SEGURANCA%\arquivos\fotos_exclusivas" /E /R:2 /W:2 >> "%LOG%" 2>&1

if errorlevel 8 goto ERRO_INICIAL

robocopy "%RAIZ%\app\static\img\terapeutas\cadastradas" "%SEGURANCA%\arquivos\terapeutas" /E /R:2 /W:2 >> "%LOG%" 2>&1

if errorlevel 8 goto ERRO_INICIAL

echo.
echo [4/6] Restaurando banco PostgreSQL...

docker compose exec -T db pg_restore -U anavrin -d anavrin --clean --if-exists --no-owner --no-privileges --exit-on-error < "%BACKUP_DIR%\banco\anavrin.dump" >> "%LOG%" 2>&1

if errorlevel 1 goto RECUPERAR

echo.
echo [5/6] Restaurando fotografias...

robocopy "%BACKUP_DIR%\arquivos\fotos_exclusivas" "%RAIZ%\app\fotos_exclusivas" /MIR /R:2 /W:2 >> "%LOG%" 2>&1

if errorlevel 8 goto RECUPERAR

robocopy "%BACKUP_DIR%\arquivos\terapeutas" "%RAIZ%\app\static\img\terapeutas\cadastradas" /MIR /R:2 /W:2 >> "%LOG%" 2>&1

if errorlevel 8 goto RECUPERAR

echo.
echo [6/6] Iniciando o site...

docker compose start web >> "%LOG%" 2>&1

if errorlevel 1 goto ERRO_FINAL

docker compose exec -T db pg_isready -U anavrin -d anavrin

if errorlevel 1 goto ERRO_FINAL

echo.
echo ==========================================
echo       RESTAURACAO CONCLUIDA!
echo ==========================================
echo.
echo Backup utilizado:
echo %BACKUP_DIR%
echo.
echo Copia de seguranca:
echo %SEGURANCA%
echo.
echo Log:
echo %LOG%
echo.
pause
exit /b 0


:RECUPERAR
echo.
echo ERRO NA RESTAURACAO!
echo Tentando recuperar o banco e as fotografias anteriores...
echo.

docker compose exec -T db pg_restore -U anavrin -d anavrin --clean --if-exists --no-owner --no-privileges --exit-on-error < "%SEGURANCA%\banco\anavrin.dump" >> "%LOG%" 2>&1

if errorlevel 1 (
    echo FALHA: Nao foi possivel recuperar o banco anterior!
    echo Consulte o log: %LOG%
) else (
    echo Banco anterior recuperado.
)

robocopy "%SEGURANCA%\arquivos\fotos_exclusivas" "%RAIZ%\app\fotos_exclusivas" /MIR /R:2 /W:2 >> "%LOG%" 2>&1

robocopy "%SEGURANCA%\arquivos\terapeutas" "%RAIZ%\app\static\img\terapeutas\cadastradas" /MIR /R:2 /W:2 >> "%LOG%" 2>&1

docker compose start web >> "%LOG%" 2>&1

echo.
echo ATENCAO: Restauracao interrompida.
echo Verifique o banco, as fotografias e o log.
echo %LOG%
pause
exit /b 1


:ERRO_INICIAL
echo.
echo ERRO antes da restauracao.
echo O banco original nao foi intencionalmente substituido.
echo Verifique o log: %LOG%
docker compose start web
pause
exit /b 1


:ERRO_FINAL
echo.
echo ATENCAO: Nao foi possivel confirmar a inicializacao do site.
echo Verifique os servicos com:
echo docker compose ps
echo.
echo Consulte o log: %LOG%
pause
exit /b 1
