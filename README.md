# Temperature Measurement and Display System — AVR128DB48

This project implements a **temperature and analog signal-measurement system** using the **AVR128DB48 microcontroller** and its built-in **12-bit ADC**. The system reads analog voltages from:

- a **variable resistor (trimpot)** and  
- an **MCP9700A temperature sensor**

The measured analog voltages are converted to digital values, then displayed over serial in **binary, hexadecimal, and decimal formats**. For the MCP9700A input, the ADC readings are additionally converted to **degrees Celsius** and displayed.

This project was completed for **ESE 280 — Sensors with ADC**.

---

## 🧠 System Features

✔ Uses the AVR128DB48 onboard **12-bit ADC**  
✔ Converts & displays ADC output as:
- Binary  
- Hexadecimal  
- Decimal  

✔ Interfaces with **MCP9700A temperature sensor**  
✔ Converts ADC reading into **Celsius temperature**  
✔ Includes **Power-On Self-Test splash screen**  
✔ Serial output via **USART3 (TX on PB0)**  

---

## 📂 Project Tasks

### **Task 1 — Power-On Self Test (POST)**  
📄 `post.asm`  
Displays a startup/home screen to verify LCD / serial output.

---

### **Task 2 — Analog Voltage Measurement (ADC Signal Conversion)**  
📄 `adc_sgnl_conv.asm`

- ADC configured in **single-conversion mode**
- Internal **2.5 V reference**
- Reads **AIN11 (PE3)** connected to a **trimpot divider**
- Displays ADC result in:
  - Binary  
  - Hex  
  - Decimal  

---

### **Task 3 — MCP9700A Temperature Sensor Voltage Measurement**  
📄 `adc_meas.asm`

- Reads **sensor output voltage**
- Displays ADC value in multiple formats
- Used as the basis for temperature calculation

---

### **Task 4 — Celsius Temperature Display**  
📄 `temp_sensor.asm`

- Converts ADC value → millivolts
- Applies MCP9700A conversion: 10 mV / °C with 500 mV offset

- Outputs **temperature in °C (decimal)**

---

## 🛠 Hardware & Tools

- **AVR128DB48 microcontroller**
- MCP9700A temperature sensor  
- Trimpot voltage divider
- USART serial terminal
- Microchip Studio / AVR assembler
- ModelSim / Serial terminal viewer (as applicable)

---

## 🔢 ADC & Math Overview

- Resolution: **12-bit**
- Reference: **2.5 V internal**
- MCP9700A output: VOUT ≈ 500 mV + (10 mV × °C)

  
ADC values are converted to:

- Binary → bit-by-bit print  
- Hexadecimal → nibble-converted  
- Decimal → Binary-to-BCD routine  
- Temperature → scaled & offset-corrected  

---

## 📁 Suggested Repo Structure
/src
├── post_home.asm
├── ADC_sgnl_conv.asm
├── ADC_MCP9700A.asm
├── temp_meas.asm
/docs
└── (project report pdf, if applicable)
README.md

---

## 👤 Arafat Farouque
ESE 280 — Sensors with ADC  

---

## ✅ Future Improvements (optional ideas)

- Add °F output
- Display running average
- Log data over UART
- OLED / LCD display module

---


