# ADR 0002 - Fundação de contas, permissões e banco real

## Status

Aprovado para preparação.

## Decisão

Criar fundação compartilhada de papéis e perfis nos três apps e preparar SQL inicial para Supabase com Row Level Security.

## Papéis

- Cliente
- Motorista
- Frota/admin
- Suporte autorizado

## Regras

- Cliente vê somente os próprios dados.
- Motorista vê os próprios dados e corridas atribuídas.
- Central vê dados administrativos da frota.
- Saldo operacional é administrado pela frota.
- Toda movimentação financeira deve ter histórico.
- Documentos e dados pessoais não devem ser públicos.
