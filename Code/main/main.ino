#include <Wire.h>
#include "LiquidCrystal_I2C.h"
#include "si5351.h"

// Pin definitions
// Rotary Encoder Pins
const int ENCODER_A = 2;
const int ENCODER_B = 3;
const int ENCODER_SW = 4; 

// Tuning Steps
const float COARSE_STEP = 100000.0;
const float FINE_STEP = 1000.0;

// Variables
volatile long encoderPos = 0;
long lastEncoderPos = 0;

float frequency = 20000000.0; // Starting frequency in Hz
bool isFineTuning = false; // Tuning mode state

// Button Debounce variables
int lastButtonState = HIGH;
unsigned long lastDebounceTime = 0;
const unsigned long debounceDelay = 50; // milliseconds

// Si5351 object
Si5351 si5351;

// LCD object (Address 0x27 is common for I2C LCDs, 16 columns, 2 rows)
LiquidCrystal_I2C lcd(0x27, 16, 2);

// Interrupt Service Routine for rotary encoder
void handleEncoder() {
  int a = digitalRead(ENCODER_A);
  int b = digitalRead(ENCODER_B);
  
  if (a == b) {
    encoderPos++;
  } else {
    encoderPos--;
  }
}

void setup() {
  // Configure pins
  pinMode(ENCODER_A, INPUT_PULLUP);
  pinMode(ENCODER_B, INPUT_PULLUP);
  pinMode(ENCODER_SW, INPUT_PULLUP);

  // Attach interrupt to pin A
  attachInterrupt(digitalPinToInterrupt(ENCODER_A), handleEncoder, CHANGE);

  // Initialize I2C bus
  Wire.begin();

  // Initialize LCD
  lcd.init();
  lcd.backlight();
  lcd.print("Si5351 Init...");
  
  // Initialize Si5351
  si5351.init(SI5351_CRYSTAL_LOAD_10PF, 0, 0);
  
  // Set initial frequency
  // Etherkit library uses units of 0.01 Hz, so we multiply by 100
  si5351.set_freq(frequency * 100ULL, SI5351_CLK0);

  delay(1500);
  lcd.clear();
  updateDisplay();
}

void loop() {
  // --- 1. Handle Button Press (Mode Switching) ---
  int reading = digitalRead(ENCODER_SW);

  if (reading != lastButtonState) {
    lastDebounceTime = millis();
  }

  if ((millis() - lastDebounceTime) > debounceDelay) {
    static int confirmedButtonState = HIGH;
    if (reading != confirmedButtonState) {
      confirmedButtonState = reading;
      if (confirmedButtonState == LOW) {
        isFineTuning = !isFineTuning;
        updateDisplay();
      }
    }
  }
  lastButtonState = reading;

  // --- 2. Handle Rotary Encoder (Frequency Adjustment) ---
  if (encoderPos != lastEncoderPos) {
    long delta = encoderPos - lastEncoderPos;
    
    float currentStep = isFineTuning ? FINE_STEP : COARSE_STEP;
    frequency += (float)delta * currentStep;

    // Constraints (Si5351 range is roughly 8kHz to 160MHz, 
    // but we keep it within a safe/useful range)
    if (frequency < 20000000.0) frequency = 20000000.0;
    if (frequency > 30000000.0) frequency = 30000000.0;

    lastEncoderPos = encoderPos;

    // Update Si5351 output
    si5351.set_freq(frequency * 100ULL, SI5351_CLK0);

    // Update LCD
    updateDisplay();
  }
}

void updateDisplay() {
  lcd.setCursor(0, 0);
  lcd.print("Freq:           "); 
  lcd.setCursor(0, 0);
  lcd.print(frequency / 1000000.0, 3);
  lcd.print(" MHz");
  
  lcd.setCursor(0, 1);
  lcd.print("Mode:           "); 
  lcd.setCursor(0, 1);
  if (isFineTuning) {
    lcd.print("Fine Tuning");
  } else {
    lcd.print("Coarse Tuning");
  }
}
