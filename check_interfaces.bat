@echo off
setlocal EnableDelayedExpansion

echo === Connected Network Interfaces ===
echo.

set "temp_dir=C:\temp"
set "ipconfig_temp=C:\temp\ipconfig.txt"
set "netsh_temp=C:\temp\netsh.txt"
set "route_temp=C:\temp\route.txt"

if not exist "%temp_dir%" mkdir "%temp_dir%"

echo Running ipconfig /all...
ipconfig /all > "%ipconfig_temp%"

echo Running netsh interface ip show interfaces...
netsh interface ip show interfaces > "%netsh_temp%"

echo Running route print...
route print > "%route_temp%"

set "interface_count=0"

for /F "tokens=*" %%a in ('type "%netsh_temp%" ^| findstr /v /c:"Idx" /c:"---"') do (
    set "line=%%a"
    for /F "tokens=1,2,3,4,*" %%b in ("!line!") do (
        set "idx=%%b"
        set "metric=%%c"
        set "state=%%e"
        set "name=%%f"
        
        for /F "tokens=*" %%i in ("!metric!") do set "metric=%%i"
        for /F "tokens=*" %%i in ("!state!") do set "state=%%i"
        for /F "tokens=*" %%i in ("!name!") do set "name=%%i"
        
        echo DEBUG: Parsed netsh - Name: !name!, State: !state!, Metric: !metric!
        
        if /I "!state!" == "connected" if not "!name!" == "Loopback Pseudo-Interface 1" (
            set /a interface_count+=1
            set "interface[!interface_count!]_name=!name!"
            set "interface[!interface_count!]_metric=!metric!"
            set "interface[!interface_count!]_state=!state!"
            set "ipv4="
            set "gateway="
            
            for /f "tokens=* delims=" %%j in (%ipconfig_temp%) do (
                set "ip_line=%%j"
                echo !ip_line! | findstr /i /c:"!name!" >nul
                if !errorlevel! == 0 (
                    for /f "tokens=* delims=" %%k in (%ipconfig_temp%) do (
                        set "ip_line=%%k"
                        echo !ip_line! | findstr /c:"IPv4 Address" >nul
                        if !errorlevel! == 0 (
                            for /F "tokens=2 delims=:" %%l in ("!ip_line!") do set "ipv4=%%l"
                            set "ipv4=!ipv4:(Preferred)=!"
                            set "ipv4=!ipv4: =!"
                            echo DEBUG: Parsed ipconfig - !name! IPv4: !ipv4!
                            set "interface[!interface_count!]_ipv4=!ipv4!"
                        )
                        echo !ip_line! | findstr /c:"Default Gateway" >nul
                        if !errorlevel! == 0 (
                            for /F "tokens=2 delims=:" %%l in ("!ip_line!") do set "gateway=%%l"
                            set "gateway=!gateway: =!"
                            echo DEBUG: Parsed ipconfig - !name! Gateway: !gateway!
                            set "interface[!interface_count!]_gateway=!gateway!"
                        )
                        echo !ip_line! | findstr /c:"Windows IP Configuration" >nul
                        if !errorlevel! == 0 goto :next_adapter
                    )
                )
                :next_adapter
            )
        )
    )
)

:: Display results
echo.
echo Found !interface_count! connected interfaces (excluding loopback):
echo.

for /l %%i in (1,1,!interface_count!) do (
    echo Interface %%i:
    echo   Name:    !interface[%%i]_name!
    echo   State:   !interface[%%i]_state!
    echo   Metric:  !interface[%%i]_metric!
    echo   IPv4:    !interface[%%i]_ipv4!
    echo   Gateway: !interface[%%i]_gateway!
    echo.
)

goto :eof