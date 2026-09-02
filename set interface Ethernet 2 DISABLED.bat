netsh interface show interface

netsh interface set interface name="Ethernet 2" admin=DISABLED
netsh interface set interface name="Ethernet" admin=DISABLED

rem ##########################################
rem showing interface again after 10 sec, 
rem then pausing
rem ##########################################

timeout 10
netsh interface show interface
pause