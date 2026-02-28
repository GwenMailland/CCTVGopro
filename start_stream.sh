#!/bin/bash

# =============================================
# CCTVGopro - Script de stream macOS / Pi
# =============================================
# Edite GOPRO_PASS avec ton mot de passe WiFi GoPro

GOPRO_IP="10.5.5.9"
GOPRO_PASS="ton_mot_de_passe_ici"
PORT=8080
OUT_DIR="/tmp/cctv_stream"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Creer le dossier et copier le HTML
mkdir -p "$OUT_DIR"
cp "$SCRIPT_DIR/index.html" "$OUT_DIR/index.html"

echo ""
echo " CCTVGopro - Demarrage..."
echo " ========================"

# Trouver l'IP non-GoPro (Ethernet ou tethering)
# Ignore 127.x, 10.5.5.x et les IPs link-local 169.254.x
ETH_IP=""
while IFS= read -r line; do
    ip=$(echo "$line" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}')
    if [[ $ip != 127.* && $ip != 10.5.5.* && $ip != 169.254.* && -n $ip ]]; then
        ETH_IP="$ip"
        break
    fi
done < <(ifconfig 2>/dev/null | grep "inet " || ip addr show 2>/dev/null | grep "inet ")

if [[ -z "$ETH_IP" ]]; then
    echo " ERREUR : Aucune IP reseau trouvee (hors GoPro)."
    echo " Verifie le cable Ethernet ou la connexion reseau."
    exit 1
fi

echo " IP serveur : http://$ETH_IP:$PORT"
echo ""

# Activer le stream sur la GoPro
echo " Activation du stream GoPro..."
curl -s "http://$GOPRO_IP/camera/PV?t=$GOPRO_PASS&p=%02" > /dev/null

# Keepalive UDP en arriere-plan (empeche la GoPro de s'endormir)
(while true; do
    echo "_GPHD_:0:0:2:" > /dev/udp/"$GOPRO_IP"/8554 2>/dev/null
    sleep 2
done) &
KEEPALIVE_PID=$!

# Serveur HTTP en arriere-plan
(cd "$OUT_DIR" && python3 -m http.server $PORT 2>/dev/null) &
HTTP_PID=$!

# Nettoyage a l'arret (Ctrl+C)
cleanup() {
    echo ""
    echo " Arret..."
    kill $KEEPALIVE_PID $HTTP_PID 2>/dev/null
    exit 0
}
trap cleanup SIGINT SIGTERM

echo " Ouvre sur iPhone : http://$ETH_IP:$PORT"
echo " Ctrl+C pour arreter"
echo ""

# Boucle FFmpeg avec redemarrage automatique
while true; do
    echo " [$(date '+%H:%M:%S')] Connexion au stream GoPro..."
    ffmpeg -fflags nobuffer \
        -i "http://$GOPRO_IP:8080/live/amba.m3u8" \
        -c:v copy \
        -c:a aac -b:a 96k \
        -f hls \
        -hls_time 2 \
        -hls_list_size 10 \
        -hls_flags delete_segments \
        "$OUT_DIR/gopro.m3u8" 2>/dev/null

    echo " [$(date '+%H:%M:%S')] Stream perdu. Redemarrage dans 3s..."
    sleep 3
done
