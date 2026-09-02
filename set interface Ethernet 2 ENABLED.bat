netsh interface show interface

netsh interface set interface name="Ethernet 2" admin=ENABLED
netsh interface set interface name="Ethernet" admin=ENABLED
@REM net start Hamachi2Svc

rem ##########################################
rem enabled "Wi-Fi 2", "Ethernet" and started Hamachi2Svc --> off for now
rem showing interface again after 10 sec, 
rem then pausing
rem ##########################################

timeout 10
netsh interface show interface
@REM timeout 3
@REM pause
