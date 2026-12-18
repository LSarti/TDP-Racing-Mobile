# TDP Racing Next 2.2.10 — Flutter Desktop

## Correção da largura da Visão Geral (2.2.8)

O AppShell expande o corpo até a largura da janela antes de centralizar o canvas. A Visão Geral usa a largura real do viewport mesmo quando recebe constraints sem limite.

- Corrigido o dimensionamento da área principal: páginas e listas recebem a largura útil da janela.
- Visão geral alinhada ao topo e com cartões esticados na largura disponível.
- Incluído teste de regressão para janela desktop larga.
- Teste de layout isolado do SQLite nativo com snapshot em memória.
- O build exibe a saída detalhada dos testes e salva `logs/flutter-test.log`.

## Correções da versão 2.2.10

- Corrigido o `Row` superior do dashboard desktop, que tentava esticar os cartões
  verticalmente dentro de um `SingleChildScrollView` sem altura máxima.
- Os cartões continuam com 260 px de altura e mantêm a distribuição horizontal.
- O teste em 1668×895 agora verifica que não há exceções de layout/renderização.

## Correções da versão 2.2.9

- Corrigida a aspa não escapada na descrição do teste de layout, que impedia o comando `dart format lib test` de analisar o arquivo Dart.
- Preservados os testes de regressão para os tamanhos 1668×895 e 2047×1078.
- Mantidas as mudanças de expansão horizontal do AppShell e do DashboardPage introduzidas na 2.2.8.


Adaptação nativa em Flutter/Dart do **TDP Racing Desktop 0.4.3** anexado como referência. O objetivo desta edição é preservar a organização visual escura em grafite/vermelho, as páginas centradas no campeonato, a consulta individual de pilotos, mapas, resultados e explicações do projeto antigo, mantendo as vantagens técnicas do Flutter: SQLite local, importação revisável, backups e interface nativa.

A interface é renderizada pelo Flutter Engine; não utiliza WPF, WebView2, Electron ou HTML como frontend do app.

## Aplicativo Android (APK) com dados publicados no GitHub

O projeto também possui uma versão móvel em modo de consulta, com navegação inferior própria para celular. No Android, o aplicativo não abre o SQLite local: ele lê `data/races.json` de um repositório GitHub público, exibe as fotos e mapas publicados na pasta `images/` e mantém o último JSON baixado em cache.

O desktop continua sendo o painel administrativo. Use **Gerar pacote GitHub** para produzir um ZIP com os dados atuais e as imagens; extraia e envie `data/` e `images/` para a raiz do repositório público. Depois, no celular, abra **Mais → Conexão com GitHub** e cole a URL Raw de `data/races.json`. Ao registrar novas corridas, basta substituir as pastas no GitHub: não é necessário gerar outro APK.

As instruções de compilação Android estão em [`README-MOBILE.md`](README-MOBILE.md). Para gerar o APK no Windows, execute `scripts\build_android.ps1` com Flutter 3.50.x, Android SDK e Java 17. Também está incluído o workflow `.github/workflows/build-android.yml`, que compila e publica o APK como artefato do GitHub Actions.


## Duas simulações de campeonato

A tela **Simulação de título** oferece dois modelos independentes, em abas, para comparar os resultados:

### Nova simulação — modelo COPA TDP
- 200.000 campeonatos simulados por execução.
- Desempenho de corrida normalizado pela quantidade de participantes em cada etapa.
- Pesos crescentes de recência (1,0; 1,1; 1,2; ...).
- Prior configurável (1, 2 ou 3), padrão 3, para suavizar médias e desvios-padrão de históricos curtos.
- Participação futura baseada na proporção histórica; regra específica de 80% para Berton, como no dashboard de referência.
- Melhor volta modelada separadamente: 75% ritmo, 15% frequência e 10% consistência, com correlação de 25% com o desempenho da corrida.
- Bônus de +1 ponto por melhor volta.
- Empates na liderança dividem igualmente a probabilidade de título; incluem histogramas, percentis e estabilidade.

### Simulação antiga — modelo clássico Bootstrap
- 20.000 campeonatos simulados por execução.
- Para cada etapa futura, sorteia com reposição um resultado de pontos do histórico daquele piloto.
- Presença futura baseada na frequência de participação nas etapas já registradas.
- Mantém o cálculo simples de desempenho histórico por piloto, sem normalização do grid, Prior, pesos de recência ou modelo separado de melhor volta.
- Também considera o bônus histórico de +1 ponto por melhor volta já incorporado aos pontos de cada resultado.

Os dois modelos são executados em isolate para manter a interface responsiva. As probabilidades são estimativas condicionadas ao histórico cadastrado e às premissas de cada modelo, não garantias do resultado real.

## O que mudou em relação ao Next 1.0.0

- Engine desktop diferente: Flutter Windows + Dart.
- Interface nativa, feature-first, com rotas declarativas via GoRouter.
- Estado reativo via Riverpod.
- Persistência SQLite local com Drift, consultas tipadas e camada de repositório.
- Importação `.xlsx`, `.xls` e `.csv` com revisão antes de gravar; leitura Excel em isolate e detecção de tipos de células.
- Seletor de pilotos com perfil individual, fotos, estatísticas, gráficos de pontos e posições, histórico de resultados e prevenção de duplicidades.
- Classificação com filtros independentes de etapas e pilotos, seleção rápida de todos/limpar, KPIs do recorte, Top 3, evolução acumulada do Top 5, ranking e resumo por corrida.
- Mapas KGV 111, 113, 115 e 145, além do Dream Car, incorporados como assets locais.
- Duas simulações Monte Carlo (nova e clássica) executadas em isolate.
- Exportação de `index.html` autônomo para GitHub Pages, com mapas e imagens locais incorporados quando disponíveis.
- Backup JSON com fotos incorporadas (quando a imagem tem até 12 MB) e restauração com compatibilidade para o formato legado `{ data, raceOrder, photos }`.
- Histórico técnico das importações com identificador de lote e prevenção de duplicidade por corrida/piloto.

## Dados iniciais

O banco é inicializado com a base do projeto anterior: 27 resultados, 12 pilotos e três etapas (`KGV 04/25`, `DREAM CAR 11/25`, `KGV 07/26`). Os novos dados são salvos no SQLite do usuário e não são gravados dentro da pasta do executável.

**Migração do Next anterior:** antes de trocar de versão, abra o aplicativo antigo e use Configurações → Salvar backup JSON. Na versão Flutter, use Configurações → Restaurar backup. O app novo não lê diretamente o perfil WebView2/localStorage do app antigo.

## Ferramentas

- Flutter 3.50.x (stable channel) / Dart 3.14.x.
- Visual Studio 2022 ou mais recente com workload **Desktop development with C++**, MSVC, CMake e Windows SDK.
- Git opcional, para versionamento e publicação manual.

Não é necessário instalar .NET SDK nem WebView2 para esta versão. O Flutter SDK e o toolchain C++ são requisitos de desenvolvimento/compilação; não são necessários para executar o pacote Release.

## Compilar para Windows x64

1. Instale o Flutter SDK 3.50.x e coloque `flutter\bin` no `PATH`.
2. Instale o Visual Studio com **Desktop development with C++** (inclua MSVC, CMake e Windows 10/11 SDK).
3. Abra um terminal novo e execute `flutter doctor -v`. Corrija os itens de Windows desktop.
4. Extraia o projeto e execute `GERAR-APP.bat`.
5. O processo valida Flutter 3.50.0 ou superior, cria a pasta `windows/` se necessário, baixa os pacotes, gera o código Drift, formata, analisa, testa e compila.
6. O pacote final será criado em `dist/TDP-Racing-Next-2.2.10-windows-x64.zip`. Ele contém o executável, as DLLs e a pasta `data` necessários para executar o app.
7. Caso `flutter test` falhe, consulte `logs/flutter-test.log`, que agora contém o relatório expandido com o teste e a mensagem exata.

Para corrigir a resolução dos pacotes, gerar o código Drift, analisar, testar e abrir o app em modo desenvolvimento, use `REPARAR-E-ABRIR.bat`. O atalho `EXECUTAR-DESENVOLVIMENTO.bat` executa o mesmo fluxo. Para gerar o pacote Release, use `GERAR-APP.bat`.

## Comandos manuais

```powershell
flutter config --enable-windows-desktop
flutter create --project-name=tdp_racing_next --platforms=windows .
flutter clean
flutter pub get

# Resolve Dart from the same Flutter installation found in PATH:
$flutterCommand = (Get-Command flutter).Source
$flutterBin = Split-Path -Parent $flutterCommand
$flutterRoot = Split-Path -Parent $flutterBin
$dartExe = Join-Path $flutterRoot 'bin\cache\dart-sdk\bin\dart.exe'
$env:FLUTTER_ROOT = $flutterRoot
& $dartExe run build_runner build --delete-conflicting-outputs
& $dartExe format lib test
flutter analyze --no-fatal-infos
flutter test
flutter build windows --release
```

## Correção do erro `package:flutter/material.dart` não encontrado

Se o analisador mostrar que `package:flutter/material.dart`, `flutter_riverpod` ou `flutter_lints` não existem, confira se as dependências foram restauradas. Não execute `flutter analyze --no-pub` em uma cópia recém-extraída: `--no-pub` impede que o Flutter resolva os pacotes.

Use `REPARAR-E-ABRIR.bat`. Ele executa, nesta ordem, `flutter clean`, `flutter pub get`, geração do Drift com `build_runner`, formatação, `flutter analyze --no-fatal-infos`, `flutter test` e `flutter run -d windows`. Informações de estilo não bloqueiam a abertura; warnings e errors continuam bloqueando. Também seleciona o `dart.exe` que pertence exatamente ao Flutter encontrado no PATH, evitando conflitos com instalações antigas do Dart.

O arquivo `lib/data/database/app_database.g.dart` é gerado automaticamente pelo Drift; não o crie manualmente. Se a geração falhar, o atalho interrompe o processo e grava o log em `logs/repair-and-run-windows.log`.

## Organização

```text
lib/
  core/        tema, providers, widgets e serviços comuns
  data/        Drift/SQLite e repositórios
  domain/      modelos e regras de cálculo
  features/    dashboard, classificação, pilotos, corridas, simulações, guia, importação e configurações
assets/        dados iniciais, mapas e identidade
scripts/       build Windows
 test/         testes de regras e importação
```

## Armazenamento e segurança dos dados

- SQLite: diretório de documentos do usuário (`tdp_racing_next.sqlite`, via Drift).
- Fotos: diretório de suporte do aplicativo, separadas da pasta do executável.
- Os mapas locais cobrem KGV 111/113/115/145 e Dream Car.
- Cada importação é transacional e recebe um identificador de lote.
- Há chave única por combinação corrida/piloto, impedindo importar duas vezes o mesmo resultado na mesma etapa.
- Resultados repetidos da mesma corrida/piloto são ignorados; a importação é rejeitada se nada novo for inserido.
- Restaurar backup substitui o banco; a interface pede confirmação. Faça um backup antes.
- A exportação GitHub cria um arquivo de site estático; ela não faz `git push` nem publica no repositório.

## Limitações conhecidas

- O build real do Windows precisa ser feito em uma máquina com Flutter e Visual Studio C++ instalados. O ambiente em que este pacote foi preparado não dispõe do Flutter SDK, portanto não foi possível produzir ou executar o `.exe` aqui.
- Fotos remotas de origem podem depender de conexão; fotos que você importar no app ficam armazenadas localmente.
- A configuração histórica exata do KGV deve ser confirmada por etapa; a base inicial usa o mapa visual KGV 113 como referência.


## Correção de compilação 2.0.2

Esta versão corrige o parser do Windows PowerShell 5.1 no script `scripts/build_windows.ps1`. A atualização removeu o uso de uma expressão regular para editar `main.cpp` e substituiu o texto de execução multilinha por uma lista de linhas, evitando conflitos de aspas e here-strings. O script é salvo com BOM UTF-8 para compatibilidade com Windows PowerShell 5.1.


## Correção 2.0.2

- Atualizado o constraint `intl` de `0.20.2` para `^0.20.3`, compatível com a versão de `flutter_localizations` incluída no Flutter 3.50.3.
- Atualizada a versão do aplicativo e o nome do pacote de build para 2.0.2.


## Correção de execução do build_runner 2.0.3

O script de build agora resolve o `dart.exe` que vem dentro da mesma instalação Flutter encontrada no PATH (`bin/cache/dart-sdk/bin/dart.exe`) e o invoca diretamente. Isso evita passar pelo `dart.bat`, que pode reentrar no bootstrap de versão do engine e falhar quando há entradas antigas de Flutter/Dart ou `FLUTTER_ROOT` divergente no ambiente Windows. O comando `flutter pub get` continua sendo executado pelo Flutter selecionado.

Não é necessário configurar um Dart SDK separado. O Dart usado para geração de código e formatação é o que acompanha o Flutter localizado no PATH.


Observação: o script GERAR-APP.bat descobre automaticamente o caminho do Flutter e usa o `dart.exe` da mesma instalação, sem invocar `dart.bat`. Isso evita falhas do bootstrap `Unable to determine engine version` causadas por caminhos de SDK divergentes.


## Correção 2.0.6 — exportação GitHub

- Corrigido erro de sintaxe Dart no JavaScript exportado: o seletor DOM deixou de usar `$()` dentro da string interpolada Dart e passou a usar `byId()`.
- Atualizada a versão do pacote para 2.0.6.


## Correção 2.0.6 — tipagem do backup e parser Excel

- Serialização de lotes de importação tipada explicitamente com `ImportBatch` e lista de mapas serializados.
- Fórmulas Excel sem texto agora são normalizadas para string vazia, evitando retorno `String?` em parser que retorna `String`.
- Mantidos os testes de importação e o fluxo de compilação; não removemos nem ignoramos etapas de validação.


## Correções de compilação 2.0.6

- Restrição única de resultado (`race_id`, `driver_id`) declarada com `customConstraints`, evitando divergências na assinatura `uniqueKeys` entre versões Drift.
- `ImportBatches` nomeia sua classe de linha explicitamente como `ImportBatch` com `@DataClassName`.
- O leitor XLSX normaliza rich text nulo para string vazia.
- O teste de widget próprio substitui o `MyApp` de exemplo que `flutter create` adiciona em projetos novos.
- `flutter analyze --no-fatal-infos` interrompe a compilação quando encontra warnings ou errors; sugestões informativas continuam no log sem impedir o empacotamento.
- Testes cobrem CSV, XLSX e o componente de cartão.
