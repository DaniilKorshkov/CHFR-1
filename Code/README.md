## Hardware

- Arduino Nano Every
- Rotary Encoder (Incremental with Push Button)
- Si5351 Clock Module (I2C)
- I2C LCD Display

## Wiring

| Component | Pin | Arduino Nano Every Pin |
| :--- | :--- | :--- | 
| **Rotary Encoder** | Pin A (CLK) | D2 |
| | Pin B (DT) | D3 |
| | SW (Button) | **D4** |
| | VCC | 5V |
| | GND | GND |
| **I2C LCD** | SDA | A4 |
| | SCL | A5 |
| | VCC | 5V |
| | GND | GND |
| **Si5351 Module** | SDA | A4 |
| | SCL | A5 |
| | VCC | 3.3V |
| | GND | GND |


## Usage

1.  To flash board with firmware, connect the appropriate board with a USB cable and run the platform-specific script:
    - **Linux**: `bash Code/INSTALL.sh`
    - **macOS**: `bash Code/INSTALL_mac.sh`
    - **Windows**: `powershell Code/INSTALL.ps1`

    The script installs necessary dependencies (like `arduino-cli`), compiles `main/main.ino`, and flashes it to the connected Arduino Nano Every board.
