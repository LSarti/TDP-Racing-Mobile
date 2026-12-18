# TDP Racing Mobile — APK Android + dados remotos no GitHub

Esta edição transforma o projeto Flutter Desktop em um aplicativo Android de consulta. As regras de pontuação, o ranking, os perfis dos pilotos, as corridas e as simulações continuam compartilhados com o desktop.

## Como os dados funcionam

- **Desktop:** continua armazenando e editando o campeonato no SQLite, importando planilhas e preparando fotos.
- **Mobile:** funciona em modo somente leitura. Não importa Excel/CSV, não altera pilotos e não grava resultados localmente.
- **GitHub:** o celular baixa `data/races.json` do `LSarti/Kart-Base`. As 12 fotos dos pilotos são servidas pelo repositório `LSarti/Kart` e referenciadas por URLs públicas no JSON; os mapas podem permanecer nos assets locais do app ou ser publicados na pasta `images/tracks/`.
- **Atualização:** depois de uma corrida, exporte um novo pacote no desktop, substitua as pastas `data/` e `images/` no GitHub. O APK não precisa ser recompilado.
- **Conexão inicial:** esta edição já vem configurada para `LSarti/Kart-Base`, então o app consulta esse repositório automaticamente ao abrir pela primeira vez. A URL pode ser alterada em Mais → Conexão com GitHub.
- **Offline:** o app mantém uma cópia do último JSON baixado. Na primeira abertura sem rede, usa os dados de exemplo incluídos no projeto até conseguir acessar o GitHub.

## Publicar os dados

1. Abra o TDP Racing Desktop e use **Gerar pacote GitHub**.
2. Extraia `TDP-Racing-GitHub-Data.zip`.
3. Envie as pastas `data/` e `images/` para a raiz de um repositório público.
4. No GitHub, abra `data/races.json`, clique em **Raw** e copie o endereço.
5. Nesta edição, o endereço de `LSarti/Kart-Base` já está preenchido. As fotos dos pilotos já estão apontadas para `LSarti/Kart`. No celular, entre em **Mais → Conexão com GitHub** apenas para conferir a conexão ou trocar o repositório.

O link fica parecido com:

`https://raw.githubusercontent.com/LSarti/Kart-Base/main/data/races.json`

Os repositórios `Kart-Base` e `Kart` precisam ser públicos para o aplicativo consultar JSON e fotos sem token. Não coloque informações privadas no JSON.

## Gerar o APK no Windows

Pré-requisitos: Flutter SDK 3.50.3 (stable), Android Studio com Android SDK instalado, Android SDK Platform-Tools e Java 17. O APK exige Android 7.0 (API 24) ou superior. Aceite as licenças Android com `flutter doctor --android-licenses`.

1. Extraia o projeto.
2. Abra um PowerShell na pasta extraída `TDP-Racing-Mobile`.
3. Execute `.\scripts\build_android.ps1` no PowerShell.
4. O APK será criado em `build\\app\\outputs\\flutter-apk\\app-release.apk`.

O script cria a pasta Android na primeira execução, configura permissão de internet e ícone, restaura pacotes, gera o código Drift, roda análise/testes e compila o APK.

## Gerar pelo GitHub Actions

O projeto inclui `.github/workflows/build-android.yml`. Envie o projeto a um repositório GitHub e abra **Actions → Build TDP Racing Android APK → Run workflow**. Ao terminar, baixe o artefato **TDP-Racing-Mobile-APK**. O workflow também é acionado por alterações no código, assets ou dependências na branch `main`.

## Estrutura dos dados

```text
data/
  races.json
images/
  drivers/
    nome-do-piloto.jpg
  tracks/
    kgv_111.png
    kgv_113.png
    kgv_115.png
    kgv_145.png
    dreamcar.png
```

O aplicativo aceita imagens com URLs absolutas e caminhos relativos. Para caminhos relativos, `races.json` é publicado dentro de `data/` e as imagens dentro de `images/`.
