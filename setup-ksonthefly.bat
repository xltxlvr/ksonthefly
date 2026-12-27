@echo off
rem Install or remove ksonthefly (mktextex hook and wrapper) for TeX Live on Windows.
rem   setup-ksonthefly.bat          install and build the package index
rem   setup-ksonthefly.bat remove   remove the hook
rem TeX Live is found through kpsewhich on the PATH. To choose another one:
rem set TLROOT=d:\texlive\2026 before running.
setlocal

if defined TLROOT goto have_root
for /f "usebackq delims=" %%i in (`kpsewhich -var-value TEXMFROOT 2^>nul`) do set "TLROOT=%%i"
if not defined TLROOT goto no_kpsewhich
set "TLROOT=%TLROOT:/=\%"
:have_root
echo TeX Live: %TLROOT%
set "TLBIN=%TLROOT%\bin\windows"

if not exist "%TLBIN%\kpsewhich.exe" goto no_texlive
set "PATH=%TLBIN%;%PATH%"

set "TEXMFDIST=%TLROOT%\texmf-dist"
set "HOOKDIR=%TEXMFDIST%\scripts\ksonthefly"
set "SRC=%~dp0scripts\ksonthefly"

rem copies made by the first version of this script would take precedence
set "OLDDIR="
for /f "usebackq delims=" %%i in (`kpsewhich -var-value TEXMFLOCAL`) do set "OLDDIR=%%i"
if not defined OLDDIR goto old_done
set "OLDDIR=%OLDDIR:/=\%\scripts\mktextex"
if not exist "%OLDDIR%\mktextex.tlu" goto old_done
del "%OLDDIR%\mktextex.tlu"
rmdir "%OLDDIR%"
mktexlsr
:old_done

rem files of the former name "autotex"
if exist "%TLBIN%\autotex.bat" del "%TLBIN%\autotex.bat"
if exist "%HOOKDIR%\autotex.tlu" del "%HOOKDIR%\autotex.tlu"

if /i "%~1"=="remove" goto remove

if not exist "%SRC%\mktextex.tlu" goto no_script
if not exist "%TLBIN%\runscript.exe" goto no_runscript

echo [1/4] copying the scripts to %HOOKDIR%
if not exist "%HOOKDIR%\" mkdir "%HOOKDIR%"
copy /y "%SRC%\*.tlu" "%HOOKDIR%\" >nul
if errorlevel 1 goto failed
copy /y "%SRC%\fontnames.tsv" "%HOOKDIR%\" >nul
if errorlevel 1 goto failed

echo [2/4] creating mktextex.exe and ksonthefly.bat in %TLBIN%
copy /y "%TLBIN%\runscript.exe" "%TLBIN%\mktextex.exe" >nul
if errorlevel 1 goto failed
copy /y "%~dp0bin\windows\ksonthefly.bat" "%TLBIN%\" >nul
if errorlevel 1 goto failed

echo [3/4] updating the file name database
mktexlsr "%TEXMFDIST%"
if errorlevel 1 goto failed

echo [4/4] building the package index
mktextex --update-index
if errorlevel 1 goto failed

echo.
echo Done. Compile with:  ksonthefly pdflatex document.tex
exit /b 0

:remove
if exist "%TLBIN%\mktextex.exe" del "%TLBIN%\mktextex.exe"
if exist "%TLBIN%\ksonthefly.bat" del "%TLBIN%\ksonthefly.bat"
if exist "%HOOKDIR%\mktextex.tlu" del "%HOOKDIR%\mktextex.tlu"
if exist "%HOOKDIR%\ksonthefly.tlu" del "%HOOKDIR%\ksonthefly.tlu"
if exist "%HOOKDIR%\make-fontindex.tlu" del "%HOOKDIR%\make-fontindex.tlu"
if exist "%HOOKDIR%\fontnames.tsv" del "%HOOKDIR%\fontnames.tsv"
if exist "%HOOKDIR%\" rmdir "%HOOKDIR%"
mktexlsr "%TEXMFDIST%"
echo Removed. Installed packages and the index are left as they are.
exit /b 0

:no_kpsewhich
echo kpsewhich was not found on the PATH.
echo Set TLROOT to the TeX Live folder, e.g. set TLROOT=c:\texlive\2026
exit /b 1

:no_texlive
echo TeX Live not found: %TLBIN%\kpsewhich.exe
exit /b 1

:no_script
echo Not found: %SRC%\mktextex.tlu
exit /b 1

:no_runscript
echo Not found: %TLBIN%\runscript.exe
exit /b 1

:failed
echo Failed. See the message above.
exit /b 1
