# Focus Tracker - Guide d'Installation

Application mobile Flutter de suivi de concentration avec agent PC et capteur ESP32.

## 🎯 Fonctionnalités

- **Application Flutter** pour Android avec 4 pages principales :

  - Login/Register avec Firebase Auth
  - Dashboard avec indicateurs de concentration
  - Définition d'objectifs de session
  - Statistiques détaillées

- **Agent Python** pour détecter :

  - Activité clavier/souris
  - Sites web distrayants
  - Envoi des données vers Firebase

- **ESP32** avec capteur PIR pour :
  - Détection de présence physique
  - Envoi automatique des données

## 📱 Installation Application Flutter

### Prérequis

- Flutter SDK (>=3.0)
- Android Studio / VS Code
- Un compte Firebase

### Configuration

1. **Cloner le projet** :

   ```bash
   git clone <repository-url>
   cd focus_tracker
   ```

2. **Installer les dépendances** :

   ```bash
   flutter pub get
   ```

3. **Configurer Firebase** :

   - Créer un projet sur [Firebase Console](https://console.firebase.google.com/)
   - Activer Authentication et Firestore Database
   - Télécharger le fichier de configuration Android (`google-services.json`)
   - Placer le fichier dans `android/app/`

4. **Configurer Firebase Options** :

   - Exécuter `flutterfire configure` dans le projet
   - Mettre à jour `lib/firebase_options.dart` avec vos clés

5. **Lancer l'application** :
   ```bash
   flutter run
   ```

## 💻 Installation Agent PC

### Prérequis

- Python 3.8+
- Windows (pour la détection de fenêtres)

### Installation

1. **Naviguer vers le dossier de l'agent** :

   ```bash
   cd pc_agent
   ```

2. **Installer les dépendances** :

   ```bash
   pip install -r requirements.txt
   ```

3. **Configurer Firebase** :

   - Télécharger la clé de service depuis Firebase Console
   - Renommer en `firebase_config.json`
   - Placer dans le dossier `pc_agent/`

4. **Lancer l'agent** :
   ```bash
   python activity_tracker.py
   ```

## 🔧 Installation ESP32

### Matériel requis

- ESP32 (ESP32-DevKitC ou similaire)
- Capteur PIR (HC-SR501 ou similaire)
- Câbles de connexion

### Configuration

1. **Brancher le capteur** :

   - VCC → 3.3V de l'ESP32
   - GND → GND de l'ESP32
   - OUT → GPIO4 de l'ESP32

2. **Configurer le code** :

   - Ouvrir `esp32/pir_sensor.ino`
   - Modifier les constantes :
     ```cpp
     const char* ssid = "VOTRE_SSID_WIFI";
     const char* password = "VOTRE_MOT_DE_PASSE";
     const char* firebase_url = "https://votre-projet.firebaseio.com/sensor_data.json";
     const char* firebase_secret = "VOTRE_SECRET_FIREBASE";
     String user_id = "votre_id_utilisateur";
     ```

3. **Installer les bibliothèques Arduino** :

   - Installer `ArduinoJson`, `WiFi`, `NTPClient`

4. **Uploader le code** :
   - Connecter l'ESP32 via USB
   - Sélectionner la bonne carte dans Arduino IDE
   - Uploader le sketch

## 🗂️ Structure du Projet

```
focus_tracker/
├── lib/
│   ├── models/          # Modèles de données (User, FocusSession, SensorData)
│   ├── pages/           # Pages de l'application Flutter
│   ├── services/        # Services Firebase
│   ├── widgets/         # Widgets réutilisables
│   ├── main.dart        # Point d'entrée
│   └── firebase_options.dart
├── pc_agent/
│   ├── activity_tracker.py  # Script principal de l'agent
│   ├── requirements.txt     # Dépendances Python
│   └── firebase_config.json # Configuration Firebase (à créer)
├── esp32/
│   └── pir_sensor.ino       # Code Arduino pour ESP32
└── README.md
```

## 🔥 Configuration Firebase

### Collections Firestore

- `users` : Informations utilisateur
- `focus_sessions` : Sessions de concentration
- `sensor_data` : Données des capteurs

### Règles de sécurité

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /focus_sessions/{sessionId} {
      allow read, write: if request.auth != null;
    }
    match /sensor_data/{dataId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 🚀 Utilisation

1. **Démarrer l'ESP32** : Alimentez le capteur de présence
2. **Lancer l'agent PC** : Exécutez le script Python
3. **Ouvrir l'application mobile** : Connectez-vous et commencez à tracker

## 📊 Fonctionnement

1. **Détection de présence** : L'ESP32 envoie l'état du capteur PIR
2. **Surveillance PC** : L'agent Python détecte l'activité et les sites
3. **Analyse mobile** : L'application Flutter affiche les indicateurs
4. **Stockage** : Toutes les données sont centralisées dans Firebase

## 🛠️ Dépannage

### Problèmes courants

- **Erreur Firebase** : Vérifiez la configuration et les clés
- **Agent Python** : Installez pywin32 pour Windows
- **ESP32** : Vérifiez les connexions et le Wi-Fi

### Logs et debug

- Application Flutter : Console de développement
- Agent Python : Terminal de commande
- ESP32 : Moniteur série Arduino

## 📝 Notes

- L'agent Python nécessite des droits d'administrateur pour détecter les fenêtres
- L'ESP32 doit être sur le même Wi-Fi que le PC pour une meilleure synchronisation
- Les données sont envoyées toutes les 10 secondes pour économiser la batterie

## 🤝 Contribuer

1. Fork le projet
2. Créer une branche de fonctionnalité
3. Commit les changements
4. Push vers la branche
5. Créer une Pull Request

## 📄 Licence

Ce projet est sous licence MIT.
