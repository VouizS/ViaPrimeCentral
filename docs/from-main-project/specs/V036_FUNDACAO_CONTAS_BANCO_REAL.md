# Via Prime v0.3.6 - Fundação Contas e Banco Real

## Objetivo

Preparar a fundação para dados reais do Via Prime sem ativar corrida real completa nesta etapa.

## Apps envolvidos

- Via Prime Cliente
- Via Prime Motorista
- Via Prime Central

## O que entra

- Core de perfis e permissões nos três apps.
- Modelo básico de papéis: cliente, motorista, frota e suporte.
- SQL inicial do Supabase em `supabase/via_prime_v036_identity_access.sql`.
- Tabelas base para perfis, clientes, motoristas, veículos, carteira, corridas e pagamentos.
- RLS planejada para separar permissões.
- Documentação da arquitetura de dados.

## O que não entra

- Pagamento real.
- Corrida real completa.
- Rastreamento ao vivo.
- Upload real de CNH/documento/foto.
- Login final obrigatório.
- Dados falsos.

## Resultado esperado

O projeto fica pronto para a próxima fase: cadastro real e autenticação com Supabase, mantendo os três apps separados e a Central como área administrativa.
