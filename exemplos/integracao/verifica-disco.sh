#!/usr/bin/env bash
#
# verifica-disco.sh - Exemplo de integração dos módulos 00, 01 e 02
#
# Verifica o uso de disco da partição raiz e retorna código de saída
# explícito conforme o limite informado.
#
# Combina padrões dos módulos publicados no GitHub:
#   - Módulo 00: comandos essenciais (df, navegação, redirecionamento)
#   - Módulo 01: códigos de saída explícitos (exit 0, exit 1, exit 2)
#   - Módulo 02: parâmetros posicionais e variáveis com valor padrão
#
# Uso:
#   verifica-disco.sh [limite_percentual]
#
# Exemplos:
#   verifica-disco.sh        # usa limite padrão de 80%
#   verifica-disco.sh 90     # alerta apenas acima de 90%
#
set -Eeuo pipefail

LIMITE_PADRAO="80"
LIMITE="${1:-${LIMITE_PADRAO}}"
PARTICAO="/"

log_info() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INFO] $*"
}

log_error() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] $*" >&2
}

cleanup() {
    log_info "finalizando execução"
}
trap cleanup EXIT

# Valida se o limite informado é numérico
if ! [[ "${LIMITE}" =~ ^[0-9]+$ ]]; then
    log_error "limite deve ser um número inteiro: ${LIMITE}"
    exit 2
fi

# Módulo 00: comando essencial para verificar disco
uso_percentual="$(df -h "${PARTICAO}" | awk 'NR==2 {print $5}' | tr -d '%')"

log_info "uso de disco em ${PARTICAO}: ${uso_percentual}% (limite: ${LIMITE}%)"

# Módulo 01: códigos de saída explícitos para automação
if [[ "${uso_percentual}" -ge "${LIMITE}" ]]; then
    log_error "uso de disco acima do limite (${LIMITE}%)"
    exit 1
else
    log_info "uso de disco dentro do limite aceitável"
    exit 0
fi
