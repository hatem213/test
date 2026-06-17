@echo off
REM Start the local server and open the ticket report in your browser.
cd /d "%~dp0"
start "" "http://127.0.0.1:8000/ticket-report.html"
node serve.js
