#!/usr/bin/env bash
# Verifica conectividade e porta SSH em laboratório próprio e autorizado.
# Uso: ./scripts/verificar-ssh.sh [IP_DA_METASPLOITABLE]

set -u

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/laboratorio.conf"

TARGET_IP=""
SSH_PORT="22"

if [[ -f "$CONFIG_FILE" ]]; then
  # Arquivo local criado a partir de laboratorio.conf.example.
  # Mantenha nele somente variáveis simples de configuração.
  source "$CONFIG_FILE"
fi

TARGET_IP="${1:-${TARGET_IP:-}}"
SSH_PORT="${SSH_PORT:-22}"

if [[ -z "$TARGET_IP" || "$TARGET_IP" == "IP_DA_METASPLOITABLE" ]]; then
  echo "Informe o IP do alvo ou configure TARGET_IP em config/laboratorio.conf."
  echo "Exemplo: $0 192.168.56.102"
  exit 2
fi

echo "[1/2] Testando conectividade ICMP com $TARGET_IP"
if ping -c 4 "$TARGET_IP"; then
  echo "Ping: houve resposta."
else
  echo "Aviso: o ping não recebeu resposta. O ICMP pode estar bloqueado."
fi

echo
echo "[2/2] Verificando TCP/$SSH_PORT"
if ! command -v nc >/dev/null 2>&1; then
  echo "nc não encontrado. Instale netcat-openbsd para verificar a porta."
  exit 3
fi

if nc -vz -w 3 "$TARGET_IP" "$SSH_PORT"; then
  echo "SSH: porta TCP/$SSH_PORT acessível."
else
  echo "SSH: porta TCP/$SSH_PORT não acessível. Verifique o serviço, o IP e a rede virtual."
  exit 1
fi

echo
echo "Verificação concluída. Este script não tenta autenticar nem testar senhas."
