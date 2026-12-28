#!/usr/bin/env bash
# Sobe tudo de uma vez no Linux:
#   - MediaMTX (servidor RTSP local em 127.0.0.1:8554)
#   - ffmpeg (envia a webcam do PC para rtsp://127.0.0.1:8554/webcam)
#   - adb reverse tcp:8554 tcp:8554 (leva a webcam ao celular pelo cabo USB)
#   - gnirehtet (internet USB reversa do PC para o celular)
#   - scrcpy (espelhamento de tela do celular)
#
# Uso:
#   ./tools/iniciar-celular-linux.sh [opcoes] [-- opcoes-extras-do-scrcpy]
#
# Opcoes:
#   -s, --serial <id>       Serial ADB (auto-detectado se houver so 1 aparelho)
#   --video-dev <dev>       Dispositivo de webcam (padrao: /dev/video0)
#   --size <LxA>            Resolucao da webcam (padrao: 1280x720)
#   --fps <n>               Taxa de quadros (padrao: 30)
#   --dns <ip[,ip2]>        DNS do gnirehtet (padrao: automatico; com --vpn-conf usa DNS do .conf)
#   --vpn-conf <arquivo>    Isola SOMENTE o celular em ProtonVPN (WireGuard) via Docker,
#                           sem precisar ligar a VPN no computador
#   --no-webcam             Nao inicia MediaMTX, ffmpeg nem adb reverse tcp:8554
#   --no-internet           Nao inicia gnirehtet
#   --no-scrcpy             Nao abre a janela do scrcpy (fica rodando ate Ctrl+C)
#   -h, --help              Mostra esta ajuda
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
VPN_IMAGE="android-optimizer-gnirehtet-vpn:local"
VPN_CONTAINER="android-optimizer-gnirehtet-vpn"
VPN_BUILD_DIR="$SCRIPT_DIR/gnirehtet-vpn"

SCRCPY_VER="5.2"
SCRCPY_DIR="${SCRCPY_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/scrcpy/scrcpy-linux-x86_64-v${SCRCPY_VER}}"
GNIREHTET_DIR="${GNIREHTET_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/gnirehtet/gnirehtet-rust-linux64}"
WEBCAM_DIR="${WEBCAM_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/android-webcam}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/android-optimizer"

ADB="${ADB:-$SCRCPY_DIR/adb}"
SCRCPY="${SCRCPY:-$SCRCPY_DIR/scrcpy}"
GNIREHTET="${GNIREHTET:-$GNIREHTET_DIR/gnirehtet}"
MEDIAMTX="${MEDIAMTX:-$WEBCAM_DIR/mediamtx}"
MEDIAMTX_CFG="${MEDIAMTX_CFG:-$WEBCAM_DIR/mediamtx.yml}"

SERIAL=""
VIDEO_DEV="${VIDEO_DEV:-/dev/video0}"
VIDEO_SIZE="${VIDEO_SIZE:-1280x720}"
VIDEO_FPS="${VIDEO_FPS:-30}"
GNIREHTET_DNS="${GNIREHTET_DNS:-}"
VPN_CONF="${VPN_CONF:-}"
USE_WEBCAM=1
USE_INTERNET=1
USE_SCRCPY=1
SCRCPY_ARGS=()

usage() {
    sed -n '2,23p' "$0" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -s|--serial)
            SERIAL="${2:-}"
            shift 2
            ;;
        --video-dev)
            VIDEO_DEV="${2:-}"
            shift 2
            ;;
        --size)
            VIDEO_SIZE="${2:-}"
            shift 2
            ;;
        --fps)
            VIDEO_FPS="${2:-}"
            shift 2
            ;;
        --dns)
            GNIREHTET_DNS="${2:-}"
            shift 2
            ;;
        --vpn-conf)
            VPN_CONF="${2:-}"
            shift 2
            ;;
        --no-webcam)
            USE_WEBCAM=0
            shift
            ;;
        --no-internet)
            USE_INTERNET=0
            shift
            ;;
        --no-scrcpy)
            USE_SCRCPY=0
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            SCRCPY_ARGS=("$@")
            break
            ;;
        *)
            echo "Opcao desconhecida: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

# Fallback para adb/scrcpy/gnirehtet no PATH se nao estiverem em ~/.local/share
[[ -x "$ADB" ]] || ADB="$(command -v adb || true)"
[[ -x "$SCRCPY" ]] || SCRCPY="$(command -v scrcpy || true)"
[[ -x "$GNIREHTET" ]] || GNIREHTET="$(command -v gnirehtet || true)"

if [[ -z "$ADB" || ! -x "$ADB" ]]; then
    echo "ERRO: adb nao encontrado (esperado em $SCRCPY_DIR/adb ou no PATH)." >&2
    exit 1
fi
export ADB

if [[ "$USE_SCRCPY" -eq 1 && ( -z "$SCRCPY" || ! -x "$SCRCPY" ) ]]; then
    echo "ERRO: scrcpy nao encontrado. Rode ./tools/espelhar-tela-linux.sh uma vez para baixar." >&2
    exit 1
fi

if [[ "$USE_INTERNET" -eq 1 && ( -z "$GNIREHTET" || ! -x "$GNIREHTET" ) ]]; then
    echo "ERRO: gnirehtet nao encontrado em $GNIREHTET_DIR ou no PATH." >&2
    exit 1
fi

if [[ "$USE_INTERNET" -eq 1 && -n "$VPN_CONF" ]]; then
    command -v docker >/dev/null 2>&1 || { echo "ERRO: docker nao encontrado (necessario para --vpn-conf)." >&2; exit 1; }
    [[ -f "$VPN_CONF" ]] || { echo "ERRO: arquivo WireGuard '$VPN_CONF' nao encontrado." >&2; exit 1; }
    VPN_CONF="$(readlink -f "$VPN_CONF")"
    [[ -d "$VPN_BUILD_DIR" ]] || { echo "ERRO: pasta '$VPN_BUILD_DIR' nao encontrada." >&2; exit 1; }
fi

if [[ "$USE_WEBCAM" -eq 1 ]]; then
    command -v ffmpeg >/dev/null 2>&1 || { echo "ERRO: ffmpeg nao instalado." >&2; exit 1; }
    [[ -x "$MEDIAMTX" ]] || { echo "ERRO: mediamtx nao encontrado em $MEDIAMTX." >&2; exit 1; }
    [[ -f "$MEDIAMTX_CFG" ]] || { echo "ERRO: mediamtx.yml nao encontrado em $MEDIAMTX_CFG." >&2; exit 1; }
    [[ -e "$VIDEO_DEV" ]] || { echo "ERRO: dispositivo de webcam $VIDEO_DEV nao existe." >&2; exit 1; }
fi

# Descobre serial ADB quando nao informado
if [[ -z "$SERIAL" ]]; then
    mapfile -t DEVICES < <("$ADB" devices | awk 'NR>1 && $2=="device" {print $1}')
    if [[ "${#DEVICES[@]}" -eq 0 ]]; then
        echo "ERRO: nenhum aparelho Android autorizado encontrado via adb." >&2
        exit 1
    elif [[ "${#DEVICES[@]}" -gt 1 ]]; then
        echo "ERRO: mais de um aparelho conectado (${DEVICES[*]}). Use --serial <id>." >&2
        exit 1
    fi
    SERIAL="${DEVICES[0]}"
fi

mkdir -p "$STATE_DIR"

PIDS=()
ADDED_RTSP_REVERSE=0
STARTED_VPN_CONTAINER=0
STARTED_GNIREHTET_CLIENT=0
CLEANING=0

port_open() {
    local host="$1" port="$2"
    python3 - "$host" "$port" <<'PY' >/dev/null 2>&1
import socket, sys
s = socket.socket()
s.settimeout(0.5)
try:
    s.connect((sys.argv[1], int(sys.argv[2])))
    sys.exit(0)
except OSError:
    sys.exit(1)
finally:
    s.close()
PY
}

cleanup() {
    [[ "$CLEANING" -eq 1 ]] && return
    CLEANING=1
    echo
    echo "[*] Encerrando processos iniciados por este script..."
    for ((i=${#PIDS[@]}-1; i>=0; i--)); do
        pid="${PIDS[$i]}"
        if kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null || true
        fi
    done
    sleep 0.5
    for ((i=${#PIDS[@]}-1; i>=0; i--)); do
        pid="${PIDS[$i]}"
        if kill -0 "$pid" 2>/dev/null; then
            kill -9 "$pid" 2>/dev/null || true
        fi
    done
    if [[ "$STARTED_GNIREHTET_CLIENT" -eq 1 ]]; then
        "$GNIREHTET" stop "$SERIAL" >/dev/null 2>&1 || true
        "$ADB" -s "$SERIAL" reverse --remove localabstract:gnirehtet >/dev/null 2>&1 || true
    fi
    if [[ "$STARTED_VPN_CONTAINER" -eq 1 ]]; then
        docker stop -t 2 "$VPN_CONTAINER" >/dev/null 2>&1 || true
    fi
    if [[ "$ADDED_RTSP_REVERSE" -eq 1 ]]; then
        "$ADB" -s "$SERIAL" reverse --remove tcp:8554 >/dev/null 2>&1 || true
    fi
    echo "[*] Finalizado."
}
trap cleanup EXIT INT TERM

echo "[*] Aparelho: $SERIAL"

if [[ "$USE_WEBCAM" -eq 1 ]]; then
    if port_open 127.0.0.1 8554; then
        echo "[i] Porta 127.0.0.1:8554 ja esta em uso; reaproveitando servidor RTSP existente."
    else
        echo "[*] Iniciando MediaMTX (log: $STATE_DIR/mediamtx.log)..."
        "$MEDIAMTX" "$MEDIAMTX_CFG" >"$STATE_DIR/mediamtx.log" 2>&1 &
        PIDS+=($!)
        ready=0
        for _ in $(seq 1 40); do
            if port_open 127.0.0.1 8554; then
                ready=1
                break
            fi
            if ! kill -0 "${PIDS[-1]}" 2>/dev/null; then
                echo "ERRO: MediaMTX encerrou ao iniciar. Veja $STATE_DIR/mediamtx.log." >&2
                exit 1
            fi
            sleep 0.25
        done
        if [[ "$ready" -ne 1 ]]; then
            echo "ERRO: MediaMTX nao abriu 127.0.0.1:8554 a tempo." >&2
            exit 1
        fi
    fi

    if command -v fuser >/dev/null 2>&1 && fuser "$VIDEO_DEV" >/dev/null 2>&1; then
        echo "[!] AVISO: $VIDEO_DEV ja esta em uso por outro processo; pulando ffmpeg."
        echo "    (Se for seu proprio stream antigo, feche-o antes; se nao, confira com: fuser -v $VIDEO_DEV)"
    else
        echo "[*] Iniciando ffmpeg ($VIDEO_DEV ${VIDEO_SIZE}@${VIDEO_FPS}fps -> rtsp://127.0.0.1:8554/webcam)..."
        ffmpeg -hide_banner -loglevel warning \
            -f v4l2 -framerate "$VIDEO_FPS" -video_size "$VIDEO_SIZE" -i "$VIDEO_DEV" \
            -c:v libx264 -preset ultrafast -tune zerolatency -pix_fmt yuv420p \
            -f rtsp -rtsp_transport tcp rtsp://127.0.0.1:8554/webcam \
            >"$STATE_DIR/ffmpeg.log" 2>&1 &
        FFMPEG_PID=$!
        PIDS+=("$FFMPEG_PID")
        sleep 1
        if ! kill -0 "$FFMPEG_PID" 2>/dev/null; then
            echo "ERRO: ffmpeg encerrou imediatamente. Veja $STATE_DIR/ffmpeg.log:" >&2
            tail -n 20 "$STATE_DIR/ffmpeg.log" >&2 || true
            exit 1
        fi
    fi

    echo "[*] Configurando adb reverse tcp:8554 -> tcp:8554..."
    "$ADB" -s "$SERIAL" reverse tcp:8554 tcp:8554
    ADDED_RTSP_REVERSE=1
fi

if [[ "$USE_INTERNET" -eq 1 ]]; then
    if [[ -n "$VPN_CONF" ]]; then
        if ! docker image inspect "$VPN_IMAGE" >/dev/null 2>&1; then
            echo "[*] Construindo imagem Docker local $VPN_IMAGE (uma unica vez)..."
            docker build -t "$VPN_IMAGE" "$VPN_BUILD_DIR"
        fi
        # Extrai apenas DNS IPv4 do .conf se usuario nao especificou --dns
        if [[ -z "$GNIREHTET_DNS" ]]; then
            GNIREHTET_DNS="$(awk -F= '/^[[:space:]]*DNS[[:space:]]*=/{
                val=substr($0, index($0,"=")+1);
                gsub(/[[:space:]]/, "", val);
                n=split(val, a, ",");
                out="";
                for (i=1; i<=n; i++) {
                    if (a[i] ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) {
                        out = (out == "" ? a[i] : out "," a[i]);
                    }
                }
                print out;
                exit;
            }' "$VPN_CONF")"
        fi
        docker rm -f "$VPN_CONTAINER" >/dev/null 2>&1 || true
        echo "[*] Iniciando relay gnirehtet isolado no ProtonVPN (container $VPN_CONTAINER)..."
        docker run --rm --name "$VPN_CONTAINER" \
            --cap-add=NET_ADMIN \
            --device=/dev/net/tun \
            --sysctl net.ipv4.conf.all.src_valid_mark=1 \
            -p 127.0.0.1:31416:31416 \
            -v "$VPN_CONF":/etc/wireguard/wg0.conf:ro \
            -v "$GNIREHTET":/usr/local/bin/gnirehtet:ro \
            "$VPN_IMAGE" >"$STATE_DIR/gnirehtet-vpn.log" 2>&1 &
        STARTED_VPN_CONTAINER=1
        ready=0
        for _ in $(seq 1 40); do
            if ! docker ps --format '{{.Names}}' | grep -qx "$VPN_CONTAINER"; then
                echo "ERRO: container $VPN_CONTAINER encerrou ao iniciar. Veja $STATE_DIR/gnirehtet-vpn.log:" >&2
                tail -n 20 "$STATE_DIR/gnirehtet-vpn.log" >&2 || true
                exit 1
            fi
            if docker exec "$VPN_CONTAINER" sh -c 'ip link show wg0 >/dev/null 2>&1 && ss -tln | grep -q ":31416 "' >/dev/null 2>&1; then
                ready=1
                break
            fi
            sleep 0.25
        done
        if [[ "$ready" -ne 1 ]]; then
            echo "ERRO: relay isolado nao ficou pronto a tempo. Veja $STATE_DIR/gnirehtet-vpn.log." >&2
            exit 1
        fi
        echo "[*] Configurando tunel adb reverse localabstract:gnirehtet -> tcp:31416..."
        "$GNIREHTET" tunnel "$SERIAL"
        GNIREHTET_START_CMD=("$GNIREHTET" start "$SERIAL")
        if [[ -n "$GNIREHTET_DNS" ]]; then
            GNIREHTET_START_CMD+=(-d "$GNIREHTET_DNS")
        fi
        echo "[*] Conectando cliente gnirehtet no celular (DNS: ${GNIREHTET_DNS:-8.8.8.8})..."
        "${GNIREHTET_START_CMD[@]}"
        STARTED_GNIREHTET_CLIENT=1
    elif port_open 127.0.0.1 31416; then
        echo "[i] Porta 127.0.0.1:31416 ja esta em uso; reaproveitando gnirehtet existente."
    else
        GNIREHTET_CMD=("$GNIREHTET" run "$SERIAL")
        if [[ -n "$GNIREHTET_DNS" ]]; then
            GNIREHTET_CMD+=(-d "$GNIREHTET_DNS")
        fi
        echo "[*] Iniciando gnirehtet (log: $STATE_DIR/gnirehtet.log)..."
        "${GNIREHTET_CMD[@]}" >"$STATE_DIR/gnirehtet.log" 2>&1 &
        PIDS+=($!)
        sleep 1
        if ! kill -0 "${PIDS[-1]}" 2>/dev/null; then
            echo "ERRO: gnirehtet encerrou ao iniciar. Veja $STATE_DIR/gnirehtet.log:" >&2
            tail -n 20 "$STATE_DIR/gnirehtet.log" >&2 || true
            exit 1
        fi
    fi
fi

echo "[*] Tudo pronto. Pressione Ctrl+C (ou feche a janela do scrcpy) para encerrar."
if [[ "$USE_SCRCPY" -eq 1 ]]; then
    "$SCRCPY" -s "$SERIAL" --stay-awake --turn-screen-off "${SCRCPY_ARGS[@]}"
else
    wait
fi
