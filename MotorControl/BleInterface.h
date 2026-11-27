#pragma once
#include <Arduino.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include "Config.h"
#include "SpeedController.h"

// Interface Bluetooth Low Energy (serveur GATT).
//  - Caractéristique CMD    (écriture)     : commandes texte
//  - Caractéristique STATUS (notification) : 8 octets binaires
class BleInterface {
 public:
  void begin(const char* name) {
    cmdQueue_ = xQueueCreate(Config::CMD_QUEUE_LEN, Config::CMD_MAX_LEN);

    BLEDevice::init(name);
    server_ = BLEDevice::createServer();
    server_->setCallbacks(new ServerCallbacks(this));

    BLEService* service = server_->createService(Config::SERVICE_UUID);

    BLECharacteristic* cmdChar = service->createCharacteristic(
        Config::CMD_CHAR_UUID,
        BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR);
    cmdChar->setCallbacks(new CommandCallbacks(cmdQueue_));

    statusChar_ = service->createCharacteristic(
        Config::STATUS_CHAR_UUID,
        BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY);
    statusChar_->addDescriptor(new BLE2902());

    service->start();

    BLEAdvertising* adv = BLEDevice::getAdvertising();
    adv->addServiceUUID(Config::SERVICE_UUID);
    adv->setScanResponse(true);
    BLEDevice::startAdvertising();
  }

  // À appeler dans loop() : exécute les commandes reçues et envoie l'état
  void service(SpeedController& ctrl) {
    char buf[Config::CMD_MAX_LEN];
    while (xQueueReceive(cmdQueue_, buf, 0) == pdTRUE) {
      buf[Config::CMD_MAX_LEN - 1] = '\0';
      processCommand(String(buf), ctrl);
    }

    if (restartAdv_ && (int32_t)(millis() - restartAt_) >= 0) {
      restartAdv_ = false;
      BLEDevice::startAdvertising();  // redevient visible après une déconnexion
    }

    if (connected_ && millis() - lastNotify_ >= Config::STATUS_PERIOD_MS) {
      lastNotify_ = millis();
      sendStatus(ctrl);
    }
  }

  bool isConnected() const { return connected_; }

 private:
  // ---- Callbacks ----
  class ServerCallbacks : public BLEServerCallbacks {
   public:
    explicit ServerCallbacks(BleInterface* owner) : owner_(owner) {}
    void onConnect(BLEServer*) override { owner_->connected_ = true; }
    void onDisconnect(BLEServer*) override {
      owner_->connected_ = false;
      owner_->restartAdv_ = true;
      owner_->restartAt_ = millis() + 300;
    }
   private:
    BleInterface* owner_;
  };

  class CommandCallbacks : public BLECharacteristicCallbacks {
   public:
    explicit CommandCallbacks(QueueHandle_t q) : queue_(q) {}
    void onWrite(BLECharacteristic* c) override {
      auto v = c->getValue();
      char item[Config::CMD_MAX_LEN];
      size_t n = v.length();
      if (n >= Config::CMD_MAX_LEN) n = Config::CMD_MAX_LEN - 1;
      for (size_t i = 0; i < n; i++) item[i] = (char)v[i];
      item[n] = '\0';
      xQueueSend(queue_, item, 0);
    }
   private:
    QueueHandle_t queue_;
  };

  // ---- Commandes ----
  void processCommand(String cmd, SpeedController& ctrl) {
    cmd.trim();
    cmd.toUpperCase();

    if (cmd == "START") {
      ctrl.start();
    } else if (cmd == "STOP") {
      ctrl.stop();
    } else if (cmd == "MODE:OPEN") {
      ctrl.setMode(ControlMode::OPEN_LOOP);
    } else if (cmd == "MODE:CLOSED") {
      ctrl.setMode(ControlMode::CLOSED_LOOP);
    } else {
      int idx = cmd.indexOf(':');
      if (idx <= 0) return;
      String key = cmd.substring(0, idx);
      float val = cmd.substring(idx + 1).toFloat();
      if (key == "SP") ctrl.setSetpoint(val);
      else if (key == "KP") ctrl.pid().setKp(val);
      else if (key == "KI") ctrl.pid().setKi(val);
      else if (key == "KD") ctrl.pid().setKd(val);
    }
  }

  // ---- Etat : 8 octets, little-endian ----
  // [0..1] consigne (int16, tr/min x10)  [2..3] vitesse mesurée (int16, x10)
  // [4..5] rapport cyclique (int16, % x10)  [6] marche (0/1)  [7] mode (0=ouverte, 1=fermée)
  static void put16(uint8_t* p, float value) {
    int16_t v = (int16_t)lroundf(clampf(value * 10.0f, -32768.0f, 32767.0f));
    p[0] = (uint8_t)(v & 0xFF);
    p[1] = (uint8_t)((v >> 8) & 0xFF);
  }

  void sendStatus(SpeedController& ctrl) {
    uint8_t p[8];
    put16(&p[0], ctrl.getSetpoint());
    put16(&p[2], ctrl.getMeasured());
    put16(&p[4], ctrl.getDuty());
    p[6] = ctrl.isRunning() ? 1 : 0;
    p[7] = (ctrl.getMode() == ControlMode::CLOSED_LOOP) ? 1 : 0;
    statusChar_->setValue(p, sizeof(p));
    statusChar_->notify();
  }

  BLEServer* server_ = nullptr;
  BLECharacteristic* statusChar_ = nullptr;
  QueueHandle_t cmdQueue_ = nullptr;
  volatile bool connected_ = false;
  volatile bool restartAdv_ = false;
  volatile uint32_t restartAt_ = 0;
  uint32_t lastNotify_ = 0;
};
