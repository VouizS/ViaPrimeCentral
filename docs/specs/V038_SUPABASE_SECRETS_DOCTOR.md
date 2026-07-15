# ViaPrimeCentral v0.3.8 - Supabase Secrets Doctor

## Objetivo

Preparar a Central para usar a configuração real protegida do mesmo Supabase do
Cliente e Motorista.

## Regra

A Central não mostra Supabase, URL, chave, token ou servidor na interface.

## GitHub Secrets necessários

- `VIAPRIME_SUPABASE_URL`
- `VIAPRIME_SUPABASE_PUBLISHABLE_KEY`

Esses valores entram no build por `--dart-define`.
