@echo off
chcp 65001 >nul
title eco365 ULTRA - Command Center + Virtual AV + Diagnostics

:: ============================
:: GLOBAL SETTINGS
:: ============================
set LOG=eco365_report.txt
set THREAT_SCORE=0
set LEVEL=UNKNOWN
set TOTAL_RAM=UNKNOWN
set FREE_RAM=UNKNOWN
set C_FREE=UNKNOWN
set C_SIZE=UNKNOWN

:: ============================
:: INITIAL REPORT HEADER
:: ============================
cls
echo.
echo ███████╗ ██████╗  ██████╗ ███████╗ ██████╗ ██████╗ ██████╗ 
echo ██╔════╝██╔═══██╗██╔════╝ ██╔════╝██╔══██╗██╔══██╗██╔══██╗
echo ███████╗██║   ██║██║  ███╗█████╗  ██████╔╝██████╔╝██║  ██║
echo ╚════██║██║   ██║██║   ██║██╔══╝  ██╔══██╗██╔══██╗██║  ██║
echo ███████║╚██████╔╝╚██████╔╝███████╗██║  ██║██║  ██║██████╔╝
echo ╚══════╝ ╚═════╝  ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ 
echo.
echo                  eco365 ULTRA COMMAND CENTER
echo ------------------------------------------------------------------
echo Virtual Antivirus + Full Diagnostics + System Health + Tools Menu
echo This tool is READ-ONLY. It does NOT delete, quarantine, or modify.
echo Report file: %LOG%
echo ------------------------------------------------------------------
echo.

echo eco365 ULTRA System Report > "%LOG%"
echo Generated: %DATE% %TIME% >> "%LOG%"
echo Report File: %LOG% >> "%LOG%"
echo ------------------------------------------------------------ >> "%LOG%"
echo SUMMARY (will be filled after scans) >> "%LOG%"
echo - Threat Score: PENDING >> "%LOG%"
echo - Threat Level: PENDING >> "%LOG%"
echo - Total RAM: PENDING >> "%LOG%"
echo - Free RAM: PENDING >> "%LOG%"
echo - Disk Free (C:): PENDING >> "%LOG%"
echo ------------------------------------------------------------ >> "%LOG%"
echo. >> "%LOG%"

:: ============================
:: MAIN MENU
:: ============================
:MAIN_MENU
cls
echo.
echo ================= eco365 ULTRA - MAIN MENU =================
echo 1. Run Full System Diagnostics
echo 2. Run Virtual Antivirus Scan (eco365 AV)
echo 3. Run System Health Summary
echo 4. Update Summary Section in Report
echo 5. Open Report in Notepad
echo 6. Tools Menu
echo 7. Exit
echo ============================================================
set /p mainchoice=Select an option: 

if "%mainchoice%"=="1" goto DIAGNOSTICS
if "%mainchoice%"=="2" goto VIRTUAL_AV
if "%mainchoice%"=="3" goto HEALTH_SUMMARY
if "%mainchoice%"=="4" goto UPDATE_SUMMARY
if "%mainchoice%"=="5" goto OPEN_REPORT
if "%mainchoice%"=="6" goto TOOLS_MENU
if "%mainchoice%"=="7" goto END

goto MAIN_MENU

:: ============================
:: FULL SYSTEM DIAGNOSTICS
:: ============================
:DIAGNOSTICS
cls
echo [eco365] Running full system diagnostics...
echo. >> "%LOG%"
echo ================= FULL SYSTEM DIAGNOSTICS ================= >> "%LOG%"
echo Timestamp: %DATE% %TIME% >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Collecting system information...
echo === SYSTEM INFORMATION === >> "%LOG%"
systeminfo >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking CPU and memory...
echo === CPU INFO === >> "%LOG%"
wmic cpu get Name,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed >> "%LOG%"
echo. >> "%LOG%"

echo === MEMORY INFO === >> "%LOG%"
wmic memorychip get Capacity,Manufacturer,Speed >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking disk health...
echo === DISK INFO === >> "%LOG%"
wmic diskdrive get Model,Status,Size >> "%LOG%"
echo. >> "%LOG%"

echo === DISK FREE SPACE === >> "%LOG%"
wmic logicaldisk get DeviceID,FreeSpace,Size,VolumeName >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking network configuration...
echo === NETWORK CONFIGURATION === >> "%LOG%"
ipconfig /all >> "%LOG%"
echo. >> "%LOG%"

echo === ROUTING TABLE === >> "%LOG%"
route print >> "%LOG%"
echo. >> "%LOG%"

echo === DNS TEST === >> "%LOG%"
nslookup google.com >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking active connections...
echo === ACTIVE CONNECTIONS === >> "%LOG%"
netstat -ano >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking startup programs...
echo === STARTUP PROGRAMS === >> "%LOG%"
wmic startup get Caption,Command >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking running services...
echo === RUNNING SERVICES === >> "%LOG%"
sc query type= service state= all >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking event logs...
echo === SYSTEM ERRORS (LAST 50) === >> "%LOG%"
wevtutil qe System /c:50 /rd:true /f:text >> "%LOG%"
echo. >> "%LOG%"

echo === APPLICATION ERRORS (LAST 50) === >> "%LOG%"
wevtutil qe Application /c:50 /rd:true /f:text >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking system uptime...
echo === SYSTEM UPTIME === >> "%LOG%"
wmic os get LastBootUpTime >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Full diagnostics complete.
pause
goto MAIN_MENU

:: ============================
:: VIRTUAL ANTIVIRUS SCAN (NO DEFENDER)
:: ============================
:VIRTUAL_AV
cls
echo [eco365 AV] Starting virtual antivirus scan...
echo. >> "%LOG%"
echo ================= VIRTUAL ANTIVIRUS SCAN ================= >> "%LOG%"
echo Timestamp: %DATE% %TIME% >> "%LOG%"
echo. >> "%LOG%"

set THREAT_SCORE=0

echo [eco365 AV] Scanning running processes...
echo === RUNNING PROCESSES === >> "%LOG%"
tasklist >> "%LOG%"
echo. >> "%LOG%"

echo [eco365 AV] Checking for processes running from TEMP or APPDATA...
echo === POTENTIALLY SUSPICIOUS PROCESSES (TEMP/APPDATA) === >> "%LOG%"
for /f "skip=3 tokens=1,2,3,*" %%A in ('tasklist /v') do (
    echo %%D | findstr /I "AppData Temp" >nul && (
        echo FLAGGED PROCESS: %%A - %%D >> "%LOG%"
        set /a THREAT_SCORE+=3
    )
)
echo. >> "%LOG%"

echo [eco365 AV] Inspecting startup entries...
echo === STARTUP PROGRAMS === >> "%LOG%"
wmic startup get Caption,Command >> "%LOG%"
echo. >> "%LOG%"

echo === FLAGGED STARTUP ENTRIES (TEMP/APPDATA) === >> "%LOG%"
for /f "skip=1 tokens=*" %%S in ('wmic startup get Command ^| findstr /I "AppData Temp"') do (
    echo FLAGGED STARTUP: %%S >> "%LOG%"
    set /a THREAT_SCORE+=4
)
echo. >> "%LOG%"

echo [eco365 AV] Checking network connections for high, non-standard ports...
echo === ACTIVE CONNECTIONS === >> "%LOG%"
netstat -ano >> "%LOG%"
echo. >> "%LOG%"

echo === FLAGGED HIGH PORT CONNECTIONS (4000-4999) === >> "%LOG%"
for /f "tokens=2,3,5" %%A in ('netstat -ano ^| findstr /R ":4[0-9][0-9][0-9] " ') do (
    echo FLAGGED CONNECTION: %%A %%B PID=%%C >> "%LOG%"
    set /a THREAT_SCORE+=2
)
echo. >> "%LOG%"

echo [eco365 AV] Checking recent security event log entries...
echo === SECURITY LOG (LAST 50) === >> "%LOG%"
wevtutil qe Security /c:50 /rd:true /f:text >> "%LOG%"
echo. >> "%LOG%"

echo [eco365 AV] Calculating virtual threat score...
echo === eco365 VIRTUAL THREAT SCORE === >> "%LOG%"
echo Score: %THREAT_SCORE% >> "%LOG%"

set LEVEL=LOW
if %THREAT_SCORE% GEQ 6 set LEVEL=MEDIUM
if %THREAT_SCORE% GEQ 14 set LEVEL=HIGH

echo Level: %LEVEL% >> "%LOG%"
echo. >> "%LOG%"

echo ------------------------------------------------------------------ >> "%LOG%"
echo NOTE: eco365 Virtual Antivirus is an educational, heuristic scanner. >> "%LOG%"
echo It does NOT use Windows Defender or any real AV engine. >> "%LOG%"
echo It does NOT delete, quarantine, or modify files. >> "%LOG%"
echo ------------------------------------------------------------------ >> "%LOG%"

echo.
echo [eco365 AV] Virtual scan complete.
echo Threat Score: %THREAT_SCORE%
echo Threat Level: %LEVEL%
echo.
pause
goto MAIN_MENU

:: ============================
:: SYSTEM HEALTH SUMMARY
:: ============================
:HEALTH_SUMMARY
cls
echo [eco365] Generating system health summary...
echo. >> "%LOG%"
echo ================= SYSTEM HEALTH SUMMARY ================= >> "%LOG%"
echo Timestamp: %DATE% %TIME% >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking basic system info...

for /f "tokens=2 delims=:" %%A in ('systeminfo ^| findstr /C:"Total Physical Memory"') do set TOTAL_RAM=%%A
for /f "tokens=2 delims=:" %%A in ('systeminfo ^| findstr /C:"Available Physical Memory"') do set FREE_RAM=%%A

echo Total RAM:%TOTAL_RAM% >> "%LOG%"
echo Free RAM:%FREE_RAM% >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking disk free space on C:...
for /f "skip=1 tokens=1,2,3" %%A in ('wmic logicaldisk where "DeviceID='C:'" get DeviceID,FreeSpace,Size') do (
    if not "%%A"=="DeviceID" (
        set C_FREE=%%B
        set C_SIZE=%%C
    )
)

echo C: Free Space (bytes): %C_FREE% >> "%LOG%"
echo C: Total Size (bytes): %C_SIZE% >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Checking uptime...
wmic os get LastBootUpTime >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Health summary recorded.
echo.
pause
goto MAIN_MENU

:: ============================
:: UPDATE SUMMARY SECTION
:: ============================
:UPDATE_SUMMARY
cls
echo [eco365] Updating summary section in %LOG% ...
echo.

:: We will append a fresh summary block at the end of the file.
echo ------------------------------------------------------------ >> "%LOG%"
echo UPDATED SUMMARY >> "%LOG%"
echo Timestamp: %DATE% %TIME% >> "%LOG%"
echo - Threat Score: %THREAT_SCORE% >> "%LOG%"
echo - Threat Level: %LEVEL% >> "%LOG%"
echo - Total RAM:%TOTAL_RAM% >> "%LOG%"
echo - Free RAM:%FREE_RAM% >> "%LOG%"
echo - Disk Free (C:): %C_FREE% bytes >> "%LOG%"
echo ------------------------------------------------------------ >> "%LOG%"
echo. >> "%LOG%"

echo [eco365] Summary appended to report.
echo.
pause
goto MAIN_MENU

:: ============================
:: TOOLS MENU
:: ============================
:TOOLS_MENU
cls
echo.
echo ================= eco365 TOOLS MENU =================
echo 1. Open PowerShell
echo 2. Open Command Prompt
echo 3. Open Task Manager
echo 4. Open Network Connections
echo 5. Back to Main Menu
echo =====================================================
set /p toolchoice=Select a tool: 

if "%toolchoice%"=="1" start "" powershell
if "%toolchoice%"=="2" start "" cmd
if "%toolchoice%"=="3" start "" taskmgr
if "%toolchoice%"=="4" start "" ncpa.cpl
if "%toolchoice%"=="5" goto MAIN_MENU

goto TOOLS_MENU

:: ============================
:: OPEN REPORT
:: ============================
:OPEN_REPORT
if exist "%LOG%" (
    notepad "%LOG%"
) else (
    echo No report found yet. Run a scan or diagnostics first.
    pause
)
goto MAIN_MENU

:: ============================
:: EXIT
:: ============================
:END
cls
echo.
echo [eco365] Exiting eco365 ULTRA Command Center.
echo Goodbye.
echo.
pause
exit
