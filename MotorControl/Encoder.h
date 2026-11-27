#pragma once
#include <Arduino.h>
#include "driver/gpio.h"
#include "Config.h"

// Encodeur en quadrature, décodage x4 par interruptions (A et B).
class Encoder {
 public:
  Encoder(uint8_t pinA, uint8_t pinB, float countsPerRev, bool invert = false)
      : pinA_(pinA), pinB_(pinB), countsPerRev_(countsPerRev), invert_(invert) {}

  void begin() {
    pinMode(pinA_, INPUT_PULLUP);
    pinMode(pinB_, INPUT_PULLUP);
    prevA_ = digitalRead(pinA_);
    prevB_ = digitalRead(pinB_);
    attachInterruptArg(digitalPinToInterrupt(pinA_), &Encoder::isr, this, CHANGE);
    attachInterruptArg(digitalPinToInterrupt(pinB_), &Encoder::isr, this, CHANGE);
  }

  // À appeler périodiquement avec le temps écoulé (ms) : calcule la vitesse en tr/min
  void update(uint32_t dtMs) {
    if (dtMs == 0) return;
    int32_t c = count_;
    int32_t delta = c - lastCount_;
    lastCount_ = c;
    float raw = ((float)delta / countsPerRev_) * (60000.0f / (float)dtMs);
    if (invert_) raw = -raw;
    rpm_ = Config::RPM_FILTER_ALPHA * raw + (1.0f - Config::RPM_FILTER_ALPHA) * rpm_;
  }

  float getRpm() const { return rpm_; }
  int32_t getCount() const { return count_; }

 private:
  static void IRAM_ATTR isr(void* arg);
  // static void IRAM_ATTR isr(void* arg) { static_cast<Encoder*>(arg)->handle(); }

  // void IRAM_ATTR handle() {
  //   uint8_t a = (uint8_t)gpio_get_level((gpio_num_t)pinA_);
  //   uint8_t b = (uint8_t)gpio_get_level((gpio_num_t)pinB_);
  //   int8_t step = (int8_t)((prevB_ ^ a) - (prevA_ ^ b));  // +1, -1 ou 0
  //   prevA_ = a;
  //   prevB_ = b;
  //   count_ = count_ + step;
  // }

  uint8_t pinA_, pinB_;
  float countsPerRev_;
  bool invert_;
  volatile uint8_t prevA_ = 0, prevB_ = 0;
  volatile int32_t count_ = 0;
  int32_t lastCount_ = 0;
  float rpm_ = 0.0f;
};
