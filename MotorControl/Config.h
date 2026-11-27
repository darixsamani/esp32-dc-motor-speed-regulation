#pragma once
#include <Arduino.h>

// ============================================================
//  Config.h : tous les paramètres du projet (à adapter)
// ============================================================
namespace Config {

// ---------- Broches (ESP32 DevKit 38 broches) ----------
constexpr uint8_t PIN_PWM   = 25;   // PWMA / ENA du driver
constexpr uint8_t PIN_IN1   = 26;   // AIN1 / IN1
constexpr uint8_t PIN_IN2   = 27;   // AIN2 / IN2
constexpr int8_t  PIN_STBY  = -1;   // -1 = non utilisée (relier STBY au 3V3)
constexpr uint8_t PIN_ENC_A = 32;   // Encodeur canal A (3,3 V !)
constexpr uint8_t PIN_ENC_B = 33;   // Encodeur canal B (3,3 V !)

// ---------- PWM ----------
constexpr uint32_t PWM_FREQ_HZ = 20000;  // 20 kHz : inaudible
constexpr uint8_t  PWM_BITS    = 10;     // 0..1023
constexpr uint8_t  PWM_CHANNEL = 0;      // utilisé seulement avec le core ESP32 2.x

// ---------- Encodeur (A VERIFIER SUR TON MOTEUR) ----------
constexpr float ENCODER_PPR_MOTOR = 11.0f;  // impulsions/tour d'UN canal, côté moteur
constexpr float GEAR_RATIO        = 30.0f;  // rapport de réduction du réducteur
constexpr float COUNTS_PER_REV    = ENCODER_PPR_MOTOR * 4.0f * GEAR_RATIO; // décodage x4
constexpr bool  ENCODER_INVERT    = false;  // true si la vitesse mesurée est négative
constexpr float RPM_FILTER_ALPHA  = 0.4f;   // filtre passe-bas (0..1, 1 = pas de filtre)

// ---------- Régulation ----------
constexpr uint32_t CONTROL_PERIOD_MS = 50;     // période de la boucle (20 Hz)
constexpr float    MAX_RPM           = 100.0f; // vitesse max de l'arbre de sortie (à 100 % PWM)
constexpr float    MAX_DUTY          = 100.0f; // limite du rapport cyclique (%)
constexpr float    DEFAULT_KP        = 0.20f;  // % par tr/min
constexpr float    DEFAULT_KI        = 0.60f;  // % par (tr/min . s)
constexpr float    DEFAULT_KD        = 0.00f;

// ---------- Bluetooth Low Energy ----------
constexpr const char* BLE_NAME         = "ESP32-DC-Motor";
constexpr const char* SERVICE_UUID     = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
constexpr const char* CMD_CHAR_UUID    = "beb5483e-36e1-4688-b7f5-ea07361b26a8"; // écriture
constexpr const char* STATUS_CHAR_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a9"; // notification
constexpr uint32_t STATUS_PERIOD_MS    = 200;
constexpr size_t   CMD_MAX_LEN         = 24;
constexpr size_t   CMD_QUEUE_LEN       = 8;

}  // namespace Config

inline float clampf(float v, float lo, float hi) {
  return v < lo ? lo : (v > hi ? hi : v);
}
