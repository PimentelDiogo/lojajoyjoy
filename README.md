# lojajoyjoy — loja web com pedido no WhatsApp

[![CI](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/ci.yml/badge.svg)](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/ci.yml)
[![Database](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/database.yml/badge.svg)](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/database.yml)
[![Deploy](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/deploy-pages.yml/badge.svg)](https://github.com/PimentelDiogo/lojajoyjoy/actions/workflows/deploy-pages.yml)

Base de código de uma loja web acessada por um link único (bio do Instagram, WhatsApp,
navegador). A cliente monta o carrinho e **finaliza o pedido no WhatsApp da loja** com a
mensagem pronta. A lojista tem um painel com peças, estoque, pedidos e relatórios de origem
dos clientes.

O projeto nasceu para a **JOYJOY** e está sendo preparado para atender **outros clientes com
a mesma base**: uma marca por build, com banco e site próprios
([ADR-0015](docs/adr/0015-flavors-multi-cliente-web.md), proposto).

**Stack:** Flutter Web · Clean Architecture · GetX (estado, DI e rotas) · Supabase.

## Clientes

Cada cliente tem um README próprio com contato, URLs, projeto Supabase, marca e status.

| Cliente | `BRAND` | Status | Ficha |
|---|---|---|---|
| JOYJOY (Ana) | `joyjoy` | Em validação (Marco 3) | [brands/joyjoy/README.md](brands/joyjoy/README.md) |
| Maria Ateliê | `maria-atelie` | Possível cliente (a confirmar) | [brands/maria-atelie/README.md](brands/maria-atelie/README.md) |

> A marca é escolhida no build: `--dart-define=BRAND=<id>`, mais os arquivos de
> `brands/<id>/` aplicados pelo `prepare`. A Maria Ateliê usa cores e logo **provisórios**
> (verde e dourado), só para validar o mecanismo.

## Documentação

- Decisões: [`docs/adr/`](docs/adr/README.md)
- Especificação: [`docs/sdd/SDD.md`](docs/sdd/SDD.md)
- Plano do MVP: [`docs/plano/PLANO-EXECUCAO-MVP.md`](docs/plano/PLANO-EXECUCAO-MVP.md)
- Referências visuais: [`docs/design/referencias.md`](docs/design/referencias.md)

## Pré-requisitos

| Ferramenta | Instalação |
|---|---|
| [FVM](https://fvm.app) | Versão do Flutter fixada em `.fvmrc` (**3.44.9**). Rode `fvm install` na raiz |
| Docker Desktop | Necessário para o Supabase local |
| Supabase CLI | `brew install supabase/tap/supabase` |

> Sempre use `fvm flutter ...` neste projeto (a máquina pode ter outra versão global).

## Rodando localmente

### 1. Banco (Supabase local — Docker precisa estar aberto)

O schema é o mesmo para todos os clientes. O seed é só mock de desenvolvimento.

```bash
supabase start          # sobe Postgres 17, API, Auth, Storage e Studio
supabase db reset       # recria o banco: migrations + seed (dados fictícios)
supabase test db        # testes pgTAP (RLS e regras)
```

| Serviço | URL |
|---|---|
| API | http://127.0.0.1:54321 |
| Studio (painel) | http://127.0.0.1:54323 |
| Postgres | `postgresql://postgres:postgres@127.0.0.1:54322/postgres` |
| E-mails de teste (Mailpit) | http://127.0.0.1:54324 |

O admin local (seed) e a senha provisória estão em `supabase/seed.sql`. Só valem no ambiente
local.

### 2. App

```bash
fvm install                          # baixa o Flutter da versão do projeto
fvm flutter pub get

cp env/example.json env/local.json   # env/*.json fica fora do git
# cole a ANON_KEY de `supabase status` em env/local.json

# Marca (obrigatório: web/index.html, manifest, ícones e logo são gerados aqui)
fvm dart run tool/brand/prepare.dart joyjoy
fvm flutter run -d chrome --web-port 8080 \
  --dart-define=BRAND=joyjoy --dart-define-from-file=env/local.json
```

Para trocar de marca, rode o `prepare` da outra e mude o `BRAND`. Se os dois não baterem, o
app abre uma tela de erro dizendo qual comando rodar.

| Para mudar | Onde |
|---|---|
| Cores, nome da loja | `lib/brands/<id>.dart` (registrar em `lib/brands/brands.dart`) |
| Logo, favicon, ícones, og-image | `brands/<id>/assets/` e `brands/<id>/web/` |
| Título, descrição e cores do splash/PWA | `brands/<id>/brand.json` |
| HTML e manifest (todas as marcas) | `tool/brand/templates/` (**não** editar `web/index.html`, que é gerado) |

## Qualidade

```bash
fvm dart format lib test
fvm flutter analyze                  # very_good_analysis
fvm flutter test
fvm flutter build web --release --wasm
```

## CI/CD (GitHub Actions — ADR-0013)

| Workflow | Quando | O que faz |
|---|---|---|
| `ci.yml` | todo push/PR | format, analyze, testes, build `--wasm` |
| `database.yml` | mudanças em `supabase/`, `data/`, integração | Supabase no runner + pgTAP + integração |
| `deploy-pages.yml` | push na `main` / manual | publica a JOYJOY no GitHub Pages (temporário). Marca = Variable `BRAND`, padrão `joyjoy` |
| `deploy-vercel.yml` | quando `VERCEL_PROJECT_ID` existir | publica na Vercel (ADR-0012). Marca = Variable `BRAND`, padrão `joyjoy` |

O GitHub Pages serve **um site por repositório**. Com mais de um cliente, cada um ganha um
projeto na Vercel, um GitHub Environment com as próprias Variables (`SUPABASE_URL`,
`SUPABASE_ANON_KEY`…) e um projeto Supabase (ADR-0015). A service key do Supabase **nunca**
vai para o app, o repositório ou as Variables.

## Estrutura

```
lib/
├── main.dart          # bootstrap (URL por path, Env)
├── app/               # GetMaterialApp, rotas, bindings, middlewares
├── brands/            # BrandConfig de cada cliente (cores, nome) — ADR-0015
├── core/              # config, errors (Result/Failure), usecase, state (UiState), theme, widgets
└── features/          # uma pasta por feature: data / domain / presentation
brands/
└── <cliente>/         # ficha (README), brand.json, assets/ (logo) e web/ (ícones, og-image)
tool/brand/            # prepare.dart + templates do index.html e manifest.json
supabase/              # migrations, testes pgTAP, seed (iguais para todos os clientes)
```
