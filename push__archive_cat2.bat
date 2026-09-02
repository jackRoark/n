::https://copilot.microsoft.com/chats/MAyZBTn8nS2NseYmtwEme
:: Check for admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process cmd -ArgumentList '/c \"%~f0\"' -Verb RunAs"
    exit /b
)

:: --- Elevated section ---
echo FileName   Percent   Size   Speed   Time
scp C:\temp\archive_cat2.rar profit11@52.226.68.22:C:/Z/extractedCat2Cat1/

:: Drop into a real interactive cmd that stays open
cmd
