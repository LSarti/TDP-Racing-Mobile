# TDP Racing Mobile — comece por aqui

Este repositório contém o código-fonte da versão móvel Android do TDP Racing. O projeto Flutter deve manter `lib/`, `assets/`, `test/`, `scripts/` e `.github/workflows/` na raiz, junto ao `pubspec.yaml`.

## O que está pronto

- Interface móvel com navegação inferior e telas de consulta adaptadas para toque.
- Aplicativo Android em modo somente leitura: os dados do celular vêm do GitHub.
- Cache local do último JSON válido para abrir o campeonato quando estiver sem internet.
- Conexão automática inicial com a base pública `LSarti/Kart-Base`; a URL também pode ser conferida ou alterada em **Mais → Conexão com GitHub**.
- Fotos dos 12 pilotos vinculadas ao repositório público `LSarti/Kart`; as URLs já estão no JSON de `Kart-Base` e o app usa a foto por URL.
- No desktop, botão **Gerar pacote GitHub** para criar um ZIP com `data/races.json` e as imagens dos pilotos e pistas.
- Workflow GitHub Actions que compila o APK Release e disponibiliza o arquivo como artefato.

## Como conseguir o APK pelo GitHub (sem instalar Flutter no seu PC)

1. Crie um repositório separado chamado `TDP-Racing-Mobile`. Ele pode ser privado. Mantenha `Kart-Base` como repositório público para os dados e `Kart` para as fotos.
2. Extraia este ZIP e envie **o conteúdo da pasta `TDP-Racing-Mobile`** (não a pasta externa inteira) para a raiz do novo repositório.
3. Ao confirmar o primeiro envio na branch `main`, o GitHub Actions deve iniciar automaticamente. Se não iniciar, abra **Actions** → **Build TDP Racing Android APK** → **Run workflow**.
4. Quando a execução terminar com sucesso, abra a execução e baixe o artefato **TDP-Racing-Mobile-APK**. Dentro dele estará `app-release.apk`.
5. Transfira o APK para o Android e instale. Na primeira instalação, talvez seja necessário autorizar a instalação de aplicativos dessa origem.

O workflow está configurado para Flutter 3.50.3, Java 17 e gera o APK Release. Se a compilação falhar, abra a execução em **Actions** e consulte a etapa marcada em vermelho.

## Como publicar corridas e fotos

1. No aplicativo desktop, importe as novas corridas/resultados e atualize as fotos dos pilotos, se necessário.
2. Clique em **Gerar pacote GitHub**.
3. Extraia o ZIP gerado pelo desktop.
4. Envie as pastas `data/` e `images/` para a raiz de um repositório GitHub público, mantendo os nomes e a estrutura.
5. Abra `data/races.json` no GitHub, clique em **Raw** e copie o endereço.
6. Esta versão já abre conectada ao `Kart-Base`. No celular, entre em **Mais → Conexão com GitHub** para conferir o endereço ou testar a conexão.

O endereço atualmente configurado é:

`https://raw.githubusercontent.com/LSarti/Kart-Base/main/data/races.json`

Depois das próximas corridas, basta repetir a exportação e substituir `data/` e `images/` no repositório público. **Não será necessário gerar outro APK para atualizar resultados ou fotos.**

## Compilação local (opcional)

No Windows, instale Flutter 3.50.3 (stable), Android Studio com Android SDK e Java 17. Abra um PowerShell nesta pasta e execute:

```powershell
.\scripts\build_android.ps1
```

O APK aparecerá em `build\app\outputs\flutter-apk\app-release.apk`.

## Observação importante

O APK não está incluído neste pacote-fonte porque o ambiente de preparação não possui Flutter SDK nem Android SDK. Use o GitHub Actions acima para gerar o APK diretamente na nuvem. As fotos dos 12 pilotos vêm de `LSarti/Kart` por URLs públicas. Os mapas de KGV e Dream Car usados como fallback já estão incluídos nos assets do aplicativo.
