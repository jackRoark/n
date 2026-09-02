netsh interface show interface

@REM will connect again only if "Connect automatically" is checked in gui and 
@REM above  connection is disconnected

netsh interface set interface name="Wi-Fi 2"    admin=DISABLED
netsh interface set interface name="Ethernet" admin=DISABLED
netsh interface set interface name="Ethernet 2" admin=DISABLED
@REM net stop Hamachi2Svc

rem ##########################################
rem diasabled "Wi-Fi 2", "Ethernet" and stopped Hamachi2Svc-->not anymore
rem showing interface again after 10 sec, 
rem then pausing (currently OFF)
rem ##########################################

timeout 10
netsh interface show interface
 

rem ##########################################
rem unpausing will sleep it
rem ##########################################

@REM pause
@REM from power_sleep.bat
set "s1=$m='[DllImport ("Powrprof.dll", SetLastError = true)]"
set "s2=static extern bool SetSuspendState(bool hibernate, bool forceCritical, bool disableWakeEvent);"
set "s3=public static void PowerSleep(){ SetSuspendState(false, false, false); }';"
set "s4=add-type -name Import -member $m -namespace Dll; [Dll.Import]::PowerSleep();"
set "ps_powersleep=%s1%%s2%%s3%%s4%" 
call powershell.exe -NoProfile -NonInteractive -NoLogo -ExecutionPolicy Bypass -Command "%ps_powersleep:"=\"%"

@REM wifi is subservient to ethernet. it will disconnect if lan comes on and
@REM reconnect when lan falls off