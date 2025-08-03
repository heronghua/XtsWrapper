if "%DEBUG%"=="" @echo off
setlocal enabledelayedexpansion

set "JAVA_HOME=C:\Program Files\Java\jdk1.8.0_181"
set "SRC_DIR=src"
set "OUT_DIR=out"
set "LIB_DIR=libs"
set "JAR_NAME=VtsGpuTests.jar"

REM ===== clear cache =====
echo clear cache
if exist "%OUT_DIR%" rmdir /s /q "%OUT_DIR%"
mkdir "%OUT_DIR%"

REM ===== collecting source file =====
echo collecting source file
set "JAVA_FILES="
for /r "%SRC_DIR%" %%f in (*.java) do (
    set "JAVA_FILES=!JAVA_FILES! "%%f""
)

if "!JAVA_FILES!"=="" (
    echo ERROR: Can not find any java source file under directory %SRC_DIR%
    exit /b 1
)

REM ===== compile source file =====
echo compiling source file...
"%JAVA_HOME%\bin\javac" -d "%OUT_DIR%" -cp "%LIB_DIR%\*" !JAVA_FILES!

if errorlevel 1 (
    echo compile fail!
    exit /b 1
)

REM ===== copy resource files =====
echo copying resource files...
if exist "%SRC_DIR%\main\resources" (
    xcopy /s /y "%SRC_DIR%\main\resources" "%OUT_DIR%" >nul
)

REM ===== creating manifest file =====
echo creating manifest file...
(
    echo Main-Class: %MAIN_CLASS%
    echo Class-Path: . !LIB_DIR!\*
    echo Implementation-Title: XtsWrapper
    echo Implementation-Version: 1.0.0
    echo Created-By: Manual Build
) > "%OUT_DIR%\MANIFEST.MF"

REM ===== pack jar file =====
echo pack jar file...
"%JAVA_HOME%\bin\jar" cfm "%JAR_NAME%" "%OUT_DIR%\MANIFEST.MF" -C "%OUT_DIR%" .

REM ===== copying dependence libs =====
if exist "%LIB_DIR%" (
    echo copying dependence libs...
    if not exist dist mkdir dist
    copy "%JAR_NAME%" dist >nul
    xcopy /y "%LIB_DIR%\*" dist >nul
)

echo ====================================
echo build success!
echo generated JAR: %JAR_NAME%
echo run command: java -jar dist\%JAR_NAME%
echo ====================================

endlocal
