#include "Encoder.h"
#include "driver/gpio.h"

// Interruption de l'encodeur : tout le code est dans UNE seule fonction IRAM
void IRAM_ATTR Encoder::isr(void* arg) {
  Encoder* e = static_cast<Encoder*>(arg);
  uint8_t a = (uint8_t)gpio_get_level((gpio_num_t)e->pinA_);
  uint8_t b = (uint8_t)gpio_get_level((gpio_num_t)e->pinB_);
  int8_t step = (int8_t)((e->prevB_ ^ a) - (e->prevA_ ^ b));  // +1, -1 ou 0
  e->prevA_ = a;
  e->prevB_ = b;
  e->count_ = e->count_ + step;
}