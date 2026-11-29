# ADR-0015 — Flavors por cliente no Flutter Web (uma base, várias lojas)

- **Status:** Proposto. Passos 1 e 2 do plano implementados na branch `feat/flavors-multi-cliente`
  (marcas `joyjoy` e `maria-atelie`, esta com paleta provisória).
- **Data:** 2026-11-29

## Contexto

O projeto nasceu para a loja **JOYJOY** (Ana), mas existe a possibilidade de atender outros
clientes com o mesmo produto: vitrine, carrinho, pedido finalizado no WhatsApp e admin com
estoque. O primeiro candidato é a **Maria Ateliê**.

Hoje uma parte da loja **já é dado**. Fica em `store_settings`, um registro por projeto
Supabase: nome, WhatsApp, Instagram, endereço de retirada, formas de pagamento e loja
aberta/fechada. A **identidade visual**, porém, está fixa no código e nos arquivos
estáticos do web:

| Onde | O que é da JOYJOY |
|---|---|
| `lib/core/config/app_constants.dart` | `storeName = 'JOYJOY'` |
| `lib/core/theme/app_colors.dart` | `AppPalette` (terracota `#B04E1C`, creme `#FCF3EA`, `brand #E0662A`) |
| `lib/core/theme/app_typography.dart` | Cormorant Garamond no wordmark |
| `assets/brand/logo.png` | Logo |
| `web/index.html` | `<title>`, `og:site_name`, `og:title`, descrição, `theme-color`, cores do splash |
| `web/manifest.json`, `web/favicon.png`, `web/icons/*` | Nome do PWA, cores e ícones (inclui a `og-image.png` do preview do WhatsApp) |
| `.github/workflows/deploy-pages.yml` | Um único site e um único par `SUPABASE_URL`/`SUPABASE_ANON_KEY` |

### Por que "flavor" é diferente no web

No Flutter, `--flavor` configura os projetos **nativos** (product flavors do Gradle e schemes
do Xcode). No build web ele não tem efeito: não existe "flavor web" pronto. Num site há três
camadas que precisam trocar de marca, e cada uma é resolvida num momento diferente:

1. **Dart (o app):** tema, nome e fontes. Resolvido na compilação com `--dart-define`.
2. **HTML/PWA estático:** `index.html`, `manifest.json`, favicon, ícones e splash. Esses
   arquivos são lidos **antes** do Flutter carregar. Os robôs de preview (WhatsApp, Instagram,
   Facebook) **não executam JavaScript**: só veem o HTML. Se o `og:title` e a `og:image`
   estiverem errados no arquivo, o link compartilhado mostra a marca errada.
3. **Infra online:** banco (Supabase), hospedagem, domínio e variáveis do deploy.

A camada 2 é o que obriga a decisão a ser **de build** e impede que a marca venha apenas do
banco em tempo de execução.

## Decisão

**Uma base de código e uma branch (`main`). A marca é escolhida no build pela variável
`BRAND`. Cada cliente tem um projeto Supabase e um site próprios.**

### 1. Pasta da marca (`brands/<id>/`)

```
brands/
├── joyjoy/
│   ├── README.md          # ficha do cliente (contato, URLs, projeto Supabase, status)
│   ├── brand.json         # dados estáticos do web: nome, descrição, cores do splash/PWA
│   ├── assets/logo.png    # → copiado para assets/brand/
│   └── web/               # sobrescreve web/: favicon.png, icons/*, og-image.png
└── maria-atelie/
    └── ...
```

Exemplo de `brand.json`, com só o que o HTML e o PWA precisam:

```json
{
  "id": "joyjoy",
  "name": "JOYJOY",
  "description": "Moda feminina e masculina. Escolha suas peças e finalize o pedido pelo WhatsApp.",
  "themeColorLight": "#FCF3EA",
  "themeColorDark": "#1D1916",
  "splashForeground": "#3A2E28",
  "splashAccent": "#E0662A"
}
```

### 2. Camada Dart: `BrandConfig` escolhido em compilação

- `lib/brands/brand_config.dart` define `BrandConfig`: `id`, `storeName`, `lightScheme`,
  `darkScheme`, `brandColor` (o atual `appColors.brand`), fonte do wordmark, pesos embutidos e
  o caminho do logo.
- `lib/brands/joyjoy.dart`, `lib/brands/maria_atelie.dart`: um arquivo por cliente, com os
  tokens que hoje estão em `AppPalette`.
- `lib/brands/current_brand.dart`:

  ```dart
  const _brandId = String.fromEnvironment('BRAND', defaultValue: 'joyjoy');

  BrandConfig get currentBrand => switch (_brandId) {
    'joyjoy' => joyjoyBrand,
    'maria-atelie' => mariaAtelieBrand,
    _ => throw StateError('BRAND desconhecida: $_brandId'),
  };
  ```

  `String.fromEnvironment` é constante de compilação, então o dart2js/dart2wasm descartam os
  ramos das outras marcas.
- `AppPalette`, `AppConstants.storeName`, `AppTypography` e `AppWordmark` passam a **ler do
  `currentBrand`**. Telas e widgets não mudam: continuam usando `context.appColors`,
  `Theme.of` e os tokens (ADR-0009 segue valendo; o que muda é **de onde** vêm os valores).
- Cada brand é injetada por um `BrandConfig` no `InitialBinding`, para que os testes possam
  trocar a marca sem `--dart-define`.

### 3. Camada estática do web: preparo da marca antes do build

- `web/index.html` e `web/manifest.json` saem de `web/` e viram **templates** em
  `tool/brand/templates/`, com marcadores (`__BRAND_NAME__`, `__BRAND_DESCRIPTION__`,
  `__COLOR_BACKGROUND_LIGHT__`…) no mesmo estilo do `__SITE_URL__` que já existe.
- Novo script `dart run tool/brand/prepare.dart <id>`. É em Dart, e não em shell, para rodar
  igual no Windows, no macOS e no CI, sem depender de `jq` nem das diferenças do `sed`:
  1. confere se `brands/<id>/brand.json` existe e tem todos os campos;
  2. copia `brands/<id>/assets/*` para `assets/brand/` e `brands/<id>/web/*` para `web/`
     (ícones, favicon e og-image);
  3. preenche os marcadores do `index.html` e do `manifest.json` com o `brand.json`;
  4. grava `assets/brand/brand_id.txt`. No boot, o app compara esse id com o `BRAND`
     compilado e, se forem diferentes, mostra o `ConfigErrorApp` em vez da vitrine. Isso evita
     um site com o tema de um cliente e o logo de outro.
- Os arquivos gerados (`assets/brand/`, ícones e o `index.html`/`manifest.json` preenchidos)
  saem do git. Ficam versionados só os templates e as pastas `brands/<id>/`.
- `tool/web/finalize_build.sh` continua igual (`__SITE_URL__` e remoção de source maps).
- Assim, **o build de um cliente não publica os arquivos de outro**: o logo da Maria Ateliê
  não fica acessível em `/assets/...` no site da JOYJOY.

### 4. Camada online: um projeto Supabase e um site por cliente

```mermaid
flowchart LR
    MAIN["main<br/>(uma base de código)"] --> CI["GitHub Actions<br/>matriz: brand"]
    CI -- "BRAND=joyjoy<br/>environment: joyjoy" --> B1["build web joyjoy"]
    CI -- "BRAND=maria-atelie<br/>environment: maria-atelie" --> B2["build web maria-atelie"]
    B1 --> H1["Site JOYJOY<br/>(domínio próprio)"]
    B2 --> H2["Site Maria Ateliê<br/>(domínio próprio)"]
    H1 <--> S1[("Supabase<br/>projeto JOYJOY")]
    H2 <--> S2[("Supabase<br/>projeto Maria Ateliê")]
    MIG["supabase/migrations<br/>(as mesmas para todos)"] -. "db push" .-> S1
    MIG -. "db push" .-> S2
```

- **Banco:** um **projeto Supabase por cliente**, todos com as mesmas `supabase/migrations`.
  RLS, RPCs (`create_order`, `confirm_order`…), `is_admin()` e Storage não mudam: o
  isolamento entre clientes é físico. O `store_settings` de cada projeto guarda os dados
  daquela loja. O seed (`supabase/seed.sql`) continua sendo só mock de desenvolvimento.
- **Migrations em todos os clientes:** `supabase db push` passa a rodar **para cada
  projeto**, sempre a partir da `main`, por um script (`tool/db/push_all.sh`) ou por um job
  manual com matriz. Uma migration só está concluída quando foi aplicada em todos.
- **Variáveis do deploy:** um **GitHub Environment por cliente** (`joyjoy`, `maria-atelie`),
  cada um com suas Variables públicas (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SITE_URL`,
  `VERCEL_PROJECT_ID`). A regra do ADR-0013 continua: a service key nunca entra no app, no
  repositório nem em Variables.
- **Hospedagem:** o GitHub Pages publica **um site por repositório**, então não atende mais
  de um cliente. Com o segundo cliente, a hospedagem passa a ser a **Vercel** (ADR-0012), com
  um projeto Vercel e um domínio por cliente. O `deploy-vercel.yml` já existente ganha a
  matriz de marcas. O Pages pode continuar como prévia da JOYJOY até a migração.
- **Auth:** em cada projeto Supabase, Site URL e Redirect apontam para o domínio daquele
  cliente, e o template de recuperação (`supabase/templates/recovery.html`) é copiado no
  painel de cada projeto.

### 5. Desenvolvimento e CI

```bash
fvm dart run tool/brand/prepare.dart joyjoy
fvm flutter run -d chrome --web-port 8080 \
  --dart-define=BRAND=joyjoy --dart-define-from-file=env/joyjoy.local.json
```

- Os arquivos de ambiente passam a ser por cliente: `env/<brand>.local.json` (fora do git),
  com `env/example.json` como modelo.
- `ci.yml`: format, analyze e testes rodam uma vez, com a JOYJOY preparada. O **build `--wasm`
  roda para cada pasta em `brands/`**.
- Os deploys leem a Variable `BRAND`. **Sem ela, publicam a JOYJOY**: a `main` continua
  publicando o mesmo site de antes, sem configuração nova.
- `app_theme_test.dart` passa a percorrer **todas** as marcas registradas. Uma paleta nova
  que não passe no contraste AA reprova o CI.
- Um teste confere que toda marca em `lib/brands/` tem a pasta `brands/<id>/` com
  `brand.json`, logo e ícones, e vice-versa.

### Fora do escopo deste ADR

- **Diferenças de produto entre clientes.** Exemplo: uma loja só feminina, sem a escolha
  Feminino/Masculino da landing, ou categorias diferentes. Se aparecer, entra como
  configuração em `store_settings` ou como `BrandFeatures` no `BrandConfig`. **Nunca** como
  `if (brand == 'x')` espalhado pelas telas. Isso ganha um ADR próprio quando houver o caso
  concreto.
- Renomear o pacote Dart `joyjoy` e a classe `JoyJoyApp`. São nomes internos, invisíveis ao
  cliente; podem mudar depois num PR só de refatoração.

## Alternativas consideradas

| Alternativa | Por que não |
|---|---|
| **Uma branch por cliente** (`cliente/joyjoy`, `cliente/maria-atelie`) | Toda correção (como os fixes do seletor de fotos nos PRs #10 e #11) teria que ser levada para N branches. As branches divergem e os merges ficam cada vez mais caros. Migrations aplicadas fora de ordem entre branches quebram o `db push`. O CI passa a validar N versões diferentes do código. |
| **Um fork (repositório) por cliente** | Os mesmos problemas das branches, e ainda sem um lugar único para issues e CI. |
| **`--flavor` nativo do Flutter** | Atua em Android/iOS (Gradle/Xcode); o build web não usa. O projeto é só web (ADR-0001). |
| **Marca 100% em tempo de execução** (cores e logo em `store_settings`, um build para todos) | Os robôs de preview do WhatsApp/Instagram leem só o HTML estático: `og:title`, `og:image`, favicon e manifest ficariam genéricos ou errados. O splash e o primeiro quadro apareceriam com o tema errado até a consulta ao banco terminar, e o navegador do Instagram já é lento. Também perde o teste de contraste AA no CI, já que a cor viria digitada pelo cliente. |
| **Multi-tenant num banco e num deploy** (`store_id` em todas as tabelas, loja escolhida pelo domínio) | Exige reescrever RLS, RPCs e testes pgTAP com `store_id`, e um erro de política vazaria pedidos entre clientes. O HTML estático continuaria precisando ser por domínio, o que pede um servidor (edge) só para isso. Só compensa com muitos clientes; com 2 ou 3 é complexidade sem retorno. |

## Consequências

- **+** Uma correção ou feature nova chega a todos os clientes no mesmo merge na `main`.
- **+** O isolamento entre clientes é total: banco, Auth, Storage e site separados. Não há
  risco de um pedido ou uma cliente aparecer na loja errada.
- **+** O preview do link no WhatsApp e no Instagram sai certo para cada marca, porque o HTML
  de cada site já é gerado com o nome e a imagem dela.
- **+** A troca de marca no código fica concentrada em `lib/brands/` e `brands/`. Telas,
  controllers e o domínio não mudam.
- **−** Cada cliente novo é um projeto Supabase e um projeto Vercel a criar e configurar
  (checklist por cliente no `brands/<id>/README.md`). Com plano gratuito, o Supabase pausa
  projetos inativos e limita a quantidade; isso precisa ser revisto por cliente.
- **−** As migrations passam a ter N destinos. Esquecer um projeto deixa um cliente com o
  schema atrasado. É mitigado pelo script ou job único de `db push`.
- **−** O build e o deploy são N vezes mais longos (matriz). Aceitável enquanto forem poucos
  clientes.
- **−** Depende da decisão de hospedagem (ADR-0012): o GitHub Pages não serve mais de um
  cliente.

### 6. Como a Vercel sabe qual marca publicar

A Vercel **não precisa saber nada de marca**. Ela só recebe o site pronto:

1. Cada cliente tem um **projeto Vercel próprio**, com o domínio dele (ex.: `joyjoy.com.br`,
   `mariaatelie.com.br`).
2. Cada cliente tem um **GitHub Environment** com `BRAND`, `VERCEL_PROJECT_ID`, `SITE_URL`,
   `SUPABASE_URL` e `SUPABASE_ANON_KEY`. O `VERCEL_TOKEN` e o `VERCEL_ORG_ID` são os mesmos
   para todos.
3. O GitHub Actions faz o build (prepare + `flutter build web --dart-define=BRAND=...`) e envia
   a pasta `build/web` já pronta para o `VERCEL_PROJECT_ID` daquele Environment
   (`vercel deploy build/web`, como o `deploy-vercel.yml` já faz). O resultado é: Environment
   `joyjoy` → projeto Vercel da JOYJOY; Environment `maria-atelie` → projeto da Maria.

```mermaid
flowchart LR
    GA["GitHub Actions<br/>(push na main)"] --> E1["Environment joyjoy<br/>BRAND=joyjoy<br/>VERCEL_PROJECT_ID=A"]
    GA --> E2["Environment maria-atelie<br/>BRAND=maria-atelie<br/>VERCEL_PROJECT_ID=B"]
    E1 -- "build/web pronto" --> V1["Projeto Vercel A<br/>joyjoy.com.br"]
    E2 -- "build/web pronto" --> V2["Projeto Vercel B<br/>domínio da Maria"]
```

Por que não deixar a Vercel buildar: a imagem de build dela não tem Flutter. Seria preciso
instalar o SDK a cada deploy, que fica lento e com versão difícil de fixar (o `.fvmrc`).
Buildando no Actions, a versão do Flutter é a mesma do CI.

Enquanto só a JOYJOY existir, nada muda: o `deploy-vercel.yml` continua desligado até existir
`VERCEL_PROJECT_ID`, e o Pages segue publicando a JOYJOY. Com o segundo cliente, o
`deploy-vercel.yml` passa a usar `strategy.matrix` com um `environment` por marca.

## Plano de implementação (quando for aceito)

1. ✅ Criar o `BrandConfig` e mover os tokens da JOYJOY para `lib/brands/joyjoy.dart`, sem
   mudança visual. Os testes atuais (golden, contraste) precisam passar iguais.
2. ✅ Transformar `web/index.html` e `web/manifest.json` em templates, criar `brands/joyjoy/` e
   `tool/brand/prepare.dart`, e ajustar `.gitignore`, `ci.yml` e os deploys para chamar o
   prepare.
3. Criar GitHub Environments por cliente e a matriz no build e no deploy (Vercel).
4. Criar `tool/db/push_all.sh` para aplicar as migrations em todos os projetos.
5. Cadastrar a Maria Ateliê: `lib/brands/maria_atelie.dart` e `brands/maria-atelie/` já
   existem, com paleta e logo **provisórios**. Faltam a marca real, o projeto Supabase e o
   projeto Vercel.
