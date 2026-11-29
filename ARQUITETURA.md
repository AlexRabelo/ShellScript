# Arquitetura de referência — ShellScript

Este documento explica as decisões de design do repositório para que qualquer
profissional possa usá-lo como modelo ou estendê-lo com segurança.

## 1. Modo estrito (`set -Eeuo pipefail`)

Todos os scripts Bash começam com:

```bash
#!/usr/bin/env bash
set -Eeuo pipefail
```

**Por que:**

- `set -e`: o script para imediatamente se qualquer comando falhar. Evita que
  erros silenciosos continuem a execução e causem danos maiores.
- `set -u`: impede o uso de variáveis não definidas. Detecta erros de digitação
  em nomes de variáveis antes que eles afetem a produção.
- `set -o pipefail`: um pipe falha se qualquer comando dentro dele falhar.
  Sem isso, apenas o código de saída do último comando é considerado.
- `set -E`: herda o trap de erro para funções e subshells.

**Quando não usar:** Nunca remova essas opções em scripts de produção. Use
`|| true` ou `if` apenas quando quiser ignorar intencionalmente uma falha.

## 2. Tratamento de sinais (`trap`)

Cada script que cria arquivos temporários ou altera estado do sistema deve
registrar um `trap` para limpeza:

```bash
tmp_dir="$(mktemp -d)"
cleanup() {
    rm -rf -- "$tmp_dir"
}
trap cleanup EXIT
```

**Por que:** Garante que temporários sejam removidos mesmo se o script for
interrompido por erro, Ctrl+C ou sinal do sistema. Evita acúmulo de lixo em
`/tmp` e estado inconsistente em caso de falha.

## 3. Estrutura de pastas por módulo

Cada módulo segue:

```
NN-nome-do-modulo/
├── README.md         # explicação teórica e objetivos
├── exemplos/         # scripts prontos para copiar e executar
├── exercicios/       # desafios e gabarito de respostas
└── test/             # testes Bats automatizados
```

**Por que:**

- Separa teoria (README) de prática (exemplos/exercícios).
- Testes automatizados validam que os exemplos continuam funcionando após
  alterações.
- O padrão facilita a localização de conteúdo e a adição de novos módulos.

## 4. Cabeçalho obrigatório

Todo script `.sh` deve ter, nas primeiras linhas:

- Autor
- Versão
- Descrição
- Uso
- Códigos de saída

**Por que:** Padroniza a manutenção e deixa claro quem é responsável, qual
versão está em uso e como interpretar erros.

## 5. Nomenclatura

- Arquivos e diretórios: `kebab-case` (ex: `backup-diario.sh`).
- Variáveis de ambiente: maiúsculas (ex: `AWS_REGION`).
- Variáveis locais: minúsculas (ex: `tmp_dir`).
- Expansões sempre entre aspas: `"$variavel"`.

## 6. Qualidade e CI

Antes de commitar, execute:

- `shellcheck --enable=all -x --severity=warning`
- `bash -n` em todos os `.sh` alterados
- `bats` nos testes do módulo
- `./scripts/check-headers.sh`
- `./scripts/check-best-practices.sh`
