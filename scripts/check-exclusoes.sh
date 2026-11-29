#!/usr/bin/env bash
#
# check-exclusoes.sh - Valida e registra exclusões autorizadas no repositório
#
# Uso:
#   check-exclusoes.sh --registrar <caminho> <motivo>   # registra uma exclusão autorizada
#   check-exclusoes.sh --verificar <caminho>            # verifica se caminho consta no log
#
# Regras:
# - Toda exclusão deve estar registrada em logs/exclusoes.log antes do commit.
# - O log nunca deve ser ignorado pelo .gitignore.
#
set -Eeuo pipefail

LOG_DIR="logs"
LOG_FILE="${LOG_DIR}/exclusoes.log"

uso() {
    echo "Uso: $0 --registrar <caminho> <motivo>"
    echo "       $0 --verificar <caminho>"
    exit 1
}

garantir_diretorio_log() {
    if [[ ! -d "${LOG_DIR}" ]]; then
        mkdir -p "${LOG_DIR}"
    fi
    if [[ ! -f "${LOG_FILE}" ]]; then
        touch "${LOG_FILE}"
    fi
}

registrar() {
    local alvo="$1"
    local motivo="$2"
    local usuario
    usuario="$(git config user.name 2>/dev/null || echo 'desconhecido')"
    local sha
    sha="$(git rev-parse --short HEAD 2>/dev/null || echo 'sem-commit')"
    local ts
    ts="$(date '+%Y-%m-%d %H:%M')"

    garantir_diretorio_log
    echo "${ts} | usuario:${usuario} | acao:exclusao | alvo:${alvo} | motivo:${motivo} | commit:${sha}" >> "${LOG_FILE}"
    echo "[OK] Exclusão registrada em ${LOG_FILE}"
}

verificar() {
    local alvo="$1"

    if [[ ! -f "${LOG_FILE}" ]]; then
        echo "[FALHA] Log de exclusões não encontrado: ${LOG_FILE}"
        return 1
    fi

    if grep -q "| alvo:${alvo} |" "${LOG_FILE}"; then
        echo "[OK] Exclusão autorizada encontrada no log: ${alvo}"
        return 0
    else
        echo "[FALHA] Exclusão não autorizada no log: ${alvo}"
        echo "Registre antes com: $0 --registrar ${alvo} <motivo>"
        return 1
    fi
}

main() {
    if [[ $# -lt 2 ]]; then
        uso
    fi

    local modo="$1"
    shift

    case "${modo}" in
        --registrar)
            if [[ $# -lt 2 ]]; then
                uso
            fi
            registrar "$1" "$2"
            ;;
        --verificar)
            verificar "$1"
            ;;
        *)
            uso
            ;;
    esac
}

main "$@"
