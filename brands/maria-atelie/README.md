# Maria Ateliê — ficha do cliente

> Possível cliente da base lojajoyjoy, **ainda não confirmado**. Como as marcas funcionam:
> [ADR-0015](../../docs/adr/0015-flavors-multi-cliente-web.md).
> Os campos marcados _a definir_ são preenchidos quando o cliente fechar.

## Cliente

| | |
|---|---|
| Loja | **Maria Ateliê**, segmento _a definir_ |
| Responsável | _a definir_ |
| WhatsApp da loja | _a definir_ (vai para `store_settings` do projeto Supabase dela) |
| `BRAND` | `maria-atelie` |
| Status | Possível cliente (a confirmar) |

## Diferenças de produto em relação à JOYJOY

Levantar antes de começar. Qualquer diferença vira configuração (`store_settings` ou
`BrandFeatures`), nunca `if (brand == ...)` nas telas (ADR-0015).

- [ ] Público: só feminino, só masculino ou os dois? (A landing hoje pede para escolher Feminino/Masculino.)
- [ ] Categorias e tamanhos (peças sob medida? encomenda?)
- [ ] Retirada, entrega e formas de pagamento
- [ ] Instagram da loja

## Online

| | |
|---|---|
| Site | Vercel + domínio próprio (_a definir_) |
| Supabase | projeto próprio (_a criar_) |
| GitHub Environment | `maria-atelie` com `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SITE_URL`, `VERCEL_PROJECT_ID` |

## Marca

**Provisória**, só para validar o flavor. Trocar quando a marca real chegar.

| Item | Valor provisório | Onde |
|---|---|---|
| Cor principal | verde escuro `#2E6B3F` | `lib/brands/maria_atelie.dart` |
| Containers / Feminino | verde claro `#D5EDD3` / `#E1F2DC` | `lib/brands/maria_atelie.dart` |
| Masculino / gráficos | amarelo dourado `#F6E7B8` / `#A8831A` (splash `#C9A227`) | `lib/brands/maria_atelie.dart`, `brand.json` |
| Fundo | off-white esverdeado `#F7F8F0` | `lib/brands/maria_atelie.dart`, `brand.json` |
| Fontes | as mesmas da JOYJOY (Cormorant / Poppins / Inter) | `lib/core/theme/app_typography.dart` |
| Logo, favicon, ícones, og-image | monograma "MA" gerado (verde + dourado) | `assets/`, `web/` nesta pasta |

Testar: `fvm dart run tool/brand/prepare.dart maria-atelie` e depois
`fvm flutter run ... --dart-define=BRAND=maria-atelie`.

## Checklist para colocar no ar

1. [x] Seleção de marca por `BRAND` (ADR-0015, passos 1 e 2).
2. [ ] Trocar a paleta e o logo provisórios pelos reais (`lib/brands/maria_atelie.dart`,
       `brand.json`, `assets/logo.png`, `web/`).
3. [ ] Projeto Supabase criado e `supabase db push` aplicado a partir da `main`.
4. [ ] Auth do projeto: cadastro público desligado, Site URL e Redirect no domínio dela, e
       o template `supabase/templates/recovery.html` copiado.
5. [ ] Admin criado (senha forte, `PasswordRules`) e registrado em `admin_users`.
6. [ ] `store_settings` preenchido: nome, WhatsApp, Instagram, endereço, pagamentos.
7. [ ] Projeto Vercel, domínio e GitHub Environment `maria-atelie` configurados.
8. [ ] Preview do link testado no WhatsApp e no Instagram (nome e og-image corretos).
