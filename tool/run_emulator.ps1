# Run from Windows PowerShell. This uses the Android SDK already installed on this PC.
[CmdletBinding()]
param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$env:ANDROID_HOME = $sdk
if (Test-Path 'C:\tools\jdk-17\bin\java.exe') { $env:JAVA_HOME = 'C:\tools\jdk-17' }
$flutter = Join-Path $HOME 'flutter\bin\flutter.bat'
$manager = Join-Path $sdk 'cmdline-tools\latest\bin\sdkmanager.bat'
$avd = Join-Path $sdk 'cmdline-tools\latest\bin\avdmanager.bat'
$emulator = Join-Path $sdk 'emulator\emulator.exe'
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$name = 'FoodWise_API_36'
$image = 'system-images;android-36;google_apis;x86_64'

function Confirm-FoodWiseExit([string]$step) {
    if ($LASTEXITCODE -ne 0) { throw "$step failed. See the message above." }
}

Write-Host 'Checking Maven Central and Google Android downloads...'
foreach ($url in @(
    'https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.6/asm-9.6.pom',
    'https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/8.6.0/gradle-8.6.0.pom'
)) {
    & curl.exe --fail --silent --show-error --location --connect-timeout 8 --max-time 15 --output NUL $url
    if ($LASTEXITCODE -ne 0) { throw "Cannot reach $url. Check the PC internet connection and retry. No build started." }
}
if ($CheckOnly) { Write-Host 'Both downloads succeeded.'; return }

Push-Location $root
try {
    if (!(Test-Path '.dart_tool\package_config.json')) {
        & $flutter pub get
        Confirm-FoodWiseExit 'Flutter packages'
    }
    Write-Host 'Building FoodWise before installing an emulator. No phone is needed.'
    & $flutter build apk --debug --target-platform android-x64 --no-pub
    Confirm-FoodWiseExit 'Android build'
    $apk = Join-Path $root 'build\app\outputs\flutter-apk\app-debug.apk'
    if (!(Test-Path $apk)) { throw 'Debug APK missing.' }
    if (!(Test-Path $emulator) -or !(Test-Path "$sdk\system-images\android-36\google_apis\x86_64\system.img")) {
        Write-Host 'Installing the Android emulator and API 36 system image. This downloads several GB.'
        & $manager 'emulator' $image
        Confirm-FoodWiseExit 'Android SDK installation'
    }
    & $emulator -accel-check
    if ($LASTEXITCODE -ne 0) { throw 'Check CPU virtualization and Windows Hypervisor Platform before running the emulator.' }
    if ($name -notin @(& $emulator -list-avds)) {
        'no' | & $avd create avd --name $name --package $image --device 'pixel_6'
        Confirm-FoodWiseExit 'Virtual device creation'
    }
    # Target only this virtual device. Leave other devices alone.
    function Find-FoodWiseEmulator {
        foreach ($line in (& $adb devices)) {
            if ($line -match '^(emulator-\d+)\s+device$') {
                $serial = $Matches[1]
                if ($name -in @(& $adb -s $serial emu avd name)) { return $serial }
            }
        }
    }
    $device = Find-FoodWiseEmulator
    if (!$device) {
        Write-Host 'Starting the FoodWise emulator...'
        Start-Process -FilePath $emulator -ArgumentList @('-avd',$name)
    }
    $deadline = (Get-Date).AddMinutes(6)
    do {
        Start-Sleep -Seconds 3
        $device = Find-FoodWiseEmulator
        if ($device -and ((& $adb -s $device shell getprop sys.boot_completed) -eq '1')) { break }
        if ((Get-Date) -gt $deadline) { throw 'Emulator did not finish booting within six minutes.' }
    } while ($true)
    & $adb -s $device install -r $apk
    Confirm-FoodWiseExit 'APK installation'
    & $adb -s $device shell am start -n 'am.foodwise.app/.MainActivity'
    Confirm-FoodWiseExit 'Starting FoodWise'
} finally {
    Pop-Location
}
