#pragma once
#include <Arduino.h>
#include "Config.h"
#include "MotorDriver.h"
#include "Encoder.h"
#include "PIDController.h"

enum class ControlMode : uint8_t { OPEN_LOOP = 0, CLOSED_LOOP = 1 };

// Orchestre moteur + encodeur + PID. Fonctionne de façon AUTONOME :
// la connexion/déconnexion Bluetooth n'a aucun effet sur la régulation.
class SpeedController {
 public:
  SpeedController(MotorDriver& motor, Encoder& encoder, PIDController& pid)
      : motor_(motor), encoder_(encoder), pid_(pid) {}

  void begin() {
    lastMs_ = millis();
    pid_.reset();
    motor_.stop();
  }

  // À appeler dans loop() le plus souvent possible
  void update() {
    uint32_t now = millis();
    uint32_t elapsed = now - lastMs_;
    if (elapsed < Config::CONTROL_PERIOD_MS) return;
    lastMs_ = now;

    encoder_.update(elapsed);
    measuredRpm_ = fabsf(encoder_.getRpm());
    float dt = (float)elapsed / 1000.0f;

    if (!running_) {
      duty_ = 0.0f;
      pid_.reset();
      motor_.stop();
      return;
    }

    // Boucle ouverte : le rapport cyclique est proportionnel à la consigne
    float feedForward = setpointRpm_ / Config::MAX_RPM * 100.0f;
    if (mode_ == ControlMode::OPEN_LOOP) {
      duty_ = feedForward;
    } else {
      duty_ = pid_.compute(setpointRpm_, measuredRpm_, dt, feedForward);
    }
    duty_ = clampf(duty_, 0.0f, Config::MAX_DUTY);
    motor_.setDuty(duty_);
  }

  void start() { pid_.reset(); running_ = true; }
  void stop()  { running_ = false; }

  void setMode(ControlMode m) {
    if (m != mode_) pid_.reset();
    mode_ = m;
  }

  void setSetpoint(float rpm) { setpointRpm_ = clampf(rpm, 0.0f, Config::MAX_RPM); }

  bool isRunning() const { return running_; }
  ControlMode getMode() const { return mode_; }
  float getSetpoint() const { return setpointRpm_; }
  float getMeasured() const { return measuredRpm_; }
  float getDuty() const { return duty_; }
  PIDController& pid() { return pid_; }
  int32_t getEncoderCount() const { return encoder_.getCount(); }

 private:
  MotorDriver& motor_;
  Encoder& encoder_;
  PIDController& pid_;

  ControlMode mode_ = ControlMode::CLOSED_LOOP;
  bool running_ = false;           // le moteur démarre à l'arrêt (sécurité)
  float setpointRpm_ = 0.0f;
  float measuredRpm_ = 0.0f;
  float duty_ = 0.0f;
  uint32_t lastMs_ = 0;
};
