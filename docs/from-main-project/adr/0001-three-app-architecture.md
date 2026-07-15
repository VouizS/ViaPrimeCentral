# ADR 0001 - Arquitetura com três aplicativos

## Status

Aprovado.

## Contexto

O Via Prime precisa atender três públicos diferentes:

- Cliente
- Motorista
- Dono da frota/administração

A Central não deve ficar dentro do app Motorista, pois ela terá acesso a dados administrativos, financeiros e operacionais.

## Decisão

O projeto será mantido com três apps Flutter separados:

- `apps/via_prime_cliente`
- `apps/via_prime_motorista`
- `apps/via_prime_central`

## Consequências

- Cada app tem interface e permissões próprias.
- A Central será restrita ao dono da frota e administradores autorizados.
- O banco real deverá aplicar regras de acesso.
- Dados financeiros e documentos não devem ser expostos ao Cliente ou Motorista sem permissão.
- O workflow deve gerar artefatos claros para os três apps.
