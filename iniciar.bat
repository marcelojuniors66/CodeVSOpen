@echo off
setlocal
cd /d "%~dp0"
title VSRustium para Windows com Claude Code
set "APPDIR=%~dp0dist\VSRustium-win32-x64"
if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "APPDIR=%~dp0dist\VSRustium-win32-arm64"
if /i "%~1"=="recompilar" goto build
if exist "%APPDIR%\vsrustium.exe" goto run

:build
echo.
echo Primeira execucao: instalando ferramentas e compilando o VSRustium.
echo Leva de 40 a 90 minutos e precisa de uns 25 GB livres. Nas proximas vezes abre direto.
echo.
call :paths
where winget >nul 2>&1
if errorlevel 1 goto nowinget
call :need git Git.Git
call :need rustup Rustlang.Rustup
call :need node OpenJS.NodeJS.LTS
call :need jq jqlang.jq
call :need py Python.Python.3.12
call :vstools
call :bun
call :claudecli
call :paths
set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%GITBASH%" goto nobash
"%GITBASH%" windows/compilar.sh
if errorlevel 1 goto buildfail
if not exist "%APPDIR%\vsrustium.exe" goto buildfail

:run
echo Abrindo o VSRustium...
start "" "%APPDIR%\vsrustium.exe"
exit /b 0

:paths
set "PATH=%USERPROFILE%\.bun\bin;%USERPROFILE%\.cargo\bin;%ProgramFiles%\Git\cmd;%ProgramFiles%\nodejs;%LOCALAPPDATA%\Microsoft\WinGet\Links;%LOCALAPPDATA%\Programs\Python\Python312;%USERPROFILE%\.local\bin;%PATH%"
goto :eof

:need
where %1 >nul 2>&1
if not errorlevel 1 goto :eof
echo Instalando %2 ...
winget install -e --id %2 --accept-source-agreements --accept-package-agreements --silent
goto :eof

:vstools
set "VSW=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSW%" goto vsinstall
"%VSW%" -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.Runtimes.x86.x64.Spectre -property installationPath | findstr /r "." >nul
if not errorlevel 1 goto :eof
set "VSPATH="
"%VSW%" -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath > "%TEMP%\vsr-vspath.txt"
set /p VSPATH=<"%TEMP%\vsr-vspath.txt"
if not defined VSPATH goto vsinstall
echo Adicionando as bibliotecas Spectre do C++ que o VS Code exige...
"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\setup.exe" modify --installPath "%VSPATH%" --add Microsoft.VisualStudio.Component.VC.Runtimes.x86.x64.Spectre --passive --norestart
goto :eof
:vsinstall
echo Instalando Visual Studio Build Tools com C++. Demora uns 15 minutos...
winget install -e --id Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Runtimes.x86.x64.Spectre --includeRecommended" --accept-source-agreements --accept-package-agreements
goto :eof

:bun
set "BUNV="
if not exist "%USERPROFILE%\.bun\bin\bun.exe" goto buninstall
"%USERPROFILE%\.bun\bin\bun.exe" --version > "%TEMP%\vsr-bunv.txt" 2>nul
set /p BUNV=<"%TEMP%\vsr-bunv.txt"
if "%BUNV%"=="1.4.5" goto :eof
:buninstall
echo Instalando Bun 1.4.5 ...
powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create((irm https://bun.sh/install.ps1))) -Version 1.4.5"
goto :eof

:claudecli
where claude >nul 2>&1
if not errorlevel 1 goto :eof
echo Instalando o Claude Code de terminal ...
winget install -e --id Anthropic.ClaudeCode --accept-source-agreements --accept-package-agreements --silent
goto :eof

:nowinget
echo O winget nao foi encontrado. Instale o App Installer pela Microsoft Store e rode de novo.
pause
exit /b 1

:nobash
echo O Git Bash nao foi encontrado em %ProgramFiles%\Git. Feche esta janela, abra de novo e rode o iniciar.bat.
pause
exit /b 1

:buildfail
echo.
echo A compilacao falhou. Veja a ultima mensagem de erro acima.
echo Se acabou de instalar alguma ferramenta, feche a janela e rode o iniciar.bat de novo.
echo Para recompilar do zero: iniciar.bat recompilar
pause
exit /b 1
