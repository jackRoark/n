$source = "E:\VIDEO_TS"
$destination = "D:\torrents\tillie\Teen_Titans_Go_To_The_Movies\VIDEO_TS"
robocopy $source $destination /E /R:3 /W:5
Write-Output "Exit Code: $LASTEXITCODE"
