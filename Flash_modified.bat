@echo off
setlocal enabledelayedexpansion

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This script requires administrator privileges.
    echo Please right-click and select "Run as administrator"
    pause
    exit /b 1
)

echo ========================================
echo Starting Firmware Update Script
echo ========================================
echo Running with administrator privileges...
echo.
timeout /t 2 /nobreak >nul

echo [1/6] Terminating conflicting processes...
taskkill /im CPUZ.exe /t /f>NUL 2>NUL
taskkill /im CPUZ_x64.exe /t /f>NUL 2>NUL
taskkill /im GPU-Z.exe /t /f>NUL 2>NUL
taskkill /im GCC.exe /t /f>NUL 2>NUL
taskkill /im aida64.exe /t /f>NUL 2>NUL
taskkill /im HWiNFO64.exe /t /f>NUL 2>NUL
taskkill /im ComputerZ_CN.exe /t /f>NUL 2>NUL
taskkill /im ComputerZService.exe /t /f>NUL 2>NUL
taskkill /im ComputerZTray.exe /t /f>NUL 2>NUL
echo    - Processes terminated successfully
echo.

echo [2/6] Displaying safety warnings...
powershell -Command "Write-Host '**WARNING: Risk of Motherboard Failure**' -ForegroundColor Red"                                          
echo.
powershell -Command "Write-Host 'Improper firmware updates can damage your motherboard, requiring technical service. Follow update guidelines carefully.' -ForegroundColor Red"
echo.
powershell -Command "Write-Host '* Close all background applications before starting.' -ForegroundColor Red"                   
powershell -Command "Write-Host '* Do not launch any applications during the update process.' -ForegroundColor Red"                                 
powershell -Command "Write-Host '* Do not interrupt the update process.' -ForegroundColor Red"                                                     
echo.
powershell -Command "Write-Host '**Failure to follow these steps may void your warranty and damage your motherboard.**' -ForegroundColor Red"   
echo.                                                                                                 
echo Press any key to continue with the firmware update...
pause >nul

echo.
echo [3/6] Changing to script directory...
pushd "%~dp0"
if !errorlevel! neq 0 (
    echo ERROR: Failed to change directory
    echo Current directory: %CD%
    pause
    exit /b 1
)
echo    - Directory changed to: %CD%
echo.

echo [4/6] Checking for required files...
if not exist "ITERHPGen.exe" (
    echo ERROR: ITERHPGen.exe not found in current directory!
    echo Please ensure all required files are in the same folder as this script.
    pause
    exit /b 1
)
if not exist "devcon.exe" (
    echo ERROR: devcon.exe not found in current directory!
    echo Please ensure all required files are in the same folder as this script.
    pause
    exit /b 1
)
echo    - Required files found
echo.

echo [5/6] Checking I2C resource status...
ITERHPGen.exe 0x48 1 T
set RESULT=%ERRORLEVEL%
echo    - I2C check returned: %RESULT%

if %RESULT%==1 goto i2c_conflict
if %RESULT%==0 goto continue_update

echo    - Unexpected result from I2C check: %RESULT%
pause
exit /b 1

:continue_update
echo    - I2C resource check passed
echo.

echo [6/6] Executing firmware operations...
echo    - Executing: ITERHPGen.exe 0x48 0 E
ITERHPGen.exe 0x48 0 E
if !errorlevel! neq 0 (
    echo WARNING: Command returned error code !errorlevel!
)

echo    - Executing: ITERHPGen.exe 0x5B 1 FW W
ITERHPGen.exe 0x5B 1 FW W
set /a Fcount=%ERRORLEVEL%
echo    - Command result: %Fcount%

if %Fcount%==2 (
    echo    - Dual chip configuration detected
    echo    - Executing: ITERHPGen.exe 0x64 0 E
    ITERHPGen.exe 0x64 0 E
    echo    - Executing: ITERHPGen.exe 0x5B 1 FW W
    ITERHPGen.exe 0x5B 1 FW W
) else (
    echo    - Single chip configuration detected
)

timeout /t 1 /nobreak >nul

echo.
echo Reading firmware versions...
if %Fcount%==2 (
    echo.
    echo    5701 version:
    ITERHPGen.exe 0x48 0 V
    echo.
    echo    5702 version:
    ITERHPGen.exe 0x64 0 V
) else (
    echo.
    echo    5701 version:
    ITERHPGen.exe 0x48 0 V
)
echo.

echo [FINAL] Refreshing USB devices...
echo    - Removing USB device...
devcon.exe remove "USB\VID_048D&PID_5702"
echo    - Rescanning devices...
devcon.exe rescan
echo.
powershell -Command "Write-Host 'Firmware update process completed successfully!' -ForegroundColor Green"
goto script_end

:i2c_conflict
echo    - I2C resource conflict detected!
echo.
powershell -Command "Write-Host '**WARNING: I2C Resource Conflict Detected**' -ForegroundColor Red"
echo.
powershell -Command "Write-Host 'To avoid potential hardware damage or data corruption, please ensure that no software is currently accessing hardware read/write functions.' -ForegroundColor Red"
echo.
echo Please close any hardware monitoring software and try again.
goto script_end

:script_end
echo.
echo ========================================
echo Script Execution Complete
echo ========================================
echo.
echo Press any key to exit...
pause >nul