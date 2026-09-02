@echo off
title Remote convertCSVtoTSV.vbs Runner

set "cmd=cmd.exe /c cd /d C:\Z\opa\csv2tsv"
set "cmd=%cmd% && cscript //nologo convertCSVtoTSV.vbs"
set "cmd=%cmd% && echo."
set "cmd=%cmd% && echo tb_SR_current.tsv modified:"
set "cmd=%cmd% && for %%F in (tb_SR_current.tsv) do @echo %%~tF"
set "cmd=%cmd% && echo."
set "cmd=%cmd% && echo tb_MD_current.tsv modified:"
set "cmd=%cmd% && for %%F in (tb_MD_current.tsv) do @echo %%~tF"
set "cmd=%cmd% && echo."
set "cmd=%cmd% && echo archive_cat2.rar modified:"
set "cmd=%cmd% && for %%F in (C:\Z\extractedCat2Cat1\archive_cat2.rar) do @echo %%~tF"

ssh profit11@52.226.68.22 "%cmd%"

cmd /k

::https://x.com/i/grok?conversation=2095074556830535744