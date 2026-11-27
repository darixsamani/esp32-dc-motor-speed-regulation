#pragma once
#include <Arduino.h>
#include "Config.h"

// Pilote un moteur DC via un pont en H "PWM + IN1/IN2"
// (TB6612FNG, L298N, ...). Sens avant : IN1=HIGH, IN2=LOW.
class MotorDriver {
 public:
  MotorDriver(uint8_t pwmPin, uint8_t in1Pin, uint8_t in2Pin, int8_t stbyPin = -1)
      : pwmPin_(pwmPin), in1_(in1Pin), in2_(in2Pin), stby_(stbyPin) {}

  void begin() {
    pinMode(in1_, OUTPUT);
    pinMode(in2_, OUTPUT);
    if (stby_ >= 0) {
      pinMode(stby_, OUTPUT);
      digitalWrite(stby_, HIGH);
    }
#if ESP_ARDUINO_VERSION_MAJOR >= 3
    ledcAttach(pwmPin_, Config::PWM_FREQ_HZ, Config::PWM_BITS);
#else
    ledcSetup(Config::PWM_CHANNEL, Config::PWM_FREQ_HZ, Config::PWM_BITS);
    ledcAttachPin(pwmPin_, Config::PWM_CHANNEL);
#endif
    stop();
  }

  // Rapport cyclique en % : -100..+100 (négatif = marche arrière)
  void setDuty(float percent) {
    percent = clampf(percent, -100.0f, 100.0f);
    if (percent >= 0.0f) {
      digitalWrite(in1_, HIGH);
      digitalWrite(in2_, LOW);
    } else {
      digitalWrite(in1_, LOW);
      digitalWrite(in2_, HIGH);
      percent = -percent;
    }
    const uint32_t maxVal = (1UL << Config::PWM_BITS) - 1;
    writePwm((uint32_t)(percent * maxVal / 100.0f + 0.5f));
  }

  // Arrêt en roue libre
  void stop() {
    digitalWrite(in1_, LOW);
    digitalWrite(in2_, LOW);
    writePwm(0);
  }

 private:
  void writePwm(uint32_t value) {
#if ESP_ARDUINO_VERSION_MAJOR >= 3
    ledcWrite(pwmPin_, value);
#else
    ledcWrite(Config::PWM_CHANNEL, value);
#endif
  }

  uint8_t pwmPin_, in1_, in2_;
  int8_t stby_;
};
