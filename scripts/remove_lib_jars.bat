@echo off
REM Script to move jars from WebContent/WEB-INF/lib to WebContent/WEB-INF/lib_backup
REM Run this from the project root by double-clicking or from cmd in project root: scripts\remove_lib_jars.bat

setlocal
REM Resolve script dir
set SCRIPT_DIR=%~dp0
REM Project root assumed to be parent of scripts folder
set PROJECT_ROOT=%SCRIPT_DIR%..
set LIB_DIR=%PROJECT_ROOT%WebContent\WEB-INF\lib
set BACKUP_DIR=%PROJECT_ROOT%WebContent\WEB-INF\lib_backup

if not exist "%BACKUP_DIR%" (
    mkdir "%BACKUP_DIR%"
)

echo Moving JARs from "%LIB_DIR%" to "%BACKUP_DIR%" ...
move "%LIB_DIR%\*.jar" "%BACKUP_DIR%\" || (
    echo No jars moved or an error occurred.
)

echo Done.
endlocal
