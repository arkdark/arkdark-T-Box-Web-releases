# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

## [0.0.2] - 2025-08-04

Atualização do módulo **Reforma Tributária** e melhorias no wizard de importação.

### Reforma Tributária — Wizard Unificado
- Fluxo de importação unificado em 3 passos: Arquivo, Produtos e Regras
- Upload de planilha `.xlsx` com análise em tempo real
- Progresso visual do processamento com etapas e percentual
- Cadastro automático de NCMs faltantes no `CLASFISC`
- Vinculação em lote de produtos a classificações fiscais
- Agrupamento de regras por **CST + Classificação Tributária**
- Amarração automática de regras fiscais com descrição trazida do portal de conformidade
- Ordenação inteligente: NCMs novos → pendentes → já vinculados
- Atualização local do preview após ações, sem re-envio do arquivo

### Reforma Tributária — Regras
- Listagem de regras agrupadas por CST/Classificação
- Cards de estatísticas por etapa do wizard
- Descrição de regra preenchida automaticamente quando disponível no catálogo SVRS
- Tratamento de limite de 100 caracteres para descrição da regra fiscal

### Segurança e estabilidade
- Proteção CSRF em requisições POST/PUT/DELETE
- Validação de entrada nas APIs de reforma tributária
- Logs detalhados no backend para depuração de importação

### Sistema
- Versão: **0.0.2**

---

## [0.0.1-A] - 2025-07-30

Primeira versão alpha do **T-Box Web** — Portal de gerenciamento do banco Firebird.

### Autenticação
- Login com usuário e senha do sistema (tabela CADUSUA)
- Sessão persistente durante uso do portal
- Logout na barra superior

### Módulo de Produtos (UProd)
- Consulta de produtos por código
- Edição de unidade de entrada, saída, fator de conversão
- Histórico de alterações por produto

### Liberadores
- Liberação de pedidos (pré-venda, entregas, NF-e, OS)
- Histórico de liberações registradas

### Reforma Tributária
- Gerenciamento de regras fiscais CBS/IBS
- Vinculação de NCMs às regras
- Importação em lote via planilha .xlsx

### Dashboard
- Monitoramento de CPU, RAM, disco e rede do servidor
- Informações do cliente (razão social)
- Status da conexão Firebird

### Miscelânia
- Liberação de Links (em breve)

### Sistema
- Logs de operações registrados no SQLite local
- Configuração de conexão Firebird
- Versão: **0.0.1-A**
