@echo off

cd "%~dp0"

md "%~dp0\output"
md "%~dp0\output\everything"
md "%~dp0\output\cmd_result"
md "%~dp0\output\dump"
md "%~dp0\output\LastActivityView"
md "%~dp0\output\reg"
md "%~dp0\output\SysModule"

::RegExport
reg export "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options" "%~dp0\output\reg\IFEO.reg"
reg export "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services" "%~dp0\output\reg\Services.reg"
reg export "HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Control\SafeBoot\Network" "%~dp0\output\reg\SafeModeNetwork001.reg"
reg export "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\SafeBoot\Network" "%~dp0\output\reg\SafeModeNetwork.reg"
reg export "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\TaskCache" "%~dp0\output\reg\TaskCache.reg"

::everything log
for %%a in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%a:\" (
        echo %%a drive
        "%~dp0\tool\Everything.exe" -create-file-list "%~dp0\output\everything\%%a.efu" "%%a:\"
    )
)

"%~dp0\tool\GetSystemModule.exe" > "%~dp0\output\SysModule\SysModule.txt"

::executable file in C:\Users\Public\
set src=C:\Users\Public
robocopy "%src%" "%~dp0output\exefile" *.exe /S /COPY:DAT /R:0 /W:0

::LastActivityView log
start %~dp0\tool\LastActivityView.exe /scomma %~dp0\output\LastActivityView\LastActivity.csv

::windows event log
if exist "%SystemRoot%\System32\winevt\Logs\" (
    xcopy /e/y/i/f "%SystemRoot%\System32\winevt\Logs" "%~dp0\output\eventlog"
)

::edr new log
if exist "%ALLUSERSPROFILE%\SF\EDR\" (
    xcopy /e/y/i/f "%ALLUSERSPROFILE%\SF\EDR" "%~dp0\output\sf\edrlog\ProgramData"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\bin\sfavcfg.ini" (
    copy "%PROGRAMFILES%\SF\EDR\agent\bin\sfavcfg.ini" "%~dp0\output\sf\edrlog\sfavcfg.ini"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\bin\dsf\param\Ddriver.ini" (
    copy "%PROGRAMFILES%\SF\EDR\agent\bin\dsf\param\Ddriver.ini" "%~dp0\output\sf\edrlog\Ddriver.ini"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\config\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\SF\EDR\agent\config" "%~dp0\output\sf\edrlog\config"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\xs_agent\var\logs\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\SF\EDR\agent\xs_agent\var\logs" "%~dp0\output\sf\edrlog\xs_agent\var\logs"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\var\log\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\SF\EDR\agent\var\log" "%~dp0\output\sf\edrlog\var_log"
)
if exist "%PROGRAMFILES%\SF\EDR\agent\xs_agent\var\data\datasrvnew.db" (
    copy "%PROGRAMFILES%\SF\EDR\agent\xs_agent\var\data\datasrvnew.db" "%~dp0\output\sf\edrlog\datasrvnew.db"
)

::edr log
if exist "%ALLUSERSPROFILE%\Sangfor\EDR\" (
    xcopy /e/y/i/f "%ALLUSERSPROFILE%\Sangfor\EDR" "%~dp0\output\sangfor\edrlog\ProgramData"
)
if exist "%PROGRAMFILES%\Sangfor\EDR\agent\xs_agent\var\data\datasrvnew.db" (
    copy "%PROGRAMFILES%\Sangfor\EDR\agent\xs_agent\var\data\datasrvnew.db" "%~dp0\output\sangfor\edrlog\datasrvnew.db"
)

if exist "%PROGRAMFILES%\Sangfor\EDR\agent\xs_agent\var\logs\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\Sangfor\EDR\agent\xs_agent\var\logs" "%~dp0\output\sangfor\edrlog\xs_agent\var\logs"

if exist "%PROGRAMFILES%\Sangfor\EDR\agent\bin\sfavcfg.ini" (
    copy "%PROGRAMFILES%\Sangfor\EDR\agent\bin\sfavcfg.ini" "%~dp0\output\sangfor\edrlog\sfavcfg.ini"
)
if exist "%PROGRAMFILES%\Sangfor\EDR\agent\bin\dsf\param\Ddriver.ini" (
    copy "%PROGRAMFILES%\Sangfor\EDR\agent\bin\dsf\param\Ddriver.ini" "%~dp0\output\sangfor\edrlog\Ddriver.ini"
)
if exist "%PROGRAMFILES%\Sangfor\EDR\agent\config\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\Sangfor\EDR\agent\config" "%~dp0\output\sangfor\edrlog\config"
)
if exist "%PROGRAMFILES%\Sangfor\EDR\agent\var\log\" (
    xcopy /e/y/i/f "%PROGRAMFILES%\Sangfor\EDR\agent\var\log" "%~dp0\output\sangfor\edrlog\var_log"
)

::dump
::if exist "%SystemRoot%\MEMORY.DMP" (
::    copy "%SystemRoot%\MEMORY.DMP" "%~dp0\output\dump\MEMORY.DMP"
::)
::if exist "%SystemRoot%\Minidump\" (
::    xcopy /e/y/i/f "%SystemRoot%\Minidump" "%~dp0\output\dump\Minidump"
::)

::cmd result
ipconfig > "%~dp0\output\cmd_result\ipconfig.txt"
getmac > "%~dp0\output\cmd_result\getmac.txt"
systeminfo > "%~dp0\output\cmd_result\systeminfo.txt"
netstat -ano > "%~dp0\output\cmd_result\netstat.txt"
tasklist /V > "%~dp0\output\cmd_result\tasklist.txt"
net share > "%~dp0\output\cmd_result\net_share.txt"
sc queryex savsvc > "%~dp0\output\cmd_result\sc_savsvc.txt"
sc queryex edr_monitor > "%~dp0\output\cmd_result\sc_monitor.txt"
sc queryex sfavflt > "%~dp0\output\cmd_result\sc_sfavflt.txt"
sc queryex sfesp > "%~dp0\output\cmd_result\sc_sfesp.txt"

::ip
for /f "tokens=16" %%i in ('ipconfig ^|find /i "ipv4"') do set ip=%%i

"%~dp0\tool\7z.exe" a "%~dp0\%ip%-%COMPUTERNAME%.zip" "%~dp0\output"

pause