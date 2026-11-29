# JOYJOY — ficha do cliente

> Cliente da base lojajoyjoy. Como as marcas funcionam: [ADR-0015](../../docs/adr/0015-flavors-multi-cliente-web.md).
> Instruções de desenvolvimento: [README principal](../../README.md).

## Cliente

| | |
|---|---|
| Loja | **JOYJOY**, roupas femininas e masculinas |
| Responsável | Ana |
| WhatsApp da loja | +55 81 98632-3686 (`5581986323686`, gravado em `store_settings`, não no código) |
| `BRAND` | `joyjoy` |
| Status | PR-01 a PR-11 + CI na `main`. **Marco 3: Ana validando** |

## Online

| | |
|---|---|
| Site (temporário) | https://pimenteldiogo.github.io/lojajoyjoy/ (GitHub Pages — ADR-0013) |
| Site final | Vercel + domínio próprio (ADR-0012; domínio a definir) |
| Supabase | projeto `rwhduexczhpihdsitlro` |
| Auth (painel Supabase) | Cadastro público desligado. Site URL e Redirect = `https://pimenteldiogo.github.io/lojajoyjoy/**` |
| Variables do deploy | `SUPABASE_URL`, `SUPABASE_ANON_KEY` (públicas). Com o ADR-0015, ficam no GitHub Environment `joyjoy` |
| Go-live | [CHECKLIST-GO-LIVE.md](../../docs/plano/CHECKLIST-GO-LIVE.md) |

As migrations só são aplicadas com `supabase db push` a partir da `main`.

## Marca

| Token | Valor | Onde |
|---|---|---|
| Cor principal | terracota `#B04E1C` | `lib/brands/joyjoy.dart` |
| Laranja do logo | `#E0662A` (`appColors.brand`, só gráficos) | `lib/brands/joyjoy.dart` |
| Fundo | creme `#FCF3EA` | `lib/brands/joyjoy.dart`, `brand.json` |
| Feminino / Masculino | rosa (`tertiaryContainer`) / azul (`secondaryContainer`) | `lib/brands/joyjoy.dart` |
| Wordmark | Cormorant Garamond 600, caixa alta espaçada | `lib/core/theme/app_typography.dart` |
| Textos | Inter e Poppins (embutidas em `assets/google_fonts/`) | `lib/core/theme/app_typography.dart` |
| Logo | `assets/logo.png` (nesta pasta) | — |
| Ícones e preview | `web/favicon.png`, `web/icons/*` (nesta pasta; inclui `og-image.png`) | — |

Aplicar a marca antes de rodar ou buildar: `fvm dart run tool/brand/prepare.dart joyjoy`.

Design system: [ADR-0009](../../docs/adr/0009-design-system-pastel-dark.md) ·
Referências visuais: [docs/design/referencias.md](../../docs/design/referencias.md).

## Pendências do cliente

- Domínio próprio.
- Tabela de tamanhos.
