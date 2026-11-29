# ADR-0016 — Segmentos de negócio (loja, restaurante, agendamento)

- **Status:** Proposto. É uma **direção**: nenhum código é escrito antes do primeiro cliente
  real de um segmento novo (ver "Quando implementar").
- **Data:** 2026-11-29
- **Depende de:** ADR-0015 (uma base, várias marcas)

## Contexto

O ADR-0015 permite atender vários clientes **do mesmo tipo de negócio** (lojas de roupa) com
uma base de código. Há a possibilidade de levar a mesma ideia para outros negócios em que o
cliente pede um produto ou serviço e o estabelecimento **confirma**: restaurantes,
barbearias, salões, ateliês sob encomenda.

### O que já é genérico

| Parte | Onde | Serve para qualquer segmento? |
|---|---|---|
| Marca por cliente | `lib/brands/`, `brands/` (ADR-0015) | Sim |
| Configuração da loja (aberta/fechada, WhatsApp, Instagram, endereço, pagamentos) | feature `store`, `store_settings` | Sim |
| Pedido registrado no banco + finalização no WhatsApp | feature `order`, `create_order`, `OrderMessage` (ADR-0005) | Sim, no conceito; os itens mudam |
| Confirmar / cancelar pelo admin | `confirm_order`, `cancel_order`, `/admin/pedidos` (ADR-0006) | Sim, no conceito; o efeito da confirmação muda |
| Login e área administrativa | `features/admin`, `AdminShell`, `is_admin()` (ADR-0011) | Sim |
| Origem do tráfego | feature `tracking` (ADR-0007) | Sim |
| Tema, responsividade, CI, deploy, banco por cliente | ADR-0009, 0010, 0013, 0015 | Sim |

### O que é específico de moda

- Variações de **tamanho e cor** (`SizeOrder`, `ColorSelector`, `SizeSelector`).
- **Estoque por variação**, que baixa na confirmação (`stock_movements`, `adjust_stock`).
- A entrada **Feminino / Masculino** (`Gender`) na landing.
- Textos como "peça", "Avise-me", "Últimas unidades".

### O que muda em cada segmento

| | **Moda (hoje)** | **Restaurante** | **Agendamento** (barbearia, salão) |
|---|---|---|---|
| O que se escolhe | peça + tamanho/cor | prato + adicionais + observação | serviço + profissional + dia e horário |
| Recurso limitado | estoque por variação | disponibilidade do dia ("esgotado hoje") | **agenda** do profissional |
| Carrinho | sim | sim (pedido mínimo, taxa por bairro) | em geral não (um agendamento) |
| Efeito da confirmação | baixa estoque | inicia o preparo (recebido → preparo → saiu → entregue) | reserva o horário |
| Regra crítica no banco | não vender sem estoque | aceitar só dentro do horário de funcionamento | **nunca dois agendamentos no mesmo horário do mesmo profissional** |
| Reaproveitamento estimado | — | ~60–70% | ~40–50% |

O restaurante é uma **variação da loja**: catálogo e carrinho continuam, mudam as opções do
item e o fluxo depois da confirmação. O agendamento é **outro domínio**: profissionais,
duração dos serviços, jornada, folgas, cálculo de horários livres e bloqueio de conflito
(ex.: `exclude using gist` no Postgres).

## Decisão

### 1. Segmento é um atributo da marca, escolhido no build

- `BrandConfig` ganha `segment`, um enum `Segment { moda, restaurante, agendamento }`, e o
  `brand.json` ganha o campo `"segment"`. O `prepare.dart` valida que os dois batem.
- O segmento é **de build**, como o `BRAND`. Um cliente não muda de segmento em tempo de
  execução.

### 2. Módulos: núcleo compartilhado + módulo do segmento

```mermaid
flowchart TB
    subgraph Nucleo["Núcleo (todos os segmentos)"]
      STORE["store"] --- ORDER["order"] --- ADMIN["admin (shell, auth)"] --- TRACK["tracking"] --- BRAND["brands / tema"]
    end
    subgraph Moda["Segmento moda"]
      CAT["catalog + variações + estoque"]
      CART1["cart"]
    end
    subgraph Rest["Segmento restaurante"]
      MENU["menu + adicionais + disponibilidade"]
      CART2["cart"]
      DELIV["entrega / status de preparo"]
    end
    subgraph Agenda["Segmento agendamento"]
      BOOK["booking: serviços, profissionais, horários"]
    end
    Nucleo --> Moda
    Nucleo --> Rest
    Nucleo --> Agenda
```

- Cada segmento registra **as próprias rotas, bindings e itens do menu do admin**, por
  exemplo `segmentModule(currentBrand.segment)` no `AppPages` e no `AdminShell`. As rotas de
  um segmento não existem no build de outro: elas caem no 404 do `StrictRouteMiddleware`.
- A feature de um segmento **não importa** a de outro. O núcleo não conhece os segmentos: ele
  expõe contratos (ex.: `OrderItem` com descrição e preço já calculados pelo servidor), e o
  segmento preenche esses contratos.
- `cart` sai da lista de "features compartilhadas" e passa a ser **dos segmentos que vendem
  itens** (moda, restaurante).
- **Nunca** `if (segment == ...)` espalhado pelas telas, pela mesma regra do ADR-0015 para
  marcas. Diferenças pequenas viram configuração; diferenças grandes viram módulo.

### 3. Textos por segmento

Vocabulário em um arquivo por segmento (`AppTexts`): "peça" / "prato" / "serviço",
"Finalizar pedido" / "Agendar", "Últimas unidades" / "Esgotado hoje". O que hoje está
escrito direto nas telas compartilhadas (carrinho, pedido, admin) vai para lá aos poucos,
**começando já**: texto novo em tela compartilhada não deve ser específico de moda.

### 4. Um schema de banco para todos os clientes

- Todas as migrations vão para **todos** os projetos Supabase, de qualquer segmento. As
  tabelas de um segmento que o cliente não usa ficam vazias e sem acesso.
- Assim continua valendo o que o ADR-0015 já definiu: `db push` igual para todos, e os testes
  pgTAP rodam uma vez só.
- `store_settings` ganha a coluna `segment` (preenchida na criação do projeto). As RPCs de um
  segmento verificam essa coluna e recusam chamadas de outro
  segmento (defesa no banco, já que a segurança não pode depender do build).
- Migrations novas são **aditivas**: um segmento novo não altera as tabelas que outro já usa
  em produção.

### 5. Gerador de cliente novo

```bash
dart run tool/brand/new.dart --id barbearia-x --name "Barbearia X" --segment agendamento
```

Cria `brands/<id>/` (`brand.json`, README a partir do modelo do segmento, logo e ícones
provisórios), `lib/brands/<id>.dart` com uma paleta inicial e o registro em `allBrands`. A
ficha do cliente já vem com o checklist do segmento (ex.: o de agendamento pergunta pelos
profissionais e pela jornada).

### 6. Documentação por segmento

| Documento | Quando |
|---|---|
| Este ADR (direção) | agora |
| SDD do segmento: requisitos, modelo de dados, fluxos e testes (`docs/sdd/segmentos/<segmento>.md`) | antes do primeiro PR do segmento |
| Plano de execução do segmento (`docs/plano/`) | junto com o SDD |
| ADR da regra crítica do segmento (ex.: anticonflito de agenda) | quando a regra for desenhada |
| Modelo de ficha do cliente (`tool/brand/templates/README-<segmento>.md`) | com o gerador |

## Quando implementar

- **Agora:** nada de código. Só vale a regra do item 3: não colocar mais coisa específica de
  moda em partes compartilhadas (`order`, `cart`, `admin`, `store`).
- **Primeiro cliente de restaurante ou agendamento fechado:** primeiro a base de segmentos
  (itens 1, 2, 3 e 5), depois o módulo do segmento, **desenhado com esse cliente**, como a
  JOYJOY foi desenhada com a Ana. Generalizar antes de ter um caso real tende a errar a
  abstração.

### Estimativa (ordem de grandeza; régua: MVP da JOYJOY = 11 PRs)

| Trabalho | Código | Documentação |
|---|---|---|
| Base de segmentos (enum, módulos, textos, gerador) | 2–3 PRs | este ADR + atualização do SDD |
| Restaurante | 4–6 PRs | SDD + plano do segmento |
| Agendamento | 6–8 PRs | SDD + plano + ADR da regra anticonflito |

## Alternativas consideradas

| Alternativa | Por que não |
|---|---|
| **Um repositório / produto por segmento** (copiar a base para "restaurante") | As correções do núcleo (pedido, admin, auth, deploy) teriam que ser feitas em vários lugares, os mesmos problemas das branches por cliente do ADR-0015. |
| **Generalizar tudo agora** (um "item" abstrato que serve para peça, prato e serviço) | Sem um cliente real, a abstração é chute; o custo é pago hoje e o benefício talvez nunca chegue. E complica o código da JOYJOY, que está em validação. |
| **`if (segment == ...)` nas telas existentes** | Cresce rápido, mistura regras de negócio diferentes e cada mudança arrisca quebrar outro segmento. |
| **Schema diferente por segmento** (migrations só do segmento do cliente) | `db push` e testes diferentes por cliente; perde a garantia do ADR-0015 de "mesmo schema para todos". |
| **Agendamento dentro do carrinho** (horário como "variação" do serviço) | Horário não é estoque: tem duração, conflito entre serviços diferentes do mesmo profissional, remarcação. Forçar no modelo de produto geraria bugs de agenda dupla. |

## Consequências

- **+** A JOYJOY não muda: moda vira o primeiro segmento, com o código atual.
- **+** Melhorias do núcleo (admin, pedidos, rastreamento, deploy) chegam a todos os
  segmentos e clientes de uma vez.
- **+** Um cliente novo de um segmento que já existe custa só configuração (gerador + marca +
  Supabase + Vercel).
- **−** O núcleo precisa de disciplina: contratos estáveis entre `order` e os segmentos, e
  revisão para não vazar regra de segmento no núcleo.
- **−** Todo projeto Supabase carrega tabelas de segmentos que não usa (vazias; custo
  desprezível, mas aumenta a superfície que os testes de RLS precisam cobrir).
- **−** Agendamento é um investimento grande (~metade de um MVP novo) e só se paga com mais
  de um cliente do segmento.
