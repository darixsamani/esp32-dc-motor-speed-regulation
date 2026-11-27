# MotorControl : ESP32 + moteur DC + BLE

## Arduino IDE 2.x
1. Gestionnaire de cartes : installer **esp32 by Espressif Systems** (core 2.x ou 3.x, les deux sont gérés).
2. Carte : **ESP32 Dev Module**. Si "Sketch too big" : Tools > Partition Scheme > *Huge APP*.
3. Ouvrir `MotorControl.ino`, téléverser, ouvrir le moniteur série à 115200 bauds.

## Câblage (driver PWM + IN1/IN2 : TB6612FNG, L298N...)
| Driver | ESP32 |
|---|---|
| PWMA / ENA | GPIO 25 |
| AIN1 / IN1 | GPIO 26 |
| AIN2 / IN2 | GPIO 27 |
| STBY | 3V3 |
| VCC logique | 3V3 |
| VM | + alimentation moteur (via interrupteur) |
| GND | GND commun (alim moteur + ESP32) |
| Encodeur A / B | GPIO 32 / 33 |
| Encodeur VCC / GND | 3V3 / GND |

## Paramètres à vérifier dans Config.h
`ENCODER_PPR_MOTOR`, `GEAR_RATIO`, `MAX_RPM`.
Calibration : tourner l'arbre de sortie d'UN tour à la main et lire `count` dans le moniteur série ;
cette valeur doit être égale à `COUNTS_PER_REV`.

## Protocole BLE
Nom : `ESP32-DC-Motor`

| Rôle | UUID |
|---|---|
| Service | 4fafc201-1fb5-459e-8fcc-c5c9c331914b |
| Commande (Write) | beb5483e-36e1-4688-b7f5-ea07361b26a8 |
| Etat (Notify) | beb5483e-36e1-4688-b7f5-ea07361b26a9 |

Commandes (texte ASCII) : `START`, `STOP`, `MODE:OPEN`, `MODE:CLOSED`, `SP:<tr/min>`, `KP:<v>`, `KI:<v>`, `KD:<v>`

Etat (8 octets, little-endian) :
| Octets | Contenu |
|---|---|
| 0-1 | consigne (int16, tr/min x 10) |
| 2-3 | vitesse mesurée (int16, tr/min x 10) |
| 4-5 | rapport cyclique (int16, % x 10) |
| 6 | marche (0/1) |
| 7 | mode (0 = ouverte, 1 = fermée) |

Décodage Dart (Flutter) :
```dart
final b = ByteData.sublistView(Uint8List.fromList(value));
final setpoint = b.getInt16(0, Endian.little) / 10.0;
final measured = b.getInt16(2, Endian.little) / 10.0;
final duty     = b.getInt16(4, Endian.little) / 10.0;
final running  = value[6] == 1;
final closed   = value[7] == 1;
```
