<div align="center">

# ESP32 DC Motor Speed Regulation

**PID speed control of a DC motor with an ESP32, driven from a smartphone over Bluetooth Low Energy.**

![ESP32](https://img.shields.io/badge/ESP32-E7352C?style=for-the-badge&logo=espressif&logoColor=white)
![Arduino](https://img.shields.io/badge/Arduino-00878F?style=for-the-badge&logo=arduino&logoColor=white)
![C++](https://img.shields.io/badge/C++-00599C?style=for-the-badge&logo=cplusplus&logoColor=white)
![Bluetooth LE](https://img.shields.io/badge/Bluetooth%20LE-0082FC?style=for-the-badge&logo=bluetooth&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-00A8E8?style=for-the-badge)
![LaTeX](https://img.shields.io/badge/LaTeX-008080?style=for-the-badge&logo=latex&logoColor=white)

</div>

---

## Table of contents

- [Overview](#overview)
- [Features](#features)
- [System architecture](#system-architecture)
- [Hardware](#hardware)
- [Software stack](#software-stack)
- [Repository structure](#repository-structure)
- [Control strategy](#control-strategy)
- [BLE interface](#ble-interface)
- [Getting started](#getting-started)
- [Usage](#usage)
- [Experimental evaluation](#experimental-evaluation)
- [Screenshots](#screenshots)
- [Roadmap](#roadmap)
- [Documentation](#documentation)
- [Authors](#authors)
- [License](#license)

---

## Overview

This project implements a **closed-loop speed regulator for a DC motor**. An ESP32 reads the motor encoder, computes the speed, runs a **PID controller**, and drives the motor through a **PWM** signal. A **Flutter** mobile app connects to the ESP32 over **Bluetooth Low Energy (BLE)** to start and stop the motor, choose the control mode, set the target speed, tune the PID gains, and plot the response in real time.

It was developed as a group project for the *Introduction to Embedded Systems* course at ENSET Douala, and is the basis of the article *"Design and Experimental Evaluation of an ESP32-Based Smartphone-Controlled PID System for DC Motor Speed Regulation"*.

> [!NOTE]
> The ESP32 was chosen for its dual-core MCU, hardware PWM (LEDC) and pulse counting, and built-in BLE, which removes the need for an external Bluetooth module.

## Features

- **Open-loop** and **closed-loop (PID)** operating modes
- **PID speed regulation** using encoder feedback
- **PWM** motor drive with direction control
- **BLE** link between the smartphone and the ESP32 (low power, no extra hardware)
- Mobile app with **start/stop**, **setpoint control**, **live speed chart**, and **PID gain tuning**
- Object-oriented Arduino C++ firmware (separate classes for motor, encoder, PID, and BLE)
- Full project report with UML diagrams and component justification

## System architecture

```mermaid
flowchart LR
    A[Flutter app<br/>Android] <-- BLE / GATT --> B[ESP32 DevKit]
    B -- PWM + IN1/IN2 --> C[Motor driver]
    C --> D[DC motor JGY370]
    D -- quadrature pulses --> E[Encoder]
    E --> B
```

| Block | Role |
|---|---|
| **Smartphone app** | User interface: commands, PID gains, live plots |
| **ESP32** | BLE server, encoder reading, PID loop, PWM generation |
| **Motor driver** | Power stage between the ESP32 logic and the motor |
| **DC motor + encoder** | Plant and speed feedback sensor |

## Hardware

| Component | Details |
|---|---|
| Microcontroller | ESP32 DevKit, 38 pins |
| Motor | JGY370 DC gear motor with encoder |
| Motor driver | TB6612FNG or L298N (PWM + IN1/IN2 interface) |
| Power supply | Dedicated motor supply matched to the motor rating |
| Passive parts | Filtering capacitors, breadboard, Dupont wires, toggle switch |

> [!WARNING]
> The **DRV8825** is a *stepper* motor driver and is not suitable for a brushed DC motor. Use a DC H-bridge driver, and never power the motor from the ESP32's 3.3 V / 5 V pins.

### Wiring

| Driver / sensor pin | ESP32 |
|---|---|
| PWMA / ENA | GPIO 25 |
| AIN1 / IN1 | GPIO 26 |
| AIN2 / IN2 | GPIO 27 |
| STBY | 3V3 |
| Logic VCC | 3V3 |
| VM | Motor supply (+), through the toggle switch |
| GND | Common GND (motor supply + ESP32) |
| Encoder A / B | GPIO 32 / 33 |
| Encoder VCC / GND | 3V3 / GND |

> [!IMPORTANT]
> The motor supply and the ESP32 **must share a common ground**.

## Software stack

| Layer | Technology |
|---|---|
| Firmware | Arduino C++ (object-oriented), Arduino IDE 2.x, ESP32 Arduino core (2.x or 3.x) |
| Mobile app | Flutter / Dart |
| State management | Riverpod |
| BLE | `flutter_blue_plus` |
| Charts | `fl_chart` |
| Permissions | `permission_handler` |
| Report | LaTeX (Overleaf) |

## Repository structure

```text
esp32-dc-motor-speed-regulation/
├── MotorControl/           # ESP32 firmware (Arduino C++)
├── esp32_motor_app/        # Flutter mobile application
├── rapport group 4 SE.pdf  # Project report
└── .gitignore
```

## Control strategy

The controller computes the PWM duty cycle from the speed error $e(t) = \omega_{ref}(t) - \omega(t)$:

$$
u(t) = K_p\,e(t) + K_i \int_0^t e(\tau)\,d\tau + K_d \frac{de(t)}{dt}
$$

| Parameter | Description | Value |
|---|---|---|
| $K_p$ | Proportional gain | `TODO` |
| $K_i$ | Integral gain | `TODO` |
| $K_d$ | Derivative gain | `TODO` |
| Sampling period | PID loop period | `TODO` ms |
| PWM frequency / resolution | LEDC configuration | `TODO` kHz / `TODO` bits |

Speed is estimated from the encoder pulse count over each sampling period. The output is saturated to the valid duty-cycle range, and anti-windup is applied to the integral term (`TODO`: confirm this matches your implementation).

In **open-loop** mode the duty cycle is set directly from the setpoint, without feedback, which serves as the baseline for the experimental comparison.

## BLE interface

The ESP32 acts as a GATT server and the phone as the client.

**Device name:** `ESP32-DC-Motor`

| Role | Properties | UUID |
|---|---|---|
| Service | n/a | `4fafc201-1fb5-459e-8fcc-c5c9c331914b` |
| Command | Write | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| State | Notify | `beb5483e-36e1-4688-b7f5-ea07361b26a9` |

### Commands (ASCII text)

| Command | Effect |
|---|---|
| `START` / `STOP` | Start or stop the motor |
| `MODE:OPEN` / `MODE:CLOSED` | Open-loop or closed-loop (PID) mode |
| `SP:<rpm>` | Set the speed setpoint in rpm |
| `KP:<v>` / `KI:<v>` / `KD:<v>` | Set the PID gains |

### State frame (8 bytes, little-endian)

| Bytes | Content |
|---|---|
| 0-1 | Setpoint (int16, rpm × 10) |
| 2-3 | Measured speed (int16, rpm × 10) |
| 4-5 | Duty cycle (int16, % × 10) |
| 6 | Running (0/1) |
| 7 | Mode (0 = open loop, 1 = closed loop) |

Decoding in Dart:

```dart
final b = ByteData.sublistView(Uint8List.fromList(value));
final setpoint = b.getInt16(0, Endian.little) / 10.0;
final measured = b.getInt16(2, Endian.little) / 10.0;
final duty     = b.getInt16(4, Endian.little) / 10.0;
final running  = value[6] == 1;
final closed   = value[7] == 1;
```

## Getting started

### Prerequisites

- Arduino IDE 2.x with the **esp32 by Espressif Systems** board package (core 2.x or 3.x)
- Flutter SDK (stable channel) and an Android device with BLE
- The circuit wired as described in [Wiring](#wiring)

### 1. Flash the firmware

```bash
git clone https://github.com/darixsamani/esp32-dc-motor-speed-regulation.git
cd esp32-dc-motor-speed-regulation
```

1. Open `MotorControl/MotorControl.ino` in the Arduino IDE.
2. Select the board **ESP32 Dev Module** and the correct serial port.
3. If you get a "Sketch too big" error, set **Tools > Partition Scheme > Huge APP**.
4. Click **Upload**, then open the serial monitor at **115200 baud**.

> [!TIP]
> Before the first run, check `ENCODER_PPR_MOTOR`, `GEAR_RATIO` and `MAX_RPM` in `Config.h`. Turn the output shaft by hand for exactly one revolution and read `count` in the serial monitor: it must equal `COUNTS_PER_REV`.

### 2. Run the mobile app

```bash
cd esp32_motor_app
flutter pub get
flutter run
```

> [!IMPORTANT]
> On Android 12+ the app needs the **Nearby devices** (Bluetooth scan/connect) permission. On Android 11 and below it needs **Location** permission to scan for BLE devices.

## Usage

1. Power the circuit and the ESP32.
2. Open the app and grant the Bluetooth permissions.
3. Scan and connect to `ESP32-DC-Motor`.
4. Choose the mode (`MODE:OPEN` or `MODE:CLOSED`). Select closed loop to enable the PID regulation.
5. Set the target speed (`SP:<rpm>`), adjust the PID gains if needed, then send `START`.
6. Watch the live response chart. Send `STOP` to halt the motor.

## Experimental evaluation

The controller was evaluated on the real setup, comparing open-loop and closed-loop behavior:

| Metric | Open loop | Closed loop (PID) |
|---|---|---|
| Rise time | `TODO` | `TODO` |
| Overshoot | `TODO` | `TODO` |
| Settling time | `TODO` | `TODO` |
| Steady-state error | `TODO` | `TODO` |
| BLE command latency | `TODO` | `TODO` |

## Screenshots

| App home | Live speed chart | PID tuning |
|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Chart](docs/screenshots/chart.png) | ![PID](docs/screenshots/pid.png) |

> [!TIP]
> Create a `docs/screenshots/` folder, add your images and a photo of the hardware setup, then update the paths above.

## Roadmap

- [ ] Auto-tuning (Ziegler–Nichols or relay method)
- [ ] Data logging and CSV export from the app
- [ ] iOS support
- [ ] Position control mode

## Documentation

The full report (architecture, UML diagrams, component choices, results) is available here: [rapport group 4 SE.pdf](./rapport%20group%204%20SE.pdf).

## Authors

Group project, ENSET Douala, supervised by **Prof. GAMOM NGOUNOU EWO Roland Christian**.

| Name | GitHub |
|---|---|
| SAMANI SIEWE Darix | [@darixsamani](https://github.com/darixsamani) |
| MBANG MBAH Joseph Rodrigue |  |
| AMINA NGOUH Fatimat |  |
| NTYAM ONDO Floriane Sherisia |  |
| KOMBOU Didier Jonas |  |

## License

This projet is under the MIT License; see the [LICECNE](./LICENCE) file
