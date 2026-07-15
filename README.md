# Via Prime Central

Aplicativo administrativo da frota Via Prime.

## Função

A Central é separada dos apps Cliente e Motorista. Ela serve para o dono da frota
acompanhar operação, motoristas, corridas, carteira, relatórios e ajustes.

## Regras

- Não criar dados falsos fingindo produção.
- Não expor linguagem técnica na interface.
- Acesso deve ser restrito à frota/administração.
- Dados financeiros precisam de histórico.
- A Central deve evoluir separada dos apps Cliente e Motorista.

## Build Android

A build é feita pelo GitHub Actions em `.github/workflows/build-android.yml`.

O APK esperado é:

```text
ViaPrime-Central-vX.apk
```
