#pragma once
#include <Arduino.h>
#include "Config.h"

// Régulateur PID avec anti-windup (limitation de l'intégrale),
// dérivée sur la mesure et "bias" (pré-compensation / feedforward).
class PIDController {
 public:
  PIDController(float kp, float ki, float kd, float outMin, float outMax)
      : kp_(kp), ki_(ki), kd_(kd), outMin_(outMin), outMax_(outMax) {}

  void setKp(float v) { kp_ = v; }
  void setKi(float v) { ki_ = v; }
  void setKd(float v) { kd_ = v; }
  float getKp() const { return kp_; }
  float getKi() const { return ki_; }
  float getKd() const { return kd_; }

  void reset() {
    integral_ = 0.0f;
    prevPv_ = 0.0f;
    hasPrev_ = false;
  }

  float compute(float setpoint, float measure, float dt, float bias = 0.0f) {
    float error = setpoint - measure;
    integral_ += ki_ * error * dt;
    integral_ = clampf(integral_, outMin_ - bias, outMax_ - bias);  // anti-windup

    float derivative = 0.0f;
    if (hasPrev_ && dt > 0.0f) derivative = -kd_ * (measure - prevPv_) / dt;
    prevPv_ = measure;
    hasPrev_ = true;

    return clampf(bias + kp_ * error + integral_ + derivative, outMin_, outMax_);
  }

 private:
  float kp_, ki_, kd_;
  float outMin_, outMax_;
  float integral_ = 0.0f;
  float prevPv_ = 0.0f;
  bool hasPrev_ = false;
};
