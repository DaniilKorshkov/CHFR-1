## Hardware

- Arduino Nano
- Rotary Encoder (Incremental with Push Button)
- Si5351 Clock Module (I2C)
- I2C LCD Display

## Wiring

| Component | Pin | Arduino Nano Pin |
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

1.  To flash board with firmware, connect Nano board with USB cable and run INSTALL.sh script. It installs curl if not installed, installs arduino-cli if not installed, compiles main/main.ino and flashes it to connected Nano board
