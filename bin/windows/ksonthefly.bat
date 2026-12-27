@echo off
rem Do not call "runscript ksonthefly" here: runscript looks in this folder first,
rem finds this batch file again and recurses without end.
setlocal
set "PATH=%~dp0;%PATH%"
"%~dp0texlua.exe" "%~dp0..\..\texmf-dist\scripts\ksonthefly\ksonthefly.tlu" %*
