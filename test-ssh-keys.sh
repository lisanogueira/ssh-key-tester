#!/usr/bin/env bash

set -u

usage() {
  printf '%s\n' \
    'Uso:' \
    '  ./test-ssh-keys.sh -h HOST -u USUARIO -d DIRETORIO [opcoes]' \
    '' \
    'Opcoes:' \
    '  -h, --host HOST           IP ou nome do servidor' \
    '  -u, --user USUARIO       Usuario SSH' \
    '  -d, --key-dir DIRETORIO  Pasta que contem as chaves privadas' \
    '  -p, --port PORTA         Porta SSH (padrao: 22)' \
    '  -t, --timeout SEGUNDOS   Tempo limite por tentativa (padrao: 5)' \
    '      --accept-new         Aceita automaticamente hosts ainda desconhecidos' \
    '      --help               Exibe esta ajuda' \
    '' \
    'Exemplo:' \
    '  ./test-ssh-keys.sh -h 192.0.2.10 -u ec2-user -d "$HOME/KEYS_AWS"'
}

HOST=""
SSH_USER=""
KEY_DIR=""
PORT=22
TIMEOUT=5
HOST_KEY_POLICY="yes"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--host)
      [[ $# -ge 2 ]] || { echo "Erro: falta o valor de $1." >&2; exit 2; }
      HOST="$2"
      shift 2
      ;;
    -u|--user)
      [[ $# -ge 2 ]] || { echo "Erro: falta o valor de $1." >&2; exit 2; }
      SSH_USER="$2"
      shift 2
      ;;
    -d|--key-dir)
      [[ $# -ge 2 ]] || { echo "Erro: falta o valor de $1." >&2; exit 2; }
      KEY_DIR="$2"
      shift 2
      ;;
    -p|--port)
      [[ $# -ge 2 ]] || { echo "Erro: falta o valor de $1." >&2; exit 2; }
      PORT="$2"
      shift 2
      ;;
    -t|--timeout)
      [[ $# -ge 2 ]] || { echo "Erro: falta o valor de $1." >&2; exit 2; }
      TIMEOUT="$2"
      shift 2
      ;;
    --accept-new)
      HOST_KEY_POLICY="accept-new"
      shift
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "Erro: opcao desconhecida: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$HOST" || -z "$SSH_USER" || -z "$KEY_DIR" ]]; then
  echo "Erro: --host, --user e --key-dir sao obrigatorios." >&2
  usage >&2
  exit 2
fi

if [[ ! "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
  echo "Erro: porta invalida: $PORT" >&2
  exit 2
fi

if [[ ! "$TIMEOUT" =~ ^[0-9]+$ ]] || (( TIMEOUT < 1 )); then
  echo "Erro: timeout invalido: $TIMEOUT" >&2
  exit 2
fi

if [[ ! -d "$KEY_DIR" ]]; then
  echo "Erro: diretorio nao encontrado: $KEY_DIR" >&2
  exit 1
fi

if ! command -v ssh >/dev/null 2>&1; then
  echo "Erro: o comando ssh nao esta instalado ou nao esta no PATH." >&2
  exit 1
fi

found_file=false

while IFS= read -r -d '' key; do
  found_file=true
  echo "Tentando conectar com: $key"

  if ssh \
    -i "$key" \
    -p "$PORT" \
    -o BatchMode=yes \
    -o PasswordAuthentication=no \
    -o IdentitiesOnly=yes \
    -o ConnectTimeout="$TIMEOUT" \
    -o StrictHostKeyChecking="$HOST_KEY_POLICY" \
    "$SSH_USER@$HOST" true; then
    echo "Conexao bem-sucedida. Chave valida: $key"
    exit 0
  fi

  echo "Falha com a chave: $key"
done < <(find "$KEY_DIR" -maxdepth 1 -type f -print0)

if [[ "$found_file" == false ]]; then
  echo "Nenhum arquivo foi encontrado em: $KEY_DIR"
else
  echo "Nenhuma chave funcionou."
fi

exit 1
