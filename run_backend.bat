@echo off
setlocal

cd /d C:\xampp\htdocs\face_regoc

set "LOGFILE=%TEMP%\face_api.out.log"
set "ERRFILE=%TEMP%\face_api.err.log"

del /q "%LOGFILE%" "%ERRFILE%" 2>nul

"C:\xampp\htdocs\face_regoc\venv\Scripts\python.exe" -m uvicorn main:app --host 0.0.0.0 --port 8000 --log-level debug 1>>"%LOGFILE%" 2>>"%ERRFILE%"

