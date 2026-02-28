# CCTVGopro — GoPro Hero 3 en caméra de surveillance

Stream live de ta GoPro Hero 3 vers une page web, visible sur iPhone.
Fonctionne sur **Windows**, **macOS** et **Raspberry Pi Zero 2W**.

---

## Architecture

La GoPro crée toujours son propre réseau WiFi — elle ne peut pas rejoindre
ta box. Un serveur relais est obligatoire avec deux interfaces réseau.

```
GoPro (WiFi 10.5.5.9)
        ↕ WiFi
   [Serveur relais]
        ↕ Ethernet
   Freebox/Box
        ↕ WiFi
      iPhone  →  http://IP_SERVEUR:8080
```

| Phase | Serveur relais | WiFi | Ethernet |
|---|---|---|---|
| Test | PC Windows | Carte WiFi → GoPro | Port RJ45 → Freebox |
| Test (Mac) | MacBook M2 | WiFi → GoPro | Adaptateur USB-C → Freebox |
| Production | Pi Zero 2W | WiFi intégré → GoPro | Adaptateur micro USB OTG → Freebox |

---

## Avertissement USB

> La GoPro Hero 3 branchée en USB = accès fichiers SD uniquement.
> **Le WiFi est obligatoire pour le stream live.**

---

## Prérequis logiciels

### Windows
```powershell
winget install Gyan.FFmpeg
winget install Python.Python.3
# curl est inclus dans Windows 10/11
```

### macOS
```bash
brew install ffmpeg
# python3 et curl sont déjà présents
```

### Raspberry Pi Zero 2W (Raspberry Pi OS)
```bash
sudo apt update && sudo apt install -y ffmpeg python3
```

---

## Connexion réseau (avant de lancer)

1. Allume la GoPro → menu WiFi → mode **"GoPro App"**
2. Note le nom du réseau (ex: `GPXXXXXXXX`) et son mot de passe WiFi
3. Connecte le **WiFi du serveur** au réseau GoPro
4. Vérifie que l'**Ethernet est bien connecté** à ta box
5. Trouve l'IP Ethernet du serveur :

**Windows :**
```cmd
ipconfig
# cherche "Carte Ethernet" → "Adresse IPv4"
```

**macOS / Pi :**
```bash
ipconfig getifaddr en0    # ou en1, eth0 selon l'interface
# ou
ifconfig | grep "inet " | grep -v 127.0.0.1
```

---

## Lancer le stream

### Windows

```cmd
start_stream.bat
```

Edite d'abord `start_stream.bat` et renseigne ton mot de passe GoPro.

### macOS / Pi

```bash
chmod +x start_stream.sh
./start_stream.sh
```

Edite d'abord `start_stream.sh` et renseigne ton mot de passe GoPro.

---

## Regarder sur iPhone

Ouvre **Safari** sur l'iPhone → `http://IP_DU_SERVEUR:8080`

L'IP à utiliser est l'IP **Ethernet** du serveur relais (pas l'IP GoPro).

---

## Caractéristiques du stream

| Paramètre | Valeur |
|---|---|
| Résolution | 432 × 240 (preview WiFi GoPro) |
| Format | HLS (.m3u8) |
| Latence | 5-15 secondes |
| Enregistrement SD | La GoPro continue d'enregistrer en HD simultanément |
| Compatibilité | Safari iOS (natif), Chrome/Firefox (via hls.js) |

---

## Dépannage

**La GoPro ne répond pas :**
```bash
ping 10.5.5.9
```

**FFmpeg perd le stream :** les scripts relancent automatiquement FFmpeg
toutes les 3 secondes si la connexion est perdue.

**L'iPhone ne trouve pas la page :** vérifie que l'iPhone est bien sur le
WiFi de ta box (pas sur le réseau GoPro), et que l'IP utilisée est
l'IP Ethernet du serveur (pas 10.5.5.x).

---

## Matériel à acheter

### Pour le test (si besoin)

| Article | Prix | Note |
|---|---|---|
| Câble Ethernet RJ45 | ~3€ | PC Windows → Freebox |
| Adaptateur USB-C Ethernet | ~10€ | Si test sur MacBook |

### Pour la production (Pi Zero 2W)

| Article | Prix | Lien |
|---|---|---|
| Kit Pi Zero 2W (board + alim + boîtier) | ~45€ | [monraspberry.com](https://monraspberry.com/en/product/starter-kit-raspberry-pi-zero-2-w/) |
| Adaptateur micro USB OTG → Ethernet | ~8€ | [Amazon.fr](https://www.amazon.fr/s?k=micro+usb+otg+ethernet+raspberry+pi) |
| MicroSD 32GB (GoPro) | ~7€ | [Amazon.fr](https://www.amazon.fr/s?k=microsd+32gb+class+10) |
| Battery eliminator GoPro Hero 3 | ~10€ | AliExpress : "GoPro Hero 3 battery eliminator" |
| **Total production** | **~70€** | |

> Comparateur Pi Zero 2W : [idealo.fr](https://www.idealo.fr/prix/201674823/raspberry-pi-zero-2-w.html)

---

## Roadmap

- [x] Solution Windows (test)
- [x] Solution macOS (test)
- [ ] Migration Raspberry Pi Zero 2W (production 24/7)
- [ ] Alertes mouvement
- [ ] Accès distant via Tailscale
