@echo off
setlocal
rem Picks a Python that really runs: the "python" alias from the Windows Store fails in some accounts.
rem Set PYTHON to a python.exe to choose one yourself.
set "PY="
if defined PYTHON call :try "%PYTHON%"
for /f "delims=" %%F in ('where $PATH:python.exe 2^>nul') do call :try "%%F"
for /d %%D in ("%LOCALAPPDATA%\Python\pythoncore-3*" "%LOCALAPPDATA%\Programs\Python\Python3*") do call :try "%%D\python.exe"
call :try py -3
if not defined PY (
  echo FAIL: no working Python found. Set PYTHON to the path of python.exe.
  exit /b 1
)
%PY% "%~dp0check.py" %*
exit /b %errorlevel%

:try
if defined PY exit /b
%* -c "import sys; sys.exit(sys.version_info < (3, 8))" >nul 2>nul
if not errorlevel 1 set "PY=%*"
exit /b
