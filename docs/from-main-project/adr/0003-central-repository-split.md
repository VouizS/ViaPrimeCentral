# ADR 0003 - Separar Via Prime Central em repositório próprio

## Status

Aprovado para preparação.

## Contexto

O Via Prime nasceu como um conjunto de três apps no mesmo repositório:

- Cliente
- Motorista
- Central

Durante a criação da Central, o workflow do monorepo começou a gerar problemas de
artefato, paths e builds desnecessários. A Central tem natureza administrativa e
precisa evoluir com mais controle.

## Decisão

A Via Prime Central será movida para um repositório próprio:

- Repositório atual: Cliente e Motorista
- Novo repositório: Via Prime Central

## Regra de segurança

A Central não será apagada do repositório atual imediatamente. Primeiro:

1. Exportar a Central.
2. Criar/validar o novo repositório.
3. Gerar APK da Central no novo repositório.
4. Testar instalação.
5. Só depois marcar/remover a cópia antiga como legado.

## Benefícios

- Workflow menor.
- Logs menores.
- Menos conflito entre apps.
- Correção da Central sem afetar Cliente/Motorista.
- Evolução administrativa separada.
