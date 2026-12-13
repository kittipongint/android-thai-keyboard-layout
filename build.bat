@echo off
chcp 65001 >nul
rem Build thai-keyboard-layout.apk  (ต้องมี Android SDK build-tools + JDK)
setlocal
cd /d "%~dp0"
if not defined ANDROID_HOME set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
for /d %%D in ("%ANDROID_HOME%\build-tools\*") do set "BT=%%D"
for /d %%D in ("%ANDROID_HOME%\platforms\android-3*") do set "PLAT=%%D"
if not defined BT ( echo ไม่พบ Android SDK build-tools & exit /b 1 )
set "KEYTOOL=keytool"
if defined JAVA_HOME set "KEYTOOL=%JAVA_HOME%\bin\keytool.exe"
where keytool >nul 2>nul || for /d %%J in ("%ProgramFiles%\Java\jdk*" "%ProgramFiles%\Android\Android Studio\jbr") do if exist "%%~J\bin\keytool.exe" set "KEYTOOL=%%~J\bin\keytool.exe"
if not exist build mkdir build
"%BT%\aapt2.exe" compile --dir res -o build\res.zip || exit /b 1
"%BT%\aapt2.exe" link -o build\unsigned.apk -I "%PLAT%\android.jar" --manifest AndroidManifest.xml build\res.zip --min-sdk-version 34 --target-sdk-version 34 --version-code 1 --version-name 1.0 || exit /b 1
"%BT%\zipalign.exe" -f 4 build\unsigned.apk build\aligned.apk || exit /b 1
rem keystore ส่วนตัว สร้างครั้งแรกอัตโนมัติ (ไม่อยู่ใน git)
if not exist build\local.keystore "%KEYTOOL%" -genkeypair -keystore build\local.keystore -alias local -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=local" || exit /b 1
call "%BT%\apksigner.bat" sign --ks build\local.keystore --ks-pass pass:android --out thai-keyboard-layout.apk build\aligned.apk || exit /b 1
echo OK: thai-keyboard-layout.apk
