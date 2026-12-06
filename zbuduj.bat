@echo off
setlocal
set "GIT_BASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%GIT_BASH%" (
    for /f "delims=" %%I in ('where git.exe 2^>nul') do (
        if exist "%%~dpI..\bin\bash.exe" set "GIT_BASH=%%~dpI..\bin\bash.exe"
    )
)
if not exist "%GIT_BASH%" (
    echo Nie znaleziono Git Bash. Zainstaluj Git for Windows.
    exit /b 1
)

pushd "%~dp0" || exit /b 1
"%GIT_BASH%" ./build.sh
set "BUILD_RESULT=%ERRORLEVEL%"
popd
exit /b %BUILD_RESULT%
