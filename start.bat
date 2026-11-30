@echo off
setlocal enabledelayedexpansion
title GardenConnect - One-Click Launcher

echo ========================================================
echo        GardenConnect - One-Click Local Launcher        
echo ========================================================
echo.

cd /d "%~dp0"
set "PROJECT_DIR=%~dp0"

:: ========================================================
:: 1. Detect Java JDK
:: ========================================================
if not defined JAVA_HOME (
    for /d %%D in ("C:\Program Files\Java\jdk*") do (
        if exist "%%D\bin\javac.exe" set "JAVA_HOME=%%D"
    )
)
if defined JAVA_HOME (
    set "PATH=%JAVA_HOME%\bin;%PATH%"
    echo [OK] Java JDK found: !JAVA_HOME!
) else (
    where javac >nul 2>&1
    if !ERRORLEVEL! neq 0 (
        echo [ERROR] JDK Java Development Kit not found!
        echo Please ensure Java 17 or higher is installed.
        pause
        exit /b 1
    )
    echo [OK] Java detected in system PATH.
)

:: ========================================================
:: 2. Detect or Setup Apache Maven
:: ========================================================
set "MAVEN_CMD="
where mvn >nul 2>&1
if !ERRORLEVEL! equ 0 (
    set "MAVEN_CMD=mvn"
) else (
    for /d %%D in ("%USERPROFILE%\apache-maven-3*") do (
        if exist "%%D\bin\mvn.cmd" set "MAVEN_CMD=%%D\bin\mvn.cmd"
    )
    if not defined MAVEN_CMD (
        for /d %%D in ("C:\apache-maven-3*") do (
            if exist "%%D\bin\mvn.cmd" set "MAVEN_CMD=%%D\bin\mvn.cmd"
        )
    )
)

if not defined MAVEN_CMD (
    echo [INFO] Apache Maven not found. Auto-downloading portable Maven...
    curl.exe -fSL "https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.9/apache-maven-3.9.9-bin.zip" -o "%TEMP%\maven.zip"
    if !ERRORLEVEL! neq 0 (
        echo [ERROR] Failed to download Maven.
        pause
        exit /b 1
    )
    tar.exe -xf "%TEMP%\maven.zip" -C "%USERPROFILE%"
    del "%TEMP%\maven.zip" >nul 2>&1
    if exist "%USERPROFILE%\apache-maven-3.9.9\bin\mvn.cmd" (
        set "MAVEN_CMD=%USERPROFILE%\apache-maven-3.9.9\bin\mvn.cmd"
        echo [OK] Maven installed to %USERPROFILE%\apache-maven-3.9.9
    ) else (
        echo [ERROR] Failed to extract Maven.
        pause
        exit /b 1
    )
) else (
    echo [OK] Maven detected: !MAVEN_CMD!
)

:: ========================================================
:: 3. Detect or Setup Apache Tomcat 10.1
:: ========================================================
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

if not defined TOMCAT_DIR (
    echo [INFO] Apache Tomcat 10.1 not found. Auto-downloading portable Tomcat 10.1...
    curl.exe -fSL "https://dlcdn.apache.org/tomcat/tomcat-10/v10.1.61/bin/apache-tomcat-10.1.61.zip" -o "%TEMP%\tomcat.zip"
    if !ERRORLEVEL! neq 0 (
        curl.exe -fSL "https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.34/bin/apache-tomcat-10.1.34.zip" -o "%TEMP%\tomcat.zip"
    )
    if !ERRORLEVEL! neq 0 (
        echo [ERROR] Failed to download Tomcat 10.1.
        pause
        exit /b 1
    )
    tar.exe -xf "%TEMP%\tomcat.zip" -C "%USERPROFILE%"
    del "%TEMP%\tomcat.zip" >nul 2>&1
    for /d %%D in ("%USERPROFILE%\apache-tomcat-10*") do (
        if exist "%%D\bin\catalina.bat" set "TOMCAT_DIR=%%D"
    )
)

if not defined TOMCAT_DIR (
    echo [ERROR] Tomcat 10.1 could not be found or initialized.
    pause
    exit /b 1
)

echo [OK] Tomcat directory: !TOMCAT_DIR!
set "CATALINA_HOME=!TOMCAT_DIR!"
set "CATALINA_BASE=!TOMCAT_DIR!"

:: ========================================================
:: 4. Detect MySQL and Ensure Database is Ready
:: ========================================================
set "MYSQL_DIR="
for /d %%D in ("C:\Program Files\MySQL\MySQL Server 8*") do (
    if exist "%%D\bin\mysql.exe" set "MYSQL_DIR=%%D\bin"
)
if not defined MYSQL_DIR (
    for /d %%D in ("C:\Program Files (x86)\MySQL\MySQL Server 8*") do (
        if exist "%%D\bin\mysql.exe" set "MYSQL_DIR=%%D\bin"
    )
)
if not defined MYSQL_DIR (
    where mysql.exe >nul 2>&1
    if !ERRORLEVEL! equ 0 for /f "delims=" %%I in ('where mysql.exe') do set "MYSQL_DIR=%%~dpI"
)

:: Check if port 3306 is listening, otherwise try starting MySQL service or standalone mysqld
netstat -ano | find ":3306 " >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo [INFO] Starting MySQL Windows service...
    sc query MySQL80 >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        net start MySQL80 >nul 2>&1
    ) else (
        net start MySQL >nul 2>&1
    )
    timeout /t 3 /nobreak >nul
)

:: Fallback to standalone project MySQL data directory if port 3306 is still inactive
netstat -ano | find ":3306 " >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if defined MYSQL_DIR if exist "%MYSQL_DIR%\mysqld.exe" (
        set "DATA_DIR=%PROJECT_DIR%database\data"
        if not exist "!DATA_DIR!" (
            echo [INFO] Initializing standalone MySQL data directory...
            "%MYSQL_DIR%\mysqld.exe" --initialize-insecure --datadir="!DATA_DIR!"
        )
        echo [INFO] Starting standalone MySQL Server on port 3306...
        start "GardenConnect-MySQL" /min "%MYSQL_DIR%\mysqld.exe" --datadir="!DATA_DIR!" --port=3306 --console
        timeout /t 4 /nobreak >nul
    )
)

netstat -ano | find ":3306 " >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo [WARNING] MySQL service is not listening on port 3306.
    echo Please make sure MySQL Server is running.
) else (
    echo [OK] MySQL is active on port 3306.
)

:: Detect working MySQL credentials
set "MYSQL_PWD_PARAM="
set "DB_PASS=root"
if defined MYSQL_DIR (
    :: Test root:root
    "%MYSQL_DIR%\mysql.exe" -u root -proot -e "SELECT 1;" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        set "MYSQL_PWD_PARAM=-proot"
        set "DB_PASS=root"
    ) else (
        :: Test root with blank password
        "%MYSQL_DIR%\mysql.exe" -u root -e "SELECT 1;" >nul 2>&1
        if !ERRORLEVEL! equ 0 (
            set "MYSQL_PWD_PARAM="
            set "DB_PASS="
        )
    )

    :: Check if gardenconnect database has tables initialized
    "%MYSQL_DIR%\mysql.exe" -u root !MYSQL_PWD_PARAM! -e "USE gardenconnect; SELECT 1 FROM users LIMIT 1;" >nul 2>&1
    if !ERRORLEVEL! neq 0 (
        echo [INFO] Setting up 'gardenconnect' database schema and seed data...
        "%MYSQL_DIR%\mysql.exe" -u root !MYSQL_PWD_PARAM! -e "CREATE DATABASE IF NOT EXISTS gardenconnect CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
        "%MYSQL_DIR%\mysql.exe" -u root !MYSQL_PWD_PARAM! gardenconnect < "%PROJECT_DIR%database\schema.sql"
        "%MYSQL_DIR%\mysql.exe" -u root !MYSQL_PWD_PARAM! gardenconnect < "%PROJECT_DIR%database\seed.sql"
        echo [OK] Database schema and demo seeds imported successfully.
    ) else (
        echo [OK] Database 'gardenconnect' is ready.
    )
)

set "DB_PASSWORD=!DB_PASS!"
set "DB_USER=root"
set "DB_NAME=gardenconnect"
set "DB_HOST=localhost"
set "DB_PORT=3306"

:: Ensure src/main/resources/db.properties exists
if not exist "%PROJECT_DIR%src\main\resources\db.properties" (
    echo [INFO] Creating db.properties...
    (
        echo # GardenConnect Database Configuration
        echo db.driver=com.mysql.cj.jdbc.Driver
        echo db.url=jdbc:mysql://localhost:3306/gardenconnect?useSSL=false^&serverTimezone=UTC^&allowPublicKeyRetrieval=true^&characterEncoding=UTF-8
        echo db.username=root
        echo db.password=!DB_PASS!
        echo db.pool.maximumPoolSize=10
        echo db.pool.minimumIdle=3
        echo db.pool.connectionTimeoutMs=30000
        echo db.pool.idleTimeoutMs=600000
        echo db.pool.maxLifetimeMs=1800000
    ) > "%PROJECT_DIR%src\main\resources\db.properties"
)

:: ========================================================
:: 5. Ensure target/gardenconnect.war exists (or rebuild requested)
:: ========================================================
if /I "%~1"=="rebuild" (
    if exist "%PROJECT_DIR%target\gardenconnect.war" del /F /Q "%PROJECT_DIR%target\gardenconnect.war" >nul 2>&1
)
if not exist "%PROJECT_DIR%target\gardenconnect.war" (
    echo [INFO] Packaging gardenconnect.war with Maven...
    call "!MAVEN_CMD!" clean package -DskipTests
    if !ERRORLEVEL! neq 0 (
        echo [ERROR] Maven build failed.
        pause
        exit /b 1
    )
)

:: ========================================================
:: 6. Deploy WAR to Tomcat webapps
:: ========================================================
echo [INFO] Deploying gardenconnect.war to Tomcat...
copy /Y "%PROJECT_DIR%target\gardenconnect.war" "%TOMCAT_DIR%\webapps\" >nul
echo [OK] Deployment updated.

:: ========================================================
:: 7. Start Apache Tomcat
:: ========================================================
set "PORT=8085"
findstr /C:"Connector port=\"8080\"" "%TOMCAT_DIR%\conf\server.xml" >nul 2>&1
if !ERRORLEVEL! equ 0 set "PORT=8080"

netstat -ano | find ":!PORT! " >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo [INFO] Starting Apache Tomcat on port !PORT!...
    set "TITLE=GardenConnect-Tomcat"
    call "%TOMCAT_DIR%\bin\startup.bat"
    echo [INFO] Waiting for Tomcat to initialize...
    ping 127.0.0.1 -n 6 >nul
) else (
    echo [OK] Tomcat is already running on port !PORT!.
)

echo.
echo ========================================================
echo        GardenConnect is RUNNING^^!                       
echo ========================================================
echo.
echo   Public URL:    http://localhost:!PORT!/gardenconnect/
echo   Login Portal:  http://localhost:!PORT!/gardenconnect/login
echo.
echo   Demo Credentials:
echo   - Administrator: admin / Admin@123456
echo   - Gardener:      sarah_green / Gardener@123
echo.
echo ========================================================
echo.

:: Open default browser
start http://localhost:!PORT!/gardenconnect/

echo Server is active. Press any key to close this launcher window (services keep running)...
pause >nul
exit /b 0
