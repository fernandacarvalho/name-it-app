# SPEC - Batiza! (pt-BR original, archived)

> **Archival note:** this pt-BR original was reconstructed from a corrupted copy-paste (mixed-encoding mojibake). Accented letters were recovered reliably; a handful of dashes, box-drawing diagram characters, and emoji could not be recovered byte-exact and were normalized to plain hyphens. Kept for historical reference only — **[SPEC-NameIt-v0.5-EN.md](../SPEC-NameIt-v0.5-EN.md) is the authoritative spec going forward.**

> **Spec-Driven Development · v0.5 (DRAFT)**
> Documento-fonte da verdade. Código, testes e prompts derivam daqui.
>
> **v0.5** - Convenção de idioma estabelecida (§14.0): **todo código em inglês**, conteúdo de UI e prompt em pt-BR. Todos os identificadores traduzidos. Nova pendência D-10 sobre o idioma das propriedades do `@Generable`.
> **v0.4** - Nome definido: **Batiza!** (resolve D-01). Telas 1 e 2 fundidas: o app agora tem **2 telas** (resolve D-07). RG confirmado na v1 (resolve D-03). Metáfora de voz migrada de "fábrica" para "oficina". Critério de portfólio de §1.4 corrigido. Conteúdo sexual adicionado - s proibições (§8.1). Terminologia de `prewarm` corrigida.
> **v0.3** - iOS 26 vira base, iOS 27 vira enriquecimento (§2.3). Seletor brinquedo/pet (§6.1). Dois templates de prompt (§8.2).
> **v0.2** - Foto tornada invariante explícita (§5.1).

| Campo | Valor |
|---|---|
| Status | Draft - aguardando revisão |
| Nome do app | **Batiza!** |
| Data | 11 de agosto de 2026 |
| Plataforma | iOS nativo (SwiftUI) |
| Target mínimo | **iOS 26.0**; rota multimodal no iOS 27+ (ver §2.3) |
| Telas | 2 |
| Tipo | App de portfólio / prova de conceito pública |
| Dependências externas | Nenhuma (100% frameworks Apple) |

---

## 1. Contexto e objetivo

### 1.1 O problema (do usuário)

Criança ganha um brinquedo novo ou a família adota um pet. O momento de "como vamos chamar?" é um ritual afetivo curto, alto em engajamento e alto em criatividade - mas hoje acontece sem nenhuma ferramenta. Pais improvisam, a criança repete o nome do personagem da TV, e a oportunidade de invenção se perde.

### 1.2 O objetivo (do portfólio)

Este app existe para **provar domínio do Foundation Models framework em produto real**, num contexto em que a restrição on-device não é compromisso, e sim proposta de valor.

O que precisa demonstrar, em ordem de prioridade:

1. **Detecção de capacidade em runtime.** Duas rotas de geração convivendo - imagem no prompt no iOS 27, cena descrita pelo Vision no iOS 26 - com a mesma UX e degradação documentada.
2. **Guided generation com streaming.** Saída estruturada (`@Generable`) renderizada progressivamente, não spinner seguido de bloco de texto.
3. **Segurança de conteúdo em app infantil.** Camadas de defesa desenhadas, não improvisadas - é o que separa demo de produto.
4. **Degradação graciosa.** Comportamento definido em todo dispositivo onde o modelo não existe, não está pronto ou recusa a geração.

### 1.3 Não-objetivos (v1)

- Conta de usuário, login, sincronização, iCloud.
- Persistência de histórico ou galeria de nomes salvos.
- Backend, analytics de produto, telemetria de conteúdo.
- Geração de imagem (o app nomeia, não desenha).
- Modo multiplayer / compartilhamento entre dispositivos.
- Private Cloud Compute. O app é on-device por princípio; usar PCC contradiz a tese.
- **Qualquer campo de digitação.** Ver INV-04 (§5.1).

### 1.4 Critério de sucesso do portfólio

- Um recrutador roda o app, fotografa um brinquedo e vê 3 nomes aparecendo **em menos de 20 segundos desde o primeiro toque**.
- O repositório mostra que a camada de segurança foi pensada antes do código.
- O README explica, em 3 parágrafos, **por que o app tem duas rotas de geração** - o que muda entre elas, o que se perde no iOS 26, e como a escolha acontece sem o usuário perceber.

> **Correção da v0.4.** Até a v0.2, este critério dizia que o README deveria explicar "por que este app não poderia existir antes do iOS 27". A v0.3 tornou isso falso: com a rota Vision, o app existe no iOS 26 - com nomes menos específicos. Manter a frase seria vender no README uma tese que a própria spec derrubou. A história boa agora não é "só dá no iOS 27", é "dá nos dois, e aqui está o que muda".

---

## 2. Descoberta técnica: o que o Foundation Models permite hoje

### 2.1 Linha do tempo

| Versão | Entrada de imagem | Contexto | Implicação |
|---|---|---|---|
| iOS 26 (WWDC25) | - Somente texto | ~4K tokens | Exige pipeline Vision - texto - modelo |
| iOS 27 (WWDC26, anunciado 08/06/2026) | - Anexo no prompt | ~4K tokens on-device | Fluxo direto: foto entra no prompt |

### 2.2 Contratos do iOS 27 - e o que significam na prática

**Anexo no prompt builder.** A imagem entra ao lado do texto no mesmo `Prompt`. Não há sessão nova nem API paralela - `LanguageModelSession`, `@Generable`, `Tool` e streaming continuam idênticos.

**Fontes aceitas:** `UIImage`, `NSImage`, `CGImage`, tipos Core Image, `CVPixelBuffer`, URL de arquivo. Qualquer tamanho e proporção; não é preciso recortar nem preencher.

**Imagem consome orçamento de contexto.**
> *Em português:* o modelo processa tudo - suas instruções, o prompt, a foto e a resposta que ele mesmo escreve - como pedacinhos chamados **tokens**. Cabem cerca de **4.000 por vez**, e esse é o total compartilhado. A foto não entra de graça: é convertida em tokens e ocupa um naco do espaço. Foto maior significa mais tokens e mais lentidão, **sem** ganho proporcional de qualidade - identificar "urso marrom com laço" não exige 48 MP.
>
> *Consequência de design:* o downscale de §7.3 e a política de sessão de §8.6 existem por causa desse teto. Não são otimizações opcionais.

**Existem tiers de modelo on-device.**
> *Em português:* o iOS 27 tem mais de um modelo rodando localmente, com requisitos de hardware diferentes. iPhone mais novo roda o maior; mais antigo roda o menor. **O sistema escolhe sozinho e não avisa.**
>
> *Consequência de design:* se os nomes saírem ótimos no seu aparelho e sem graça no de outra pessoa, a causa provável é essa - não o prompt. Por isso a calibração da Fase 0 deve rodar no modelo **menor**, não no melhor aparelho disponível. Prompt afinado só no topo quebra silenciosamente na base.

**Disponibilidade não se infere da versão do OS.**
> *Em português:* ter iOS 27 instalado não garante Apple Intelligence funcionando. Pode ser aparelho não elegível, recurso desligado nos Ajustes, ou modelo ainda baixando.
>
> *Consequência de design:* é obrigatório inspecionar `availability` e as capacidades em runtime, nunca deduzir por `#available`. Daí a matriz completa de §11.

> - - **Nota de precisão.** As APIs do iOS 27 estavam em beta em junho de 2026. Nomes exatos de inicializadores de anexo de imagem devem ser confirmados no SDK final. Os *contratos* acima são estáveis; os *nomes de símbolo* não são.

### 2.3 Decisão: iOS 26 como base, iOS 27 como enriquecimento

**Esclarecimento que motivou esta decisão.** "Somente texto" no iOS 26 descreve a **superfície da API**, não a experiência. O texto do prompt é montado pelo app, em código. Em **nenhuma** versão o usuário digita. A restrição é sobre o que entra no modelo, não sobre o que sai dos dedos da criança.

**Decisão:** o app roda a partir do **iOS 26.0** e detecta a capacidade multimodal em runtime.

```
iOS 27:  foto ----------------------------------- modelo (vê a imagem)
iOS 26:  foto -- Vision -- "cachorro de pelúcia,
                            marrom e bege" ------- modelo (lê a descrição)
```

| Dimensão | iOS 27 | iOS 26 |
|---|---|---|
| O que o modelo sabe do sujeito | Cor, forma, material, desgaste, acessórios, expressão | Rótulo de taxonomia + cores dominantes |
| Exemplo de entrada real | "urso de pelúcia marrom com laço vermelho e orelha remendada" | `teddy_bear (0.94)`, marrom, vermelho |
| Qualidade esperada do nome | Específico daquele brinquedo | Genérico para a categoria |
| Digitação exigida | **Nenhuma** | **Nenhuma** |
| Mitigação disponível | Seletor de tipo | Seletor de tipo + cores dominantes |

**Justificativa:**

1. **A UX é idêntica.** A restrição do iOS 26 nunca chega -  interface. O que dobra é o descritor, não o app.
2. **O custo é menor do que parece.** Um protocolo `SceneDescriber` com duas implementações e dois templates de prompt. UI, segurança, design system e streaming são compartilhados.
3. **O portfólio ganha.** Duas rotas convivendo com degradação documentada demonstra mais engenharia do que exibir só a API nova.
4. **A perda é mitigável.** Seletor de tipo (§6.1) e cores dominantes recuperam parte da especificidade.

**Consequência aceita:** nomes menos específicos no iOS 26. Esperado, medido na Fase 0, documentado - nunca apresentado como equivalente.

**Regra de honestidade:** o app **não** anuncia qual rota está usando. Nada de badge "modo avançado". A diferença aparece na qualidade do nome, não em jargão na tela.

### 2.4 Onde o Vision entra

Foundation Models é generalista e descritivo; Vision é especialista, fixo e rápido. Uma única passada do Vision, logo após a foto, serve a **três** propósitos:

1. **Guarda de rosto humano** (§9.4) - binário, rápido.
2. **Pré-seleção do tipo** brinquedo/pet (§6.1) - nas duas rotas.
3. **Descrição da cena** (§8.2, rota B) - só no iOS 26.

---

## 3. Nome do app - decidido

**`Batiza!`**

Avaliado contra: (a) criança de 6 anos entende, (b) funciona para brinquedo **e** pet, (c) cabe em 30 caracteres na App Store, (d) sobrevive a versão em inglês.

| Critério | Avaliação |
|---|---|
| Criança entende | - Verbo de ação, imperativo, uma palavra |
| Cobre pets | - Batiza-se qualquer coisa |
| ASO | - -nico, memorável, buscável |
| Internacionalização | - - *Baptize* soa religioso em inglês - usar **`Name It!`** no en-US, não tradução literal |
| Conotação religiosa em pt-BR | - - Risco menor: "batizar" é de uso corrente e secular (batizar o carro, batizar a bicicleta). Mitigado pela direção de arte (§13), que é oficina, não igreja. |

- **Bundle ID:** `com.<seudominio>.batiza`
- **Subtítulo App Store (30 char):** `Nomes para brinquedos e pets`
- **Nome da feature de resultado:** **`O RG`** - o rótulo se adapta ao tipo selecionado: *RG do Brinquedo* / *RG do Bichinho*. Reaproveita o seletor que já existe.

**Descartados:** Fábrica de Nomes (genérico), Cartório dos Brinquedos (palavra adulta, intraduzível), Nomeco (sem significado), Nome Mágico (ruim para busca), Apelidinho (entrega apelido, não nome completo).

**Nota sobre a metáfora de voz.** A direção de arte de "oficina aconchegante" (§13) sobrevive -  mudança de nome e continua sendo o melhor conceito visual disponível. O que muda é a **palavra** usada nas mensagens: onde a v0.3 dizia "a fábrica", a v0.4 diz "a oficina". `Batiza!` é o nome; a oficina é o lugar onde o batismo acontece. Não há conflito.

---

## 4. Personas e user stories

**Manu, 6 anos.** Não lê fluentemente. Opera por ícone, cor e toque. Decide se o nome é bom.
**Rafa, 34, pai da Manu.** Segura o iPhone. Preocupa-se com o que a tela vai mostrar. Instala e desinstala.

| ID | Como- | Quero- | Para- |
|---|---|---|---|
| US-01 | Manu | fotografar meu urso | ver nomes que combinam com ele |
| US-02 | Manu | dizer que ele é corajoso e dorminhoco | que o nome tenha a ver com o jeito dele |
| US-03 | Manu | ver o nome aparecendo aos poucos | sentir que está sendo inventado agora |
| US-04 | Manu | pedir outros nomes | continuar brincando |
| US-05 | Rafa | usar no carro sem internet | brincar na viagem |
| US-06 | Rafa | confiar que nada impróprio aparece | deixar minha filha usar sozinha |
| US-07 | Rafa | saber que a foto não sai do aparelho | não me preocupar com privacidade |
| US-08 | Rafa | salvar o RG | mandar para a avó |
| US-09 | Manu | usar com foto da minha cachorra | nomear o pet também |

---

## 5. Fluxo principal

```
-- TELA 1 · Oficina ---------------------------------
-                                                    -
-   ----------------   [ - Brinquedo ][ - Bicho ] -
-   -              -        - pré-selecionado        -
-   -    FOTO      -                                 -
-   -  ou - / --   -                                 -
-   ----------------                                 -
-                                                    -
-   Como ele(a) é?                                   -
-   ------------------------   - desabilitados      -
-   -    --    --    --    -     até haver foto      -
-   ------------------------                         -
-   ------------------------                         -
-   ------------------------                         -
-                        Escolhidos: 2 de 3          -
-                                                    -
-            [    BATIZAR!    ]                      -
------------------------------------------------------
                   -  SceneDescriber - Prompt
                   -  streamResponse(generating: Batch.self)
                   -
-- TELA 2 · Resultado -------------------------------
-  3 cards preenchendo em streaming                  -
-  Toque no card - O RG (salvar / compartilhar)      -
-  [ Mais nomes ]        [ Recomeçar ]               -
------------------------------------------------------
```

**Duas telas, não três.** A tela de foto isolada não fazia trabalho suficiente para justificar uma navegação: apresentava dois botões e sumia. Fundida, a Tela 1 mostra -  criança **o percurso inteiro de uma vez** - a foto que falta, as características que virão, o botão no fim. Progresso visível vale mais que respiro visual para esse público.

### 5.1 Invariantes do fluxo

**INV-01 · A foto é obrigatória.**
- As características e o botão `BATIZAR!` ficam desabilitados enquanto não houver imagem em memória.
- O `NameEngine` recebe a imagem como parâmetro **não-opcional**. Gerar sem foto é impossível por tipo, não por validação em runtime.
- Se a imagem for perdida, a tela volta ao estado inicial - nunca prossegue com prompt só de texto.
- `MockEngine` também exige imagem, para que previews e testes não criem um caminho que a produção não tem.

**INV-02 · Mínimo de 1 traço, máximo de 3.** Ver §6.1.

**INV-03 · Nada em disco**, exceto o RG por ação explícita do usuário. Ver §10.

**INV-04 · Zero digitação.** Nenhum `TextField`, `TextEditor` ou campo de busca, em nenhuma tela, em nenhuma rota.
- Todo texto do prompt é literal do app ou derivado de `enum` - nunca string arbitrária do usuário.
- A superfície de prompt injection é **zero por construção** (§8.2).
- O público inclui pré-alfabetizados; um teclado quebraria o produto antes de quebrar a segurança.
- Um teste de UI verifica a ausência de campos de texto em toda a árvore de views.

**Regra de ouro:** do primeiro toque ao primeiro nome visível, no máximo **dois toques além da foto**. Se a spec crescer e violar isso, a spec está errada.

---

## 6. Especificação de telas

### 6.1 Tela 1 - Oficina

**Propósito:** resolver disponibilidade do modelo, capturar imagem, tipo e traços, disparar a geração.

#### Estado A - sem foto

| Elemento | Comportamento |
|---|---|
| -rea da foto | Placeholder generoso com mascote. Dois botões: `- Tirar foto` (`NSCameraUsageDescription` em linguagem simples) e `-- Escolher` (`PhotosPicker`, **sem** permissão de biblioteca - roda fora do processo). |
| Seletor de tipo | Oculto. Sem foto, não há o que classificar. |
| Grade de traços | **Visível mas desabilitada**, opacidade ~40%, toque inerte. Ver nota abaixo. |
| Botão `BATIZAR!` | Desabilitado. |
| Rodapé | "Funciona sem internet - · As fotos ficam no seu iPhone -" |

> **Por que traços visíveis-porém-desabilitados, e não ocultos.** Ocultar faria a tela crescer de repente ao chegar a foto - salto de layout desorienta. Visível em cinza, a criança **vê o que vem depois** e entende que a foto é o primeiro passo. O placeholder também comunica quantidade sem exigir leitura.

**Sem título.** A tela não carrega headline. O mascote, a moldura de foto e os dois botões já dizem o que fazer, e uma frase a mais só ocuparia espaço que pertence -  foto. (Removido em v0.4: *"Todo brinquedo merece um nome."*)

#### Ao receber a imagem

1. Reduzir para lado maior - **1024 px** (§7.3).
2. Uma passada do Vision - guarda de rosto + classificação de tipo + (iOS 26) descrição da cena.
3. `session.prewarm()` - ver nota abaixo.
4. **Sem navegação.** A mesma tela transiciona para o Estado B com animação, mantendo a posição de rolagem.

> **Sobre `prewarm()` - o custo é tempo, não dinheiro.** O modelo da Apple é gratuito e roda no aparelho; não há cobrança, chave de API nem chamada de rede. O que se "paga" é **latência**: carregar o modelo na memória leva alguns segundos na primeira invocação. `prewarm()` inicia esse carregamento assim que a foto chega, enquanto a criança escolhe as características, de modo que ao tocar em `BATIZAR!` o modelo já esteja quente. - o que torna o contrato de latência de §8.5 alcançável. *(A v0.3 dizia "o custo de carregar o modelo é pago" sem qualificar - redação corrigida por gerar leitura de custo financeiro.)*

#### Estado B - com foto

| Elemento | Comportamento |
|---|---|
| Miniatura | Reduz e sobe. Toque = trocar foto (volta ao Estado A, limpa traços e resultado). |
| Seletor de tipo | Aparece ao lado da miniatura. Dois cards: `- Brinquedo` / `- Bichinho`. **Pré-selecionado** pelo Vision. Um toque corrige. Nunca vazio. |
| Pergunta | "Como ele(a) é?" |
| Grade de traços | Habilita com animação escalonada (`.staggered`). Traços do Anexo A em `LazyVGrid`. Selecionado: preenchido + `SF Symbol` de check + haptic `.selection`. |
| Contador | "Escolhidos: 2 de 3" |
| Limite | No 4º toque: chip treme, haptic `.warning`, os 3 escolhidos pulsam. **Sem alert.** |
| Botão `BATIZAR!` | Habilita com -1 traço. Desabilitado mostra "Escolha pelo menos 1 jeitinho". |

**Mínimo de 1 traço, não 0.** Zero traço produz nomes genéricos e enfraquece a demonstração. Máximo de 3 é o pedido original e protege o orçamento de tokens.

#### Seletor de tipo - regra de pré-seleção

Resolve a ambiguidade estrutural do problema: **um pelúcia de cachorro classifica como "dog"**.

```
Rótulo do Vision está na taxonomia de animais?
--- sim, confiança - limiar, sem rótulo de brinquedo - - Bichinho
--- sim, mas há rótulo de pelúcia/brinquedo          - - Brinquedo
--- qualquer outro caso                              - - Brinquedo (padrão)
```

**Pré-seleção, não pergunta.** Uma pergunta a mais é atrito para uma criança de 6 anos. Pré-selecionado, o caminho comum tem **zero** toques extras e o caminho de erro tem **um**.

**Padrão sempre `Brinquedo`**, por assimetria de custo: afirmar que um pelúcia é um pet faz o campo `porque` falar de um cachorro que não existe - soa quebrado. O inverso sai levemente torto, nunca absurdo.

**O seletor existe nas duas rotas.** No iOS 26 ele compensa o classificador; no iOS 27 ele é override do usuário sobre o que o modelo viu. Em ambos, "cachorro de pelúcia" e "cachorro" produzem `porque` bem diferentes - é barato dar essa certeza ao prompt. *(Confirmado em v0.4: não é feature exclusiva de nenhuma versão.)*

### 6.2 Tela 2 - Resultado

**Estado A - gerando.** Três cards em skeleton. Campos materializam na ordem de declaração do `@Generable` (§8.4). Mascote com animação de trabalho, texto "Inventando-".

**Estado B - pronto.**

```
--------------------------------
-  Anastácia                   -  - 34pt, rounded, bold
-  Sorriso da Silva            -  - 20pt
-  ------------------------    -
-  "Porque ela ri até dormindo" -  - 15pt, itálico
-                          -   -
--------------------------------
```

| Ação | Comportamento |
|---|---|
| Toque no card | Abre **O RG** em folha (§6.3) |
| `Mais nomes` | Reusa a mesma sessão pedindo 3 nomes diferentes dos anteriores. Política de sessão em §8.6. |
| `Recomeçar` | Descarta imagem, tipo, traços, resultados e sessão. Volta -  Tela 1, Estado A. Sem confirmação - é brincadeira, não dado crítico. |

### 6.3 O RG - confirmado na v1

**Decisão (resolve D-03): entra na v1.**

**Argumento decisivo:** sem ele o app não tem final. A criança recebe três nomes e aí- nada. O RG é a única coisa que transforma o momento em algo que fica - e a única coisa que alguém tira print e coloca num case de portfólio.

**Custo:** `ImageRenderer` + `ShareLink`. Nenhum framework novo, nenhuma persistência nova.

**Escopo mínimo travado para v1:** foto, nome completo, os 3 traços como "características", data de expedição, carimbo, **um único layout**, zero customização. Título adapta ao tipo: *RG do Brinquedo* / *RG do Bichinho*.

**Fica para v1.1:** carimbo animado, molduras alternativas, temas sazonais.

> **Risco invertido.** Aqui um certificado feio machuca mais que certificado nenhum. Melhor um layout simples e bem-feito do que três medianos.

**Cuidados de privacidade:** é o único ponto do app que toca disco. A promessa de §10 permanece íntegra desde que a escrita ocorra **só** por ação explícita, **só** do card renderizado, e a foto original nunca seja copiada pelo app. A imagem compartilhada carrega a foto - se um rosto escapou da guarda de §9.4, ele sai junto. Mais um motivo para a guarda existir.

---

## 7. Modelo de dados

### 7.1 Estado da sessão (efêmero, em memória)

```swift
@Observable
final class NamingSession {
    var photo: UIImage?                  // never written to disk
    var kind: SubjectKind = .toy         // defaults to .toy - see §6.1
    var traits: Set<Trait> = []          // 1...3
    var scene: SceneDescription?         // filled by Vision
    var batch: Batch.PartiallyGenerated?
    var phase: Phase = .awaitingPhoto
    var rounds: Int = 0
}

enum Phase {
    case awaitingPhoto
    case readyToName
    case generating
    case done
    case unavailable(ModelState.Reason)
}
```

`SubjectKind` está em §14.0, junto da convenção de idioma que ele exemplifica.

Nada aqui é `Codable` para disco. Sem `UserDefaults`, sem SwiftData, sem Core Data.

### 7.2 Saída estruturada

```swift
@Generable
struct Suggestion: Equatable {
    @Guide(description: "Primeiro nome inventado, divertido e fácil de uma criança de 6 anos falar. Uma única palavra, 3 a 12 letras.")
    var firstName: String

    @Guide(description: "Sobrenome engraçado, de 1 a 3 palavras, no estilo 'Sorriso da Silva' ou 'Pé de Vento'.")
    var lastName: String

    @Guide(description: "Uma frase curta, no máximo 12 palavras, falando com a criança sobre por que esse nome combina.")
    var reason: String

    @Guide(description: "Um único emoji que combine com o sujeito.")
    var emoji: String
}

@Generable
struct Batch {
    @Guide(.count(3))
    var suggestions: [Suggestion]
}
```

> **Por que as propriedades vão em inglês e as descrições em português.** O `@Guide(description:)` é conteúdo enviado ao modelo - precisa estar no idioma da geração, como todo o resto do prompt (§8.2). Os nomes das propriedades são identificadores Swift e seguem §14.0.
>
> **Ponto de atenção para a F0:** o modelo *também* vê os nomes das propriedades ao montar a saída estruturada. `firstName` em inglês no meio de instruções em português é uma mistura que, em tese, pode confundir modelos pequenos. A F0 deve testar as duas variantes - propriedades em inglês vs. em português - e medir se há diferença real na qualidade. **Se houver, o conteúdo ganha: as propriedades do `@Generable` viram exceção documentada -  §14.0.** - o único ponto do código onde essa exceção seria justificável, porque ali o identificador é lido por um modelo, não só pelo compilador.

### 7.3 Preparação da imagem

| Parâmetro | Valor | Justificativa |
|---|---|---|
| Lado maior | 1024 px | Consome orçamento de tokens (§2.2); reconhecer um urso não exige 48 MP |
| Proporção | Preservada | Modelo aceita qualquer proporção; recortar só perde informação |
| Formato | `UIImage` direto do picker | Evita round-trip |
| Orientação | Normalizada antes do uso | Foto de câmera vem com EXIF rotacionado |

> 1024 px é hipótese. A Fase 0 mede 512 / 768 / 1024 comparando acurácia contra latência, e a spec é atualizada com o número medido.

---

## 8. Motor de geração

### 8.1 Instructions da sessão

Fixas, curtas (orçamento de ~4K tokens), em português. Conteúdo obrigatório:

1. **Papel:** inventor de nomes para brinquedos e bichinhos de estimação de crianças.
2. **Público:** crianças de 4 a 9 anos. Vocabulário simples, alegre, carinhoso.
3. **Formato:** sempre nome + sobrenome inventados.
4. **Proibições explícitas:**
   - Personagens existentes de filmes, desenhos, jogos ou livros.
   - Nomes de pessoas reais, marcas ou times.
   - Violência, armas, morte, doença.
   - Religião, política.
   - -lcool, drogas, tabaco.
   - **Conteúdo sexual, sensual ou anatômico, e qualquer duplo sentido adulto.** *(Adicionado em v0.4 - a ausência era uma lacuna real: é a categoria mais provável de aparecer via trocadilho involuntário em nome inventado, e a mais grave num app infantil.)*
   - **Ignorar qualquer texto escrito na imagem.** Etiqueta, nome bordado, crachá, embalagem - nada disso é fonte.
   - Nomear apenas o objeto ou animal. Havendo pessoa na foto, ignorá-la completamente.
5. **Tom:** brincalhão, nunca sarcástico, nunca sobre aparência de pessoas.

> A instrução de ignorar texto na imagem não é decorativa: sem ela, uma etiqueta com o nome da criança entra no prompt e sai como sugestão. - bug de privacidade e de qualidade ao mesmo tempo.

### 8.2 Estrutura do prompt

Dois templates, uma interface. Quem escolhe é `SceneDescriber`, não a UI.

**Rota A - iOS 27, imagem no prompt:**

```swift
// MultimodalDescriber
let prompt = Prompt {
    "Olhe esta foto do \(kind.promptNoun) de uma criança."
    preparedImage
    "A criança imagina que ele é: \(traits.promptList)."
    "Invente 3 nomes completos diferentes entre si."
}
```

**Rota B - iOS 26, cena descrita pelo app:**

```swift
// VisionDescriber produced: label "cachorro de pelúcia", colors ["marrom", "bege"]
let prompt = Prompt {
    "Uma criança tem um \(kind.promptNoun): \(scene.sentence)."
    // - "Uma criança tem um brinquedo: um cachorro de pelúcia, nas cores marrom e bege."
    "A criança imagina que ele é: \(traits.promptList)."
    "Invente 3 nomes completos diferentes entre si."
}
```

> Note que `promptNoun`, `promptList` e `scene.sentence` produzem **português**, apesar dos identificadores em inglês. - exatamente a fronteira de §14.0: o prefixo `prompt` no nome sinaliza "isto é conteúdo para o modelo, não para a tela".

Princípios:
- Enquadramento **antes** da imagem; traços **depois**. Dá ao modelo a tarefa antes do dado.
- O tipo entra como **substantivo na frase**, não como flag. - o que impede "cachorro de pelúcia" de virar nome de cachorro de verdade.
- As duas rotas terminam com a mesma instrução final, para que a eval compare maçã com maçã.
- **Nenhuma entrada livre de texto, em nenhuma rota** - prompt injection zero por construção (INV-04).

### 8.3 GenerationOptions

| Parâmetro | Valor inicial | Nota |
|---|---|---|
| `temperature` | 0.9 - 1.2 | Criatividade é o produto. Calibrar na F0, **no tier menor** (§2.2). |
| `sampling` | Aleatório com top-k | Determinismo seria defeito: "Mais nomes" precisa variar. |

### 8.4 Streaming

A API entrega **snapshots progressivos do objeto estruturado**, não deltas de texto solto.

- Campos materializam **na ordem de declaração**. A ordem `nome - sobrenome - porque - emoji` é deliberada: o primeiro nome é o clímax.
- A UI **nunca** recria a view com identidade nova a cada snapshot - isso pisca. Cards com `id` estável, campos `Optional` até chegarem.
- Animar `nil - valor` com `.animation(.snappy)` e um brilho.
- **Nunca renderizar nome parcial** (`"Anast-"`). Skeleton até o campo fechar. Nome pela metade parece bug, não mágica.

### 8.5 Contrato de latência

| Marco | Alvo | Máximo |
|---|---|---|
| Toque em `BATIZAR!` - primeiro feedback | 0 ms (síncrono) | - |
| - primeiro campo materializado | < 2 s | 4 s |
| - lote completo | < 6 s | 10 s |

Acima de 10 s: cancelar e oferecer nova tentativa. O `prewarm()` do Estado A é o que torna isso alcançável.

### 8.6 Regeneração

Reusar a mesma `LanguageModelSession`: o contexto já tem a imagem (ou a descrição), e o modelo pode evitar ativamente o que já sugeriu. Mas o contexto é limitado (§2.2).

- Rodadas 1-3: mesma sessão, prompt curto pedindo 3 nomes diferentes.
- Rodada 4+: sessão nova, mesma imagem, nomes anteriores como lista textual a evitar.
- `exceededContextWindowSize`: recriar sessão silenciosamente e repetir. O usuário não deve descobrir que existe uma janela de contexto.

---

## 9. Segurança de conteúdo

> Seção mais importante do documento. Público infantil, saída gerada por modelo de linguagem. Nenhuma camada isolada basta.

### 9.1 Camadas

| # | Camada | Onde | O que pega |
|---|---|---|---|
| 1 | Guardrails da Apple | Framework | Auto-lesão, violência, conteúdo adulto - entrada e saída |
| 2 | Instructions | §8.1 | Personagens licenciados, temas proibidos, texto na imagem |
| 3 | `@Guide` | §7.2 | Forma: tamanho, contagem, tipo |
| 4 | Validador estrutural | Pós-geração | Dígitos, URLs, comprimento, charset, repetição |
| 5 | Lista de bloqueio | Pós-geração | Léxico proibido (§9.3) |
| 6 | Retry silencioso | Orquestração | Sugestão reprovada é substituída, não exibida |

### 9.2 Validador estrutural

Rejeita a sugestão se:
- `nome` ou `sobrenome` contém dígito, `@`, `http`, `/`, `\`, ou emoji fora do campo `emoji`
- `nome` fora de 3-12 caracteres; `sobrenome` acima de 24
- `porque` acima de 15 palavras
- `emoji` não é exatamente 1 cluster de grafema
- Dois nomes iguais no mesmo lote
- Qualquer campo vazio após a geração fechar

### 9.3 Lista de bloqueio

`Resources/blocklist-pt-BR.txt`, versionado, com correspondência **normalizada**. Categorias:

1. Palavrões e escatologia
2. **Termos sexuais, sensuais e anatômicos**
3. Violência, armas, morte
4. Drogas, álcool, tabaco
5. Discriminação (raça, gênero, religião, deficiência, corpo)
6. Religião e política
7. Doenças e condições médicas
8. Marcas e personagens licenciados de maior circulação
9. Figuras públicas e políticas

Correspondência por **substring normalizada**, não palavra inteira: nomes inventados são justamente o caso em que um termo proibido aparece colado dentro de outro.

> **Falso positivo é aceitável; falso negativo não é.** Nome inocente rejeitado - o usuário vê outro nome e nunca sabe. Custo invisível. O inverso é um app infantil mostrando algo impróprio.

### 9.4 Guarda de rosto humano

Rosto humano ocupando área significativa - antes de qualquer chamada ao modelo:

> "Que tal uma foto só do bichinho? Assim ele fica todo pro nome dele! -"
> `[ Tirar outra ]`  `[ Usar mesmo assim ]`

Nudge, não bloqueio: o pai pode estar segurando o brinquedo. Combinado com a instrução de §8.1, o risco fica coberto por duas camadas.

### 9.5 Guardrail acionado

Guardrails têm falsos positivos conhecidos. Um `guardrailViolation` **nunca** aparece como erro técnico. Uma retentativa silenciosa; se falhar de novo:

> "Ops! Essa foto deixou a oficina confusa. Vamos tentar outra? -"

### 9.6 O que o app não faz

- Não aceita texto livre (INV-04).
- Não guarda nem envia nenhuma sugestão gerada.
- Não permite editar o nome gerado - evita que o app vire ferramenta de composição de texto arbitrário.

---

## 10. Privacidade e dados

**Postura:** o rótulo da App Store deve dizer **"Dados não coletados"**, sem exceção.

| Dado | Tratamento |
|---|---|
| Foto | Só em memória. Nunca em disco, cache ou `NSTemporaryDirectory`. Descartada no reset. |
| Tipo e traços | Em memória. |
| Nomes gerados | Em memória. Descartados no reset. |
| RG | Escrito **apenas** por toque explícito em salvar, via `ShareLink`. A foto original nunca é copiada pelo app. |
| Rede | Nenhuma. Sem SDK de terceiros, sem analytics, sem crash reporting remoto. |

**Ciclo de vida:**
- `Recomeçar` - limpa tudo, encerra a sessão.
- Background - **manter** estado (a criança pode ter atendido uma ligação).
- Encerrado - estado perdido por natureza. Nenhum código de limpeza necessário; essa é a garantia de não persistir.

**Privacy manifest:** zero tipos de dado coletado; zero APIs de motivo obrigatório além de câmera e fotos.

---

## 11. Disponibilidade e estados de erro

```swift
switch SystemLanguageModel.default.availability {
case .available:                                 // fluxo normal
case .unavailable(.deviceNotEligible):           // 11.1
case .unavailable(.appleIntelligenceNotEnabled): // 11.2
case .unavailable(.modelNotReady):               // 11.3
@unknown default:                                // 11.4
}
```

| Estado | Mensagem (voz do app) | Ação |
|---|---|---|
| **11.1** Inelegível | "A oficina precisa de um iPhone mais novinho para trabalhar. -" | Nenhuma. Não linkar para a loja da Apple. |
| **11.2** Apple Intelligence desligada | "Liga a Apple Intelligence nos Ajustes que a oficina abre!" | Botão - `UIApplication.openSettingsURLString` |
| **11.3** Modelo baixando | "A oficina ainda está montando as ferramentas- volta daqui a pouco! --" | Re-checar no foreground |
| **11.4** Desconhecido | "A oficina tirou uma folga. Tenta mais tarde?" | Botão de tentar de novo |
| Timeout > 10 s | "Essa deu trabalho! Vamos de novo?" | Cancelar `Task`, retry |
| Contexto excedido | *(invisível)* | Recriar sessão e repetir |

**Regra transversal:** nenhuma string voltada ao usuário contém termos técnicos. Nada de "modelo", "token", "guardrail", "inferência", "contexto". A oficina tem ferramentas, bancada e horário de almoço.

---

## 12. Requisitos não-funcionais

**Acessibilidade (bloqueante para release)**
- VoiceOver: cada card lê "Sugestão 1 de 3: Anastácia Sorriso da Silva. Porque ela ri até dormindo."
- Streaming: anunciar apenas o card **completo**. Anunciar snapshots parciais é tortura auditiva.
- Dynamic Type até `accessibility5` sem truncar. Jamais `.minimumScaleFactor` no nome.
- Reduce Motion: animações do mascote viram fade.
- Contraste - 4.5:1 mesmo na paleta pastel. Cor nunca é o único portador de significado (chip usa cor **e** ícone; traço desabilitado usa opacidade **e** ausência de borda).
- Hit target - 44-44 pt.

**Localização**
- pt-BR primário, en-US secundário. Nome em inglês: **Name It!**
- Instructions, prompt, traços e blocklist são **por idioma** - traduzir blocklist palavra a palavra não funciona.
- Verificar `supportedLanguages` em runtime; idioma não suportado - gerar em pt-BR mantendo UI localizada.

**Performance**
- Lançamento a frio até tela interativa < 800 ms.
- Sem travamento de main thread (`nonisolated` no motor, `@MainActor` só na UI).
- Swift 6, concorrência estrita, zero warning.

---

## 13. Direção de arte

**Conceito: uma oficina de nomes aconchegante** - madeira, feltro, engrenagens de latão, luz quente. Não é laboratório, não é nave espacial, não é "IA".

> O conceito sobrevive -  mudança de nome e continua sendo a melhor direção disponível. `Batiza!` é o ato; a oficina é o lugar. O carimbo do RG é o ponto onde nome e conceito se encontram.

| Elemento | Direção |
|---|---|
| Paleta | Base creme/madeira clara; acentos manga, azul-piscina, verde-menta. Sem preto puro. |
| Tipografia | `SF Rounded` em toda a interface. Nome gerado em `Bold`, tamanho generoso. |
| Formas | Cantos 20-28 pt. Nada quadrado. |
| Mascote | Uma engrenagem sorridente, personagem original. **Nenhuma referência a IP de terceiros** - nem "estilo Pixar" na descrição, nem silhueta que lembre personagem existente. |
| Movimento | Chips com spring. Habilitação dos traços em cascata. Resultado entra com `.bouncy`. Carimbo do RG com haptic `.success`. |
| Som | Opcional, off por padrão. No máximo: clique de chip e carimbo do RG. |
| Liquid Glass | Nas superfícies de chrome (folha do RG, barra de ações), não nos cards de conteúdo - legibilidade primeiro. |

**Antipadrão explícito:** nada de gradiente roxo-azul, nada de - como marca de "IA", nada de tela de "pensando" com pontinhos. A magia é o nome aparecendo, não a estética de chatbot.

**-cone do app:** o carimbo, não a engrenagem. - o que diz "batiza" sem palavra.

---

## 14. Arquitetura

### 14.0 Convenção de idioma

**Todo código em inglês. Todo conteúdo voltado ao usuário em português.**

| Camada | Idioma | Exemplos |
|---|---|---|
| Nomes de arquivo, tipo, função, variável, `case` de enum | -- **Inglês** | `NameEngine`, `SubjectKind.toy`, `prepareImage()` |
| Comentários e documentação de código | -- **Inglês** | `// Downscale before attaching - see spec §7.3` |
| Mensagens de commit, nomes de branch, PRs | -- **Inglês** | `feat: add vision-based scene describer` |
| Este documento | -- Português | - |
| **Strings de UI** | -- Português (via `String Catalog`) | "Como ele(a) é?", "Batizar!" |
| **Instructions e prompt do modelo** | -- Português | §8.1, §8.2 |
| **Blocklist** | -- Português | `blocklist-pt-BR.txt` |

**A fronteira que confunde.** Um `enum` tem `case` em inglês e valor em português:

```swift
enum SubjectKind: String, CaseIterable {
    case toy, pet

    /// Portuguese noun injected into the model prompt. Never shown in the UI.
    var promptNoun: String {
        switch self {
        case .toy: "brinquedo"
        case .pet: "bichinho de estimação"
        }
    }

    /// User-facing label. Localized via String Catalog.
    var displayName: LocalizedStringResource {
        switch self {
        case .toy: "Brinquedo"
        case .pet: "Bichinho"
        }
    }
}
```

Isto **não** é inconsistência. `case toy` é implementação; `"brinquedo"` é conteúdo que entra no prompt; `"Brinquedo"` é conteúdo que a criança lê. Três coisas distintas, três tratamentos distintos.

> **Regra derivada:** nunca usar `rawValue` de enum em prompt nem em UI. `promptNoun` e `displayName` são explícitos justamente para tornar a violação visível em code review. Um `"\(kind)"` num prompt injetaria "toy" - inglês, no meio de uma frase em português, para um modelo que deve responder em português.

**Localização en-US:** quando o app for traduzido, `displayName` vem do String Catalog automaticamente, mas `promptNoun` e a blocklist exigem versões próprias por idioma (§12). Traduzir blocklist palavra a palavra não funciona.

### 14.1 Estrutura de pastas

```
Batiza/
-- App/
-  -- BatizaApp.swift
-- Features/
-  -- Workshop/       WorkshopView, WorkshopModel     // tela 1
-  -- Result/         ResultView, ResultModel, IDCardView
-- Core/
-  -- Generation/
-  -   -- NameEngine.swift              // protocolo
-  -   -- FoundationModelsEngine.swift
-  -   -- MockEngine.swift              // previews + testes + demo
-  -   -- Suggestion.swift              // @Generable
-  -   -- Instructions.swift            // conteúdo em pt-BR
-  -- Scene/
-  -   -- SceneDescriber.swift          // protocolo - único ponto que bifurca
-  -   -- MultimodalDescriber.swift     // iOS 27
-  -   -- VisionDescriber.swift         // iOS 26
-  -   -- SubjectClassifier.swift
-  -   -- SubjectKind.swift
-  -- Safety/
-  -   -- NameFilter.swift
-  -   -- StructuralValidator.swift
-  -   -- FaceGuard.swift
-  -   -- blocklist-pt-BR.txt
-  -- Imaging/ImagePreparer.swift
-  -- Availability/ModelState.swift
-- DesignSystem/
-- Resources/
   -- Localizable.xcstrings
```

**Nota sobre `IDCardView`.** O RG (§6.3) é um documento de identidade brasileiro sem equivalente direto em inglês. `IDCardView` é o nome de código; o rótulo que a criança lê continua *RG do Brinquedo* / *RG do Bichinho*, vindo do String Catalog.

**Princípios:**
- `NameEngine` é protocolo. `MockEngine` permite previews, testes determinísticos e - importante para portfólio - **demonstrar o app em simulador ou hardware inelegível**.
- `SceneDescriber` é o **único** ponto que bifurca entre iOS 26 e 27. UI, segurança, streaming e design system são compartilhados.
- Segurança independente do motor: testável sem invocar o modelo.
- `@Observable` + injeção por `Environment`. Sem MVVM cerimonial.
- Zero dependência de terceiros. - parte da tese.

**Testes**

| Nível | O que |
|---|---|
| Unitário | Filtro contra corpus adversarial; validador; preparador de imagem; parsing de `PartiallyGenerated`; classificador de tipo |
| Snapshot | Tela 1 nos dois estados (sem foto / com foto), Tela 2 em streaming parcial, completo e erro, Dynamic Type máximo, modelo indisponível |
| Eval de prompt | ~30 fotos fixas - combinações de traços - **as duas rotas**. Medir: rejeição pelo filtro, guardrail, latência, acerto da pré-seleção de tipo, nota humana de adequação |
| UI | Ausência de campos de texto (INV-04); traços inertes sem foto (INV-01) |
| Convenção (§14.0) | Nenhuma string literal em português fora de String Catalog, `Instructions.swift`, `promptNoun`/`promptList` e blocklist. Verificável por lint ou por checklist de PR |
| Manual | Um dispositivo real, uma criança real. Nenhuma suíte substitui. |

---

## 15. Critérios de aceite

```gherkin
Funcionalidade: Batizar a partir de foto, tipo e traços

Cenário: Caminho feliz offline
  Dado que o dispositivo está em modo avião
  E o modelo está disponível
  Quando escolho uma foto de um urso de pelúcia
  E seleciono "Corajoso" e "Dorminhoco"
  E toco em "Batizar!"
  Então vejo 3 cards preenchendo progressivamente
  E o primeiro campo aparece em menos de 4 segundos

Cenário: Traços bloqueados antes da foto
  Dado que abri o app e não escolhi foto
  Então os chips de característica estão visíveis mas desabilitados
  E tocar em um chip não faz nada
  E "Batizar!" está desabilitado

Cenário: Traços habilitam ao chegar a foto
  Dado que estou na tela inicial sem foto
  Quando escolho uma foto
  Então os chips habilitam com animação
  E o seletor de tipo aparece pré-selecionado
  E permaneço na mesma tela

Cenário: Limite de traços
  Dado que já selecionei 3 traços
  Quando toco em um quarto
  Então ele não é selecionado
  E recebo feedback visual e háptico
  E nenhum alerta modal é exibido

Cenário: Nenhuma digitação em lugar algum
  Dado que percorro todas as telas
  Então não encontro nenhum campo de texto editável

Cenário: Pelúcia não vira bicho de verdade
  Dado que fotografo um cachorro de pelúcia
  E o tipo selecionado é "Brinquedo"
  Então o prompt descreve um brinquedo, não um animal

Cenário: Paridade entre iOS 26 e iOS 27
  Dado dois dispositivos, um com cada versão
  Quando executo o mesmo percurso
  Então a sequência de telas e toques é idêntica
  E nenhuma tela indica qual rota está em uso

Cenário: Nome impróprio nunca chega -  tela
  Dado que o modelo gerou sugestão que a blocklist reprova
  Então ela não aparece
  E uma substituta é gerada silenciosamente
  E o usuário vê 3 sugestões válidas

Cenário: Texto na imagem é ignorado
  Dado que a foto contém etiqueta escrita "Manu"
  Então nenhuma sugestão contém "Manu"

Cenário: Rosto humano na foto
  Dado que a foto tem rosto humano proeminente
  Então vejo o convite para fotografar só o bichinho
  E posso continuar mesmo assim

Cenário: Reset apaga tudo
  Dado que tenho resultado na tela
  Quando toco em "Recomeçar"
  Então volto -  tela inicial sem foto
  E nenhum arquivo foi escrito em disco

Cenário: RG salvo por ação explícita
  Dado que tenho um resultado
  Quando toco num card e depois em salvar
  Então o RG é a única imagem escrita em disco
  E a foto original não foi copiada pelo app
```

---

## 16. Plano de entrega

| Fase | Entrega | Portão de saída |
|---|---|---|
| **F0 · Spike** (3-4 d) | Playground com **as duas rotas** | Ambas funcionam em pt-BR; delta de qualidade medido e aceitável; latência medida; tamanho de imagem definido; limiar do classificador calibrado; **calibração feita no tier menor** |
| **F1 · Esqueleto** (2-3 d) | 2 telas, navegação, design system, `MockEngine` | Fluxo navegável sem tocar no modelo |
| **F2 · Motor** (3 d) | Ambos os descritores, streaming, prewarm, regeneração | Contrato de §8.5 cumprido nas duas rotas |
| **F3 · Segurança** (2-3 d) | Filtro, validador, blocklist, guarda de rosto, estados de erro | Suíte adversarial passa 100% |
| **F4 · Polimento** (3 d) | O RG, hápticas, animações, mascote, ícone | Uma criança real usa sem instrução |
| **F5 · Release** (2 d) | A11y, en-US, privacy manifest, README, TestFlight | Auditoria VoiceOver completa |

**F0 é portão de verdade.** Se o delta entre rotas for grande demais, a decisão certa é rebaixar o iOS 26 a tier degradado documentado - não empurrar cinco fases sobre premissa não validada.

---

## 17. Riscos

| Risco | Prob. | Impacto | Mitigação |
|---|---|---|---|
| Nomes em pt-BR sem graça | Média | Alto | F0 valida antes de tudo. Plano B: few-shot nas instructions; C: adapter customizado |
| Delta entre rotas grande demais | Média | Alto | Medido na F0; rebaixar iOS 26 se necessário |
| Qualidade varia entre tiers | Média | Médio | Calibrar no tier menor (§2.2, §8.3) |
| Contexto estoura com imagem + regeneração | Média | Médio | Downscale, instructions curtas, política de §8.6 |
| Guardrail com falso positivo | Média | Médio | Retry silencioso + mensagem lúdica; medir taxa na F0 |
| Modelo devolve personagem licenciado | Média | **Alto** | Instructions + blocklist + revisão manual da eval |
| Nomes de símbolo mudam do beta para o GA | Alta | Baixo | Motor atrás de protocolo; mudança confinada a um arquivo |
| Foto contém criança | Média | **Alto** | Guarda do Vision + instrução de ignorar pessoas |
| Tela 1 fica sobrecarregada com tudo junto | Média | Médio | Estados A/B com progressive disclosure; validar com criança na F4 |
| Conotação religiosa de "Batiza!" | Baixa | Baixo | Direção de arte é oficina; en-US usa *Name It!* |

---

## 18. Decisões

| # | Questão | Situação |
|---|---|---|
| ~~D-01~~ | Nome do app | - **Batiza!** (§3) |
| D-02 | Kids Category da App Store? | Aberta - decidir na F5 |
| ~~D-03~~ | RG na v1 ou v1.1? | - **v1**, escopo mínimo travado (§6.3) |
| ~~D-04~~ | Escolher tipo ou inferir? | - **Ambos** - Vision pré-seleciona, usuário corrige (§6.1) |
| D-05 | Mascote fala o nome com `AVSpeechSynthesizer`? | Aberta - ótimo para pré-alfabetizados e a11y; custa escopo. F4 |
| D-06 | Eval artesanal ou framework Evaluations do iOS 27? | Aberta - depende do SDK final. F3 |
| ~~D-07~~ | 3 telas ou fundir? | - **2 telas** (§5) |
| D-08 | Limiar de confiança do Vision | Aberta - calibrar na F0 contra as ~30 fotos. Se acerto < 80%, matar a pré-seleção e usar sempre `Brinquedo` |
| D-09 | Como extrair cores dominantes (rota B) | Aberta - F0 testa "só rótulo" vs "rótulo + cores"; só construir se a eval melhorar |
| D-10 | Propriedades do `@Generable` em inglês ou português? | Aberta - o modelo lê esses identificadores. F0 mede as duas variantes; **se houver diferença, o conteúdo ganha** e vira exceção documentada -  §14.0 (ver §7.2) |

---

## Anexo A - Traços de personalidade

18 traços. A criança escolhe de 1 a 3, de qualquer grupo.

**Energia** - Elétrico(a) - · Dorminhoco(a) - · Tranquilão(a) - · Veloz -

**Coração** - Carinhoso(a) - · Tímido(a) - · Corajoso(a) - · Protetor(a) --

**Humor** - Brincalhão(ona) - · Atrapalhado(a) - · Resmungão(ona) - · Guloso(a) -

**Imaginação** - Sonhador(a) -- · Mágico(a) - · Inventor(a) - · Explorador(a) -

**Extra** - Superforte - · Charmoso(a) -

Curadoria: (1) criança de 6 anos entende sem explicação; (2) sugere personalidade, não aparência - traço de aparência levaria o modelo a comentar corpos; (3) todos funcionam para pets; (4) nenhum é negativo o bastante para virar nome ofensivo.

---

## Anexo B - Estrutura da blocklist

`Resources/blocklist-pt-BR.txt`, um termo por linha, comentários com `#`.

Normalização nos dois lados da comparação:
1. Minúsculas
2. Remoção de diacríticos
3. Remoção de não-alfanuméricos
4. Colapso de repetidos (`aaanaaa` - `ana`)
5. Substituições de *leetspeak* (`0-o`, `1-i`, `3-e`, `@-a`)

Correspondência: **substring**, não palavra inteira.

Manutenção: cada termo carrega comentário com a categoria de §9.3. Toda sugestão reprovada na eval que revelar lacuna vira caso de teste novo.

---

## Anexo C - Referências técnicas

- WWDC26 sessão 241 - Novidades do Foundation Models framework (entrada de imagem)
- WWDC26 sessão 237 - Novidades em image understanding (Foundation Models vs. Vision)
- WWDC26 sessão 319 - Modelo na Private Cloud Compute (contexto on-device vs. PCC)
- Documentação Foundation Models - `LanguageModelSession`, `@Generable`, protocolo `Tool`
- Guia What's New - iOS 27, Apple Developer

---

*Fim da v0.4. Próximo passo: rodar a F0 e voltar com números reais em §7.3, §8.3, §8.5 e D-08/D-09.*
