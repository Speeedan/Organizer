@echo off
title Cloud Folder Organizer
chcp 65001 >nul
setlocal EnableExtensions

:: ===================================================
:: USER CONFIGURATION
:: ===================================================
set "KEY_FILENAME=Key-paid.key"
set "DROPBOX_KEEP_FOLDER=School"

set "PIC_EXTS=.jpg .jpeg .png .gif .bmp .tiff .webp .ico .svg"
set "MUS_EXTS=.mp3 .wav .wma .flac .aac .m4a .ogg"
set "DOC_EXTS=.pdf .doc .docx .xls .xlsx .ppt .pptx .txt .py .js .html .css .cpp .cs .json .xml .php .sh .bat"
:: ===================================================

set "KEY_FILE=%~dp0%KEY_FILENAME%"
echo Checking for key file in batch folder: "%KEY_FILE%"

if not exist "%KEY_FILE%" (
    echo.
    echo ERROR: %KEY_FILENAME% was not found beside organizer.bat.
    echo Place %KEY_FILENAME% in "%~dp0" and run again.
    echo.
    echo Files currently beside organizer.bat:
    dir /a /b "%~dp0"
    pause
    exit /b 1
)

echo Key verified at: "%KEY_FILE%"
echo ===================================================
echo   Detecting OneDrive and Dropbox Folders...
echo ===================================================

set "ONEDRIVE_ROOT="
if defined OneDrive set "ONEDRIVE_ROOT=%OneDrive%"
if not defined ONEDRIVE_ROOT if defined OneDriveConsumer set "ONEDRIVE_ROOT=%OneDriveConsumer%"
if not defined ONEDRIVE_ROOT if defined OneDriveCommercial set "ONEDRIVE_ROOT=%OneDriveCommercial%"

if defined ONEDRIVE_ROOT (
    set "DOCS_DIR=%ONEDRIVE_ROOT%\Documents"
    set "PICS_DIR=%ONEDRIVE_ROOT%\Pictures"
    set "MUS_DIR=%ONEDRIVE_ROOT%\Music"
) else (
    set "DOCS_DIR=%USERPROFILE%\Documents"
    set "PICS_DIR=%USERPROFILE%\Pictures"
    set "MUS_DIR=%USERPROFILE%\Music"
)

set "DROPBOX_DIR="
if defined Dropbox set "DROPBOX_DIR=%Dropbox%"
if not defined DROPBOX_DIR if exist "%USERPROFILE%\Dropbox" set "DROPBOX_DIR=%USERPROFILE%\Dropbox"

if defined ONEDRIVE_ROOT (echo OneDrive root:       %ONEDRIVE_ROOT%) else (echo OneDrive root:       [Using Local User Folders])
echo Documents:            %DOCS_DIR%
echo Pictures:             %PICS_DIR%
echo Music:                %MUS_DIR%
if defined DROPBOX_DIR (echo Dropbox Folder:     %DROPBOX_DIR%) else (echo Dropbox Folder:     [NOT FOUND])
echo ===================================================
echo.

:: --- 1. Scan Pictures ---
if exist "%PICS_DIR%\" (
    echo [Checking] Pictures...
    for /r "%PICS_DIR%" %%F in (*) do (
        if /I not "%%~nxF"=="desktop.ini" if not "%%~xF"=="" (
            set "EXT=%%~xF"
            set "FILE_PATH=%%~fF"
            call :CheckExtension "%PIC_EXTS%" "Pictures"
        )
    )
)

:: --- 2. Scan Music ---
if exist "%MUS_DIR%\" (
    echo [Checking] Music...
    for /r "%MUS_DIR%" %%F in (*) do (
        if /I not "%%~nxF"=="desktop.ini" if not "%%~xF"=="" (
            set "EXT=%%~xF"
            set "FILE_PATH=%%~fF"
            call :CheckExtension "%MUS_EXTS%" "Music"
        )
    )
)

:: --- 3. Scan Documents ---
if exist "%DOCS_DIR%\" (
    echo [Checking] Documents...
    for /r "%DOCS_DIR%" %%F in (*) do (
        if /I not "%%~nxF"=="desktop.ini" if not "%%~xF"=="" (
            set "EXT=%%~xF"
            set "FILE_PATH=%%~fF"
            call :CheckExtension "%DOC_EXTS%" "Documents"
        )
    )
)

:: --- 4. Scan Dropbox outside excluded folder ---
if defined DROPBOX_DIR if exist "%DROPBOX_DIR%\" (
    echo [Checking] Dropbox for .pdf and .docx outside "%DROPBOX_KEEP_FOLDER%"...
    for /r "%DROPBOX_DIR%" %%F in (*.pdf *.docx) do (
        set "DIR_PATH=%%~dpF"
        set "FILE_PATH=%%~fF"
        call :CheckDropboxPath
    )
)

echo.
echo ===================================================
echo   Inspection completed successfully!
echo ===================================================
pause
exit /b

:: ===================================================
:: SUBROUTINES
:: ===================================================

:CheckExtension
setlocal EnableDelayedExpansion
set "ALLOWED_LIST=%~1"
set "IS_ALLOWED="

for %%E in (!ALLOWED_LIST!) do (
    if /I "%%E"=="!EXT!" set "IS_ALLOWED=1"
)

if not defined IS_ALLOWED (
    endlocal
    call :PromptAction "%~2"
    exit /b
)
endlocal
exit /b

:CheckDropboxPath
setlocal EnableDelayedExpansion
call set "TEST_PATH=%%DIR_PATH:\%DROPBOX_KEEP_FOLDER%\=%%"
if /I "!TEST_PATH!"=="!DIR_PATH!" (
    endlocal
    call :PromptAction "Dropbox outside %DROPBOX_KEEP_FOLDER%"
    exit /b
)
endlocal
exit /b

:PromptAction
setlocal EnableDelayedExpansion
echo.
echo ---------------------------------------------------
echo Found an unexpected file in [%~1]:
echo Full Path: !FILE_PATH!
echo ---------------------------------------------------
choice /C DMS /N /M "[D]elete permanently, [M]ove, [S]kip: "

if errorlevel 3 (
    echo [Skipped] No changes made to the file.
    endlocal
    exit /b
)

if errorlevel 2 (
    set "CHOSEN_FOLDER="
    set /p "CHOSEN_FOLDER=Destination folder: "
    if defined CHOSEN_FOLDER (
        set "CHOSEN_FOLDER=!CHOSEN_FOLDER:"=!"
        if not exist "!CHOSEN_FOLDER!\" mkdir "!CHOSEN_FOLDER!" >nul 2>&1
        move /Y "!FILE_PATH!" "!CHOSEN_FOLDER!\" >nul
        if errorlevel 1 (
            echo [Error] File was not moved.
        ) else (
            echo [Success] File moved.
        )
    ) else (
        echo [Cancelled] File was not moved.
    )
    endlocal
    exit /b
)

if errorlevel 1 (
    del /F /Q "!FILE_PATH!" >nul 2>&1
    if exist "!FILE_PATH!" (
        echo [Error] File could not be deleted.
    ) else (
        echo [Success] File deleted.
    )
    endlocal
    exit /b
)
endlocal
exit /b
