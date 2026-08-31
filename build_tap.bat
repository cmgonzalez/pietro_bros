@echo off
@setlocal EnableDelayedExpansion

rem Build script for Pietro Bros
rem Uses Makefile for incremental compilation
rem Requires z88dk in C:\prisma\bin\z88dk and MSYS2 tools in C:\prisma\bin\msys64\usr\bin

set STARTTIME=%time%
echo Building Pietro Bros TAP...

set "Z88DK_ROOT=C:\prisma\bin\z88dk"
set "MSYS_ROOT=C:\prisma\bin\msys64"

if not exist "%Z88DK_ROOT%\bin\zcc.exe" (
    echo ERROR: zcc.exe not found in %Z88DK_ROOT%\bin
    exit /b 1
)

set "PATH=%Z88DK_ROOT%\bin;%MSYS_ROOT%\usr\bin;%PATH%"
set "ZCCCFG=%Z88DK_ROOT%\lib\config"

if not exist "out" mkdir out

make
if errorlevel 1 (
    echo ERROR: build failed
    exit /b 1
)

@rem Generate timestamp in YYYYMMDDHHMMSS format
for /f "tokens=2 delims==." %%a in ('wmic os get localdatetime /value') do set TIMESTAMP=%%a
set TIMESTAMP=%TIMESTAMP:~0,14%

set "OUTFILE=out\pietro_release_%TIMESTAMP%.tap"

if exist "bin\pietro_release.tap" (
    move /Y "bin\pietro_release.tap" "%OUTFILE%" >nul
)

@rem REPORT OUTPUT SIZE
echo Output:
for %%F in (%OUTFILE%) do echo   %OUTFILE%  %%~zF bytes

if /I "%~1"=="nolaunch" goto :skip_launch
echo Launching emulator...
start "" "%OUTFILE%"
:skip_launch

set ENDTIME=%time%

@rem Change formatting for the start and end times
for /F "tokens=1-4 delims=:.," %%a in ("%STARTTIME%") do (
 set /A "start=(((%%a*60)+1%%b %% 100)*60+1%%c %% 100)*100+1%%d %% 100"
)

for /F "tokens=1-4 delims=:.," %%a in ("%ENDTIME%") do (
 set /A "end=(((%%a*60)+1%%b %% 100)*60+1%%c %% 100)*100+1%%d %% 100"
)
@rem Calculate the elapsed time by subtracting values
set /A elapsed=end-start

@rem Format the results
set /A hh=elapsed/(60*60*100), rest=elapsed%%(60*60*100), mm=rest/(60*100), rest%%=60*100, ss=rest/100, cc=rest%%100
if %hh% lss 10 set hh=0%hh%
if %mm% lss 10 set mm=0%mm%
if %ss% lss 10 set ss=0%ss%
if %cc% lss 10 set cc=0%cc%

set DURATION=%hh%:%mm%:%ss%,%cc%
echo Done in %DURATION%
