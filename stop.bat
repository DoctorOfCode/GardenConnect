@echo off
setlocal enabledelayedexpansion
title GardenConnect - Shutdown Services

echo ========================================================
echo        Stopping GardenConnect Services...              
echo ========================================================
echo.

set "TOMCAT_DIR="
if defined CATALINA_HOME (
    if exist "%CATALINA_HOME%\bin\catalina.bat" set "TOMCAT_DIR=%CATALINA_HOME%"
)

if not defined TOMCAT_DIR (
    for /d %%D in ("%USERPROFILE%\apache-tomcat-10*") do (
        if exist "%%D\bin\catalina.bat" set "TOMCAT_DIR=%%D"
    )
)
if not defined TOMCAT_DIR (
    for /d %%D in ("C:\apache-tomcat-10*") do (
        if exist "%%D\bin\catalina.bat" set "TOMCAT_DIR=%%D"
    )
)
if not defined TOMCAT_DIR (
    for /d %%D in ("C:\Program Files\Apache Software Foundation\Tomcat 10*") do (
        if exist "%%D\bin\catalina.bat" set "TOMCAT_DIR=%%D"
    )
)

:: 1. Stop Apache Tomcat
if defined TOMCAT_DIR (
    if exist "%TOMCAT_DIR%\bin\shutdown.bat" (
        echo [INFO] Stopping Apache Tomcat...
        set "CATALINA_HOME=%TOMCAT_DIR%"
        set "CATALINA_BASE=%TOMCAT_DIR%"
        call "%TOMCAT_DIR%\bin\shutdown.bat" >nul 2>&1
        echo [OK] Tomcat stop signal sent.
    )
)

:: Close Tomcat window if running
taskkill /FI "WINDOWTITLE eq GardenConnect-Tomcat*" /T /F >nul 2>&1

echo.
echo ========================================================
echo        GardenConnect application server stopped.       
echo ========================================================
ping 127.0.0.1 -n 3 >nul
exit /b 0
