#!/usr/bin/env bash
set -euo pipefail

WG_CONF="/etc/wireguard/wg0.conf"
GNIREHTET_BIN="/usr/local/bin/gnirehtet"
RELAY_PORT="${RELAY_PORT:-31417}"
LISTEN_PORT="${LISTEN_PORT:-31416}"

[[ -f "$WG_CONF" ]] || { echo "ERRO: $WG_CONF nao encontrado." >&2; exit 1; }
[[ -x "$GNIREHTET_BIN" ]] || { echo "ERRO: $GNIREHTET_BIN nao encontrado/executavel." >&2; exit 1; }

# Extrai campos de [Interface] / [Peer] sem vazar chaves nos logs
ADDRESS_RAW="$(awk -F= '/^[[:space:]]*Address[[:space:]]*=/{val=substr($0, index($0,"=")+1); gsub(/[[:space:]]/, "", val); print val; exit}' "$WG_CONF")"
ENDPOINT_RAW="$(awk -F= '/^[[:space:]]*Endpoint[[:space:]]*=/{val=substr($0, index($0,"=")+1); gsub(/[[:space:]]/, "", val); print val; exit}' "$WG_CONF")"
MTU_RAW="$(awk -F= '/^[[:space:]]*MTU[[:space:]]*=/{val=substr($0, index($0,"=")+1); gsub(/[[:space:]]/, "", val); print val; exit}' "$WG_CONF")"

[[ -n "$ADDRESS_RAW" ]] || { echo "ERRO: campo Address ausente em $WG_CONF." >&2; exit 1; }
[[ -n "$ENDPOINT_RAW" ]] || { echo "ERRO: campo Endpoint ausente em $WG_CONF." >&2; exit 1; }

# Separa host e porta do Endpoint (suporta IPv4, hostname e [IPv6]:porta)
if [[ "$ENDPOINT_RAW" == \[*\]* ]]; then
    EP_HOST="${ENDPOINT_RAW#\[}"
    EP_HOST="${EP_HOST%%\]*}"
    EP_PORT="${ENDPOINT_RAW##*:}"
else
    EP_HOST="${ENDPOINT_RAW%:*}"
    EP_PORT="${ENDPOINT_RAW##*:}"
fi

# Resolve IPv4 do endpoint ANTES de trocar a rota padrao
if [[ "$EP_HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    EP_IP="$EP_HOST"
else
    EP_IP="$(getent ahostsv4 "$EP_HOST" | awk 'NR==1{print $1}')"
fi
[[ -n "${EP_IP:-}" ]] || { echo "ERRO: nao foi possivel resolver Endpoint '$EP_HOST'." >&2; exit 1; }

ETH_GW="$(ip -4 route show default dev eth0 | awk '{print $3; exit}')"
BRIDGE_CIDR="$(ip -4 route show dev eth0 proto kernel scope link | awk '{print $1; exit}')"
[[ -n "$ETH_GW" ]] || { echo "ERRO: gateway padrao em eth0 nao encontrado." >&2; exit 1; }
[[ -n "$BRIDGE_CIDR" ]] || { echo "ERRO: sub-rede da bridge em eth0 nao encontrada." >&2; exit 1; }

# Configura wg0 sem wg-quick (evita dependencia de resolvconf/sysctl privilegiado)
ip link add dev wg0 type wireguard
CLEAN_CONF="$(mktemp)"
trap 'rm -f "$CLEAN_CONF"' EXIT
grep -viE '^[[:space:]]*(Address|DNS|MTU|Table|PreUp|PostUp|PreDown|PostDown|SaveConfig)[[:space:]]*=' "$WG_CONF" > "$CLEAN_CONF"
# Se o endpoint era hostname, troca por IP ja resolvido para nao depender de DNS fora do tunel
sed -i -E "s|^([[:space:]]*Endpoint[[:space:]]*=[[:space:]]*).*|\1${EP_IP}:${EP_PORT}|I" "$CLEAN_CONF"

wg setconf wg0 "$CLEAN_CONF"
rm -f "$CLEAN_CONF"
trap - EXIT

IFS=',' read -ra ADDRS <<< "$ADDRESS_RAW"
for addr in "${ADDRS[@]}"; do
    [[ -n "$addr" ]] || continue
    if [[ "$addr" == *:* ]]; then
        ip -6 addr add "$addr" dev wg0 2>/dev/null || true
    else
        ip -4 addr add "$addr" dev wg0
    fi
done

if [[ -n "$MTU_RAW" ]]; then
    ip link set dev wg0 mtu "$MTU_RAW"
else
    ip link set dev wg0 mtu 1420
fi
ip link set up dev wg0

# Rota fixa para o endpoint ProtonVPN via eth0 e trafego restante 100% por wg0
ip -4 route add "$EP_IP/32" via "$ETH_GW" dev eth0
ip -4 route replace default dev wg0

# Kill switch: nada sai por eth0 exceto WireGuard para EP_IP:EP_PORT e respostas para a bridge Docker
iptables -F OUTPUT
iptables -A OUTPUT -o lo -j ACCEPT
iptables -A OUTPUT -o wg0 -j ACCEPT
iptables -A OUTPUT -o eth0 -d "$BRIDGE_CIDR" -j ACCEPT
iptables -A OUTPUT -o eth0 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -o eth0 -p udp -d "$EP_IP" --dport "$EP_PORT" -j ACCEPT
iptables -A OUTPUT -o eth0 -j DROP

# Bloqueia saida IPv6 fora do tunel para evitar vazamento
if command -v ip6tables >/dev/null 2>&1; then
    ip6tables -F OUTPUT 2>/dev/null || true
    ip6tables -A OUTPUT -o lo -j ACCEPT 2>/dev/null || true
    ip6tables -A OUTPUT -o wg0 -j ACCEPT 2>/dev/null || true
    ip6tables -A OUTPUT -o eth0 -j DROP 2>/dev/null || true
fi

echo "[gnirehtet-vpn] wg0 ativo (endpoint ${EP_IP}:${EP_PORT}, kill switch ligado)."

PIDS=()
cleanup() {
    for pid in "${PIDS[@]:-}"; do
        kill "$pid" 2>/dev/null || true
    done
    wait 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# gnirehtet relay escuta em 127.0.0.1:RELAY_PORT; socat expoe na interface eth0 do container
"$GNIREHTET_BIN" relay -p "$RELAY_PORT" &
PIDS+=($!)

socat "TCP-LISTEN:${LISTEN_PORT},bind=0.0.0.0,fork,reuseaddr" "TCP:127.0.0.1:${RELAY_PORT}" &
PIDS+=($!)

wait -n "${PIDS[@]}"
