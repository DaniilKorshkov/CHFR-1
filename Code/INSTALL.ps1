# Check if arduino-cli is in the PATH
if (Get-Command arduino-cli -ErrorAction SilentlyContinue) {
    $arduinoCliPath = (Get-Command arduino-cli).Source
    Write-Host "arduino-cli is already installed: $arduinoCliPath"
} else {
    Write-Host "arduino-cli not found. Attempting to download..."
    try {
        # Get latest version from GitHub API
        $apiResponse = Invoke-RestMethod -Uri "https://api.github.com/repos/arduino/arduino-cli/releases/latest"
        $version = $apiResponse.tag_name.TrimStart('v')
        $downloadUrl = "https://downloads.arduino.cc/arduino-cli/arduino-cli_${version}_Windows_64bit.zip"
        
        Write-Host "Downloading version $version from $downloadUrl..."
        $zipFile = Join-Path $PWD "arduino-cli.zip"
        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipFile
        
        Write-Host "Extracting..."
        $extractPath = Join-Path $PWD "arduino-cli_temp"
        Expand-Archive -Path $zipFile -DestinationPath $extractPath -Force
        
        $arduinoCliExe = Join-Path $extractPath "arduino-cli.exe"
        if (Test-Path $arduinoCliExe) {
            # Move to current directory for easy access
            Move-Item -Path $arduinoCliExe -Destination (Join-Path $PWD "arduino-cli.exe") -Force
            $arduinoCliPath = Join-Path $PWD "arduino-cli.exe"
            Write-Host "arduino-cli installed to $(Get-Location)\arduino-cli.exe"
        } else {
            throw "Could not find arduino-cli.exe in extracted files."
        }
        
        Remove-Item $zipFile
        Remove-Item -Recurse -Force $extractPath
    } catch {
        Write-Error "Failed to install arduino-cli automatically: $_"
        Write-Host "Please download arduino-cli manually from https://arduino.github.io/arduino-cli/latest/installation/ and add it to your PATH."
        exit 1
    }
}

# Function to run arduino-cli
function run-arduino-cli {
    & $arduinoCliPath @args
}

# 3. Configure arduino-cli
Write-Host "Checking arduino-cli configuration..."
$configOutput = run-arduino-cli config init 2>&1
if ($LASTEXITCODE -ne 0 -and $configOutput -notmatch "already exists") {
    Write-Error "Error configuring arduino-cli: $configOutput"
    exit 1
}
Write-Host "arduino-cli configured successfully."

# 4. Ensure megaavr core is installed
Write-Host "Checking/Installing Arduino megaavr Boards core..."
run-arduino-cli core install arduino:megaavr

# 5. Compile main.ino
Write-Host "Compiling main.ino..."
run-arduino-cli compile --fqbn arduino:megaavr:nona4809 main/

# 6. Detect and Flash
Write-Host "Detecting Arduino Nano Every port..."
$boardList = run-arduino-cli board list
$port = $boardList | Select-String -Pattern "COM\d+" | ForEach-Object { 
    $line = $_.ToString().Trim()
    $parts = $line -split "\s+"
    $parts[0] 
} | Select-Object -First 1

if (-not $port) {
    Write-Error "Error: Could not automatically detect Arduino Nano Every (COM port). Please connect it and try again."
    exit 1
}

Write-Host "Found device on $port. Uploading..."
run-arduino-cli upload -p $port --fqbn arduino:megaavr:nona4809 main/

Write-Host "Done! Successfully compiled and flashed main.ino to Arduino Nano Every."
