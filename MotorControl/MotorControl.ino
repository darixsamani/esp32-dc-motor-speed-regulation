// ============================================================
//  Commande et régulation de vitesse d'un moteur DC (ESP32)
//  Pilotage par smartphone en BLE - boucle ouverte / fermée
//  Carte : ESP32 Dev Module - Arduino IDE 2.x
// ============================================================
#include "Config.h"
#include "MotorDriver.h"
#include "Encoder.h"
#include "PIDController.h"
#include "SpeedController.h"
#include "BleInterface.h"

MotorDriver   motor(Config::PIN_PWM, Config::PIN_IN1, Config::PIN_IN2, Config::PIN_STBY);
Encoder       encoder(Config::PIN_ENC_A, Config::PIN_ENC_B, Config::COUNTS_PER_REV, Config::ENCODER_INVERT);
PIDController pid(Config::DEFAULT_KP, Config::DEFAULT_KI, Config::DEFAULT_KD, 0.0f, Config::MAX_DUTY);
SpeedController controller(motor, encoder, pid);
BleInterface  ble;

static uint32_t lastDebugMs = 0;

void setup() {
  Serial.begin(115200);
  motor.begin();
  encoder.begin();
  controller.begin();
  ble.begin(Config::BLE_NAME);
  Serial.println("Systeme pret. Connecte-toi a : " + String(Config::BLE_NAME));
}

void loop() {
  controller.update();     // régulation : indépendante du Bluetooth
  ble.service(controller); // commandes reçues + envoi de l'état

  if (millis() - lastDebugMs >= 500) {
    lastDebugMs = millis();
    Serial.printf("run=%d mode=%s SP=%.1f PV=%.1f duty=%.1f%% count=%ld BLE=%d\n",
                  controller.isRunning(),
                  controller.getMode() == ControlMode::CLOSED_LOOP ? "FERMEE" : "OUVERTE",
                  controller.getSetpoint(), controller.getMeasured(), controller.getDuty(),
                  (long)controller.getEncoderCount(), ble.isConnected());
  }
  delay(1);
}
