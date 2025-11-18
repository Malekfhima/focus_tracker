/*
 * ESP32 Focus Tracker - Capteur de présence PIR
 * Envoie les données de présence vers Firebase via Wi-Fi
 */

#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#include <NTPClient.h>
#include <WiFiUdp.h>

// Configuration Wi-Fi
const char* ssid = "VOTRE_SSID_WIFI";
const char* password = "VOTRE_MOT_DE_PASSE";

// Configuration Firebase
const char* firebase_url = "https://votre-projet.firebaseio.com/sensor_data.json";
const char* firebase_secret = "VOTRE_SECRET_FIREBASE";

// Configuration capteur PIR
const int PIR_SENSOR_PIN = 4;  // GPIO4 pour le capteur PIR
const int LED_PIN = 2;         // LED intégrée pour le statut

// Variables
bool is_present = false;
bool last_presence_state = false;
unsigned long last_send_time = 0;
const unsigned long SEND_INTERVAL = 10000; // Envoyer toutes les 10 secondes

// Configuration NTP pour l'heure
WiFiUDP ntpUDP;
NTPClient timeClient(ntpUDP, "pool.ntp.org", 0, 60000);

// ID utilisateur (à configurer selon l'utilisateur)
String user_id = "test_user_123";

void setup() {
  Serial.begin(115200);
  
  // Configuration des pins
  pinMode(PIR_SENSOR_PIN, INPUT);
  pinMode(LED_PIN, OUTPUT);
  
  // Démarrage LED
  digitalWrite(LED_PIN, HIGH);
  
  Serial.println("🚀 ESP32 Focus Tracker - Démarrage...");
  
  // Connexion Wi-Fi
  connectWiFi();
  
  // Configuration du client NTP
  timeClient.begin();
  
  // Démarrage réussi
  digitalWrite(LED_PIN, LOW);
  Serial.println("✅ Système prêt");
}

void loop() {
  // Mettre à jour l'heure
  timeClient.update();
  
  // Lire le capteur PIR
  int pir_value = digitalRead(PIR_SENSOR_PIN);
  is_present = (pir_value == HIGH);
  
  // LED indique la présence
  digitalWrite(LED_PIN, is_present ? HIGH : LOW);
  
  // Envoyer les données si l'état a changé ou à intervalle régulier
  unsigned long current_time = millis();
  if (is_present != last_presence_state || (current_time - last_send_time) > SEND_INTERVAL) {
    sendSensorData();
    last_presence_state = is_present;
    last_send_time = current_time;
  }
  
  // Petite pause pour éviter la surcharge
  delay(1000);
}

void connectWiFi() {
  Serial.print("🔗 Connexion au Wi-Fi...");
  
  WiFi.begin(ssid, password);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n✅ Wi-Fi connecté!");
    Serial.print("📡 IP: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n❌ Erreur de connexion Wi-Fi");
    // Redémarrer si pas de connexion
    ESP.restart();
  }
}

void sendSensorData() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("❌ Wi-Fi déconnecté, impossible d'envoyer les données");
    return;
  }
  
  // Créer le document JSON
  StaticJsonDocument<200> doc;
  
  // Timestamp actuel
  String timestamp = timeClient.getFormattedTime();
  
  doc["userId"] = user_id;
  doc["timestamp"] = timestamp;
  doc["isPresent"] = is_present;
  doc["sensorType"] = "PIR";
  doc["deviceId"] = WiFi.macAddress();
  
  // Sérialiser en JSON
  String json_string;
  serializeJson(doc, json_string);
  
  // Envoyer vers Firebase
  HTTPClient http;
  
  // Ajouter le secret Firebase pour l'authentification
  String url = String(firebase_url) + "?auth=" + String(firebase_secret);
  
  http.begin(url);
  http.addHeader("Content-Type", "application/json");
  
  Serial.print("📤 Envoi des données: ");
  Serial.println(json_string);
  
  int httpCode = http.POST(json_string);
  
  if (httpCode > 0) {
    Serial.printf("✅ Données envoyées, code: %d\n", httpCode);
    if (httpCode == HTTP_CODE_OK) {
      String payload = http.getString();
      Serial.println("📥 Réponse: " + payload);
    }
  } else {
    Serial.printf("❌ Erreur envoi: %s\n", http.errorToString(httpCode).c_str());
  }
  
  http.end();
}

// Fonction pour gérer la reconnexion Wi-Fi
void checkWiFiConnection() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("🔌 Wi-Fi déconnecté, tentative de reconnexion...");
    connectWiFi();
  }
}

// Fonction pour obtenir le timestamp complet
String getTimestamp() {
  unsigned long epochTime = timeClient.getEpochTime();
  struct tm *ptm = localtime(&epochTime);
  
  String timestamp = "";
  timestamp += String(ptm->tm_year + 1900);
  timestamp += "-";
  timestamp += String(ptm->tm_mon + 1);
  timestamp += "-";
  timestamp += String(ptm->tm_mday);
  timestamp += "T";
  timestamp += String(ptm->tm_hour);
  timestamp += ":";
  timestamp += String(ptm->tm_min);
  timestamp += ":";
  timestamp += String(ptm->tm_sec);
  timestamp += "Z";
  
  return timestamp;
}
