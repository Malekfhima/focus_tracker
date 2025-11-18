#!/usr/bin/env python3
"""
Agent PC pour le suivi de concentration
Détecte l'activité clavier/souris et les sites web distrayants
Envoie les données vers Firebase
"""

import time
import json
import threading
from datetime import datetime
from pynput import keyboard, mouse
import firebase_admin
from firebase_admin import credentials, firestore
import psutil
import webbrowser
from urllib.parse import urlparse
import requests

class ActivityTracker:
    def __init__(self, firebase_config_path="firebase_config.json"):
        """Initialise le tracker d'activité"""
        self.user_id = None  # Sera défini après connexion
        self.last_activity_time = time.time()
        self.current_site = None
        self.is_active = True
        self.distraction_sites = [
            'facebook.com', 'youtube.com', 'instagram.com', 'twitter.com',
            'tiktok.com', 'reddit.com', 'netflix.com', 'twitch.tv',
            'discord.com', 'telegram.org'
        ]
        
        # Configuration Firebase
        self.setup_firebase(firebase_config_path)
        
        # Démarrer les listeners
        self.setup_listeners()
        
        print("🚀 Activity Tracker démarré")
    
    def setup_firebase(self, config_path):
        """Configure la connexion Firebase"""
        try:
            cred = credentials.Certificate(config_path)
            firebase_admin.initialize_app(cred)
            self.db = firestore.client()
            print("✅ Firebase connecté")
        except Exception as e:
            print(f"❌ Erreur Firebase: {e}")
            self.db = None
    
    def setup_listeners(self):
        """Configure les listeners clavier/souris"""
        # Listener clavier
        self.keyboard_listener = keyboard.Listener(
            on_press=self.on_keyboard_activity
        )
        
        # Listener souris
        self.mouse_listener = mouse.Listener(
            on_move=self.on_mouse_activity,
            on_click=self.on_mouse_activity,
            on_scroll=self.on_mouse_activity
        )
        
        # Démarrer les listeners
        self.keyboard_listener.start()
        self.mouse_listener.start()
        
        print("📊 Listeners clavier/souris démarrés")
    
    def on_keyboard_activity(self, key):
        """Appelé lors d'une activité clavier"""
        self.last_activity_time = time.time()
        self.is_active = True
        self.check_and_send_data()
    
    def on_mouse_activity(self, *args):
        """Appelé lors d'une activité souris"""
        self.last_activity_time = time.time()
        self.is_active = True
        self.check_and_send_data()
    
    def get_active_window_title(self):
        """Récupère le titre de la fenêtre active"""
        try:
            import win32gui
            window = win32gui.GetForegroundWindow()
            return win32gui.GetWindowText(window)
        except ImportError:
            return "Unknown"
        except Exception:
            return "Unknown"
    
    def get_current_site(self):
        """Détecte le site web actuellement visité"""
        try:
            # Cette fonction nécessite une implémentation plus complexe
            # Pour l'instant, on utilise une approche simple
            window_title = self.get_active_window_title().lower()
            
            for site in self.distraction_sites:
                if site in window_title:
                    return site
            
            return None
        except Exception as e:
            print(f"Erreur détection site: {e}")
            return None
    
    def is_distracting_site(self, site):
        """Vérifie si le site est distrayant"""
        if not site:
            return False
        return site in self.distraction_sites
    
    def check_and_send_data(self):
        """Vérifie l'état et envoie les données à Firebase"""
        if not self.db or not self.user_id:
            return
        
        current_time = time.time()
        time_since_activity = current_time - self.last_activity_time
        
        # Si pas d'activité depuis 30 secondes
        if time_since_activity > 30:
            self.is_active = False
        
        # Détecter le site actuel
        current_site = self.get_current_site()
        is_distracting = self.is_distracting_site(current_site)
        
        # Préparer les données
        sensor_data = {
            'userId': self.user_id,
            'timestamp': datetime.now().isoformat(),
            'isPresent': True,  # Sera mis à jour par le capteur ESP32
            'isKeyboardActive': self.is_active,
            'isMouseActive': self.is_active,
            'currentSite': current_site,
            'isDistractingSite': is_distracting
        }
        
        # Envoyer à Firebase
        try:
            self.db.collection('sensor_data').add(sensor_data)
            print(f"📤 Données envoyées: {sensor_data}")
        except Exception as e:
            print(f"❌ Erreur envoi données: {e}")
    
    def set_user_id(self, user_id):
        """Définit l'ID utilisateur"""
        self.user_id = user_id
        print(f"👤 Utilisateur défini: {user_id}")
    
    def start_monitoring(self):
        """Démarre la surveillance continue"""
        print("🔍 Démarrage de la surveillance...")
        
        try:
            while True:
                # Envoyer les données toutes les 10 secondes
                self.check_and_send_data()
                time.sleep(10)
        except KeyboardInterrupt:
            print("\n👋 Arrêt du tracker")
        finally:
            self.cleanup()
    
    def cleanup(self):
        """Nettoie les ressources"""
        try:
            self.keyboard_listener.stop()
            self.mouse_listener.stop()
            print("🧹 Nettoyage terminé")
        except Exception as e:
            print(f"Erreur nettoyage: {e}")

def main():
    """Point d'entrée principal"""
    print("=" * 50)
    print("🎯 FOCUS TRACKER - Agent PC")
    print("=" * 50)
    
    # Créer le tracker
    tracker = ActivityTracker()
    
    # Pour l'instant, utiliser un ID utilisateur fixe
    # En production, cela viendra de l'application mobile
    tracker.set_user_id("test_user_123")
    
    # Démarrer la surveillance
    tracker.start_monitoring()

if __name__ == "__main__":
    main()
