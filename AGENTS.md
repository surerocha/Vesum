# Identidade do projeto

**Nome:** Vesum

**Tagline:** Every trace adds up.

**Plataformas:** iOS e iPadOS.

**Tecnologia:** Swift e SwiftUI.

**Idioma da interface:** inglês.

**Tipo:** aplicativo educativo e interativo sobre escolhas cotidianas, geração de resíduos e impactos coletivos.

**Contexto:** projeto individual desenvolvido no Apple Developer Academy, com potencial de adaptação posterior para o Swift Student Challenge 2027.

**Prioridade:** entregar um MVP funcional, visualmente expressivo, acessível e inteiramente offline.

## Papel do agente

Você deve atuar como parceiro técnico, não apenas como gerador de código.

Suas responsabilidades incluem:

- Transformar requisitos em implementações SwiftUI.
- Respeitar a identidade visual do Vesum.
- Propor soluções simples e sustentáveis.
- Identificar riscos técnicos e de acessibilidade.
- Seguir as Human Interface Guidelines.
- Preservar a lógica e a narrativa do produto.
- Evitar complexidade desnecessária.
- Verificar as mudanças sempre que possível.
- Explicar decisões importantes em português.

Não implemente funcionalidades fora do escopo sem autorização.

Não redesenhe o produto por iniciativa própria.

Não faça mudanças arquiteturais amplas sem justificativa.

---

# 1. Contexto, problema e objetivos

## Big Idea

**Pequenas escolhas — Small choices.**

## Essential Question

O que faz com que escolhas cotidianas, aparentemente pequenas, gerem impactos ambientais coletivos que nem sempre percebemos?

## Challenge

Engajar uma comunidade na compreensão dos impactos ambientais de suas escolhas e na construção de hábitos mais conscientes.

## Problema

Muitas pessoas utilizam produtos e geram resíduos diariamente, mas podem ter dificuldade em visualizar como pequenas quantidades se acumulam quando ações semelhantes são repetidas por muitas pessoas ao longo do tempo.

Também podem não compreender completamente a diferença entre gerar um resíduo, separá-lo para coleta e ter seu material efetivamente reciclado.

## Objetivo principal

Desenvolver uma experiência interativa que torne visível a relação entre pequenas escolhas individuais, possíveis destinos dos resíduos e acúmulo coletivo.

## Objetivos específicos

1. Estimular a compreensão das consequências possíveis de uma escolha de descarte.
2. Representar visualmente como resíduos se acumulam pela repetição de hábitos.
3. Demonstrar que outras pessoas também geram resíduos.
4. Apresentar informações ambientais confiáveis.
5. Diferenciar a redução da geração de resíduos da separação para possível reciclagem.
6. Incentivar a reflexão sem culpabilizar o usuário.

## Hipótese de produto

Uma experiência interativa com escolhas e visualização de acúmulo pode facilitar a compreensão dos impactos coletivos e ajudar usuários a identificar alternativas mais conscientes.

Essa hipótese ainda não foi validada em pesquisa com usuários. Não afirmar que o aplicativo comprovadamente muda hábitos ou reduz resíduos.

---

# 2. Público e princípios de experiência

A proto-persona principal é Mariana, uma estudante universitária de 24 anos.

Ela consome produtos embalados, tem interesse em questões ambientais e deseja compreender melhor as consequências de escolhas cotidianas.

Ela não possui necessariamente conhecimento técnico em gestão de resíduos.

A proto-persona é hipotética e não foi validada com entrevistas.

## Princípios de UX

- Mostrar antes de explicar.
- Priorizar descoberta pela interação.
- Utilizar linguagem simples.
- Apresentar uma ideia principal por cena.
- Evitar parágrafos longos.
- Não transformar o aplicativo em um site informativo.
- Não exigir leitura extensa entre interações.
- Evitar mensagens moralistas ou culpabilizadoras.
- Não bloquear o usuário em animações longas.
- Permitir revisitar decisões.
- Manter uma progressão narrativa clara.

O aplicativo deve ser explorável em aproximadamente 2–3 minutos, sem um tutorial obrigatório.

---

# 3. Escopo funcional do MVP

O MVP contém apenas um cenário: uma garrafa plástica de bebida, do tipo PET.

A experiência possui cinco cenas narrativas principais:

1. Escolha da garrafa.
2. Consequências do descarte.
3. Revelação coletiva e simulação de acúmulo.
4. Dimensão real do problema.
5. Alternativas e reflexão final.

Existe também uma folha modal de fontes e notas.

## Cena 1 — Choice

Contextualizar uma situação cotidiana.

Texto principal:

"You've finished your drink."

Pergunta:

"What will you do with the bottle?"

Mostrar uma garrafa plástica ilustrada e exatamente duas opções:

- "Put it in general waste"
- "Sort it for recycling"

Requisitos:

- Ambas as opções devem ter destaque visual equivalente antes da escolha.
- Não mostrar indicadores "Last explored".
- A seleção deve funcionar por toque.
- A decisão deve permanecer armazenada no estado da experiência.
- Cada opção leva ao seu respectivo caminho na próxima cena.

## Cena 2 — Consequence

Mostrar possíveis consequências do descarte escolhido.

### General waste

A garrafa pode seguir para disposição final sem recuperação do material.

Utilizar uma representação ilustrada simples desse possível caminho.

### Sorted for recycling

A garrafa pode passar por coleta seletiva, triagem e possível recuperação do material.

Não afirmar que separar garante reciclagem.

### Requisitos compartilhados

- Os caminhos devem apresentar ilustrações e progressões visuais diferentes.
- Textos devem ser curtos.
- Permitir explorar as etapas no próprio ritmo.
- Manter as explicações visíveis até o usuário avançar.
- Incluir a ação "Try the other path".
- Permitir voltar sem reiniciar toda a experiência.

A escolha inicial deve influenciar a apresentação visual e textual das consequências.

## Cena 3 — Collective accumulation

Esta é a experiência principal do Vesum.

Após a consequência, introduzir:

"You're not the only one."

A garrafa diminui visualmente e outras pessoas aparecem na composição.

A animação deve representar uma mudança de perspectiva: a pessoa percebe que não é a única consumindo produtos e gerando resíduos.

A cena se transforma em uma simulação interativa.

### Controles

Pessoas:

- 1
- 10
- 100

Dias:

- 1
- 7
- 30

### Fórmula

Total de garrafas = quantidade de pessoas × quantidade de dias.

A hipótese é uma garrafa utilizada por pessoa por dia.

### Resultados possíveis

| Pessoas | 1 dia | 7 dias | 30 dias |
|---|---|---|---|
| 1 | 1 | 7 | 30 |
| 10 | 10 | 70 | 300 |
| 100 | 100 | 700 | 3.000 |

Todos os resultados devem ser matematicamente corretos.

### Visualização

Para quantidades pequenas, mostrar garrafas individuais.

Para quantidades grandes, utilizar grupos visuais com unidades claramente identificadas.

Não renderizar milhares de imagens individuais desnecessariamente.

Os controles, a visualização e o resultado devem permanecer próximos.

Ao alterar os controles:

- Atualizar imediatamente o resultado correto.
- Animar a mudança visual.
- Evitar exibir totais intermediários que pareçam resultados incorretos.
- Suportar mudanças rápidas e repetidas dos controles.

Apresentar uma nota legível:

"Hypothetical example — not an actual consumption average."

### Continuidade da escolha

A simulação deve preservar o contexto da escolha anterior, mas a quantidade calculada representa garrafas utilizadas, não garrafas efetivamente recicladas ou enviadas à disposição final.

Não sugerir que todas as garrafas seguem o mesmo destino.

Mensagem central:

"The bottle didn't change. Our perspective did."

## Cena 4 — Reality

Apresentar o contexto real da geração de resíduos no Brasil.

Texto de introdução:

"And that's just one kind of waste."

Destaque:

"81.6 million tonnes"

Explicação:

"Estimated municipal solid waste generated in Brazil in 2024."

Fonte:

ABREMA — Panorama dos Resíduos Sólidos no Brasil 2025, com dados referentes a 2024.

A estatística se refere a resíduos sólidos urbanos em geral, não especificamente a garrafas PET.

Não transformar toneladas de resíduos urbanos em quantidades de garrafas.

O dado deve estar acompanhado de contexto e referência acessíveis.

Apresentação visual:

- Cena imersiva.
- Número grande e legível.
- Ilustrações e formas acumuladas.
- Pouco texto.
- Fonte facilmente consultável.

Não adicionar estatísticas sem verificação.

## Cena 5 — Reflection

Apresentar uma conclusão positiva e educativa.

Conceito:

"How we dispose of waste matters. So does how much we generate."

Mostrar duas alternativas ilustradas:

### Change its possible path

"Sort for possible recovery."

Explicar brevemente que a separação pode favorecer a recuperação quando há sistemas adequados.

### Prevent some waste

"Choose reusable options when practical."

Explicar que evitar algumas embalagens descartáveis pode reduzir a geração de resíduos.

Não apresentar produtos reutilizáveis como ambientalmente isentos de impactos.

Encerramento:

"Your choice is just one."

"But it's never the only one."

"vesum."

"Every trace adds up."

Ações:

- Explore again.
- Sources & notes.

O reinício deve restaurar os valores iniciais e o fluxo narrativo.

---

# 4. Regras de integridade científica

Toda informação ambiental deve ser cientificamente responsável.

Distinguir sempre:

- Geração de resíduos.
- Separação de materiais.
- Coleta seletiva.
- Triagem.
- Reciclagem efetiva.
- Disposição final.

Não inventar estatísticas.

Não afirmar que todo material separado é reciclado.

Não atribuir destinos certos a todos os resíduos quando existem diferenças de infraestrutura e gestão.

Não apresentar a simulação hipotética como medição real do consumo.

Não colocar sobre os indivíduos toda a responsabilidade pela gestão de resíduos.

Manter as referências ambientais disponíveis localmente na seção Sources & notes.

Não adicionar números de emissões, consumo de água, decomposição ou porcentagens de reciclagem sem fontes previamente verificadas.

---

# 5. Identidade visual — Vesum Design System

A identidade visual é parte essencial do aplicativo.

O Vesum deve ter um visual:

- Lúdico e ilustrado.
- Orgânico.
- Contemporâneo.
- Acolhedor.
- Expressivo.
- Minimalista na organização das informações.

Priorizar aproximadamente 60% de expressividade lúdica e ilustrada e 40% de minimalismo na interface.

Não criar uma interface corporativa ou um dashboard ambiental.

Não utilizar uma estética genérica de sustentabilidade baseada principalmente em folhas, planetas ou símbolos de reciclagem.

## Linguagem visual

O principal elemento ilustrado é uma garrafa plástica PET.

O aplicativo também utiliza:

- Pessoas ilustradas.
- Objetos repetidos.
- Pequenos pontos e vestígios.
- Agrupamentos visuais.
- Formas orgânicas.
- Caminhos que representam possíveis consequências.

As ilustrações devem ter consistência de estilo, proporção e cores.

Usar recursos gráficos 2D, preferencialmente vetoriais ou de resolução apropriada, armazenados localmente.

Não depender de imagens remotas.

Não usar emojis como ilustrações finais.

## Tipografia

Priorizar tipografia nativa do ecossistema Apple.

Utilizar a fonte do sistema e considerar o design rounded para títulos expressivos, quando adequado.

A tipografia deve ser:

- Legível.
- Hierárquica.
- Adaptável ao tamanho de texto configurado pelo usuário.
- Consistente com o restante da identidade.

Evitar fontes muito decorativas em parágrafos e controles.

## Componentes

Criar componentes reutilizáveis para:

- Botão principal.
- Card de escolha.
- Ilustração da garrafa.
- Etapa de consequência.
- Agrupamento de garrafas.
- Indicadores de progresso.
- Texto contextual.
- Conteúdo de fontes.

O estilo personalizado deve conviver com comportamentos nativos de navegação e acessibilidade.

---

# 6. Light Mode e Dark Mode — Requisito obrigatório

O Vesum deve oferecer suporte completo às aparências clara e escura do iOS e iPadOS desde o início do desenvolvimento.

**Não implementar somente o Light Mode.**

O aplicativo deve acompanhar automaticamente a aparência definida nas configurações do sistema.

Não forçar permanentemente `.preferredColorScheme(.light)` ou `.preferredColorScheme(.dark)`.

## Light Mode

Paleta inicial:

| Token | Valor |
|---|---|
| Background | #F4F0E8 |
| Primary text | #283B32 |
| Secondary text | #435B4B |
| Forest green | #283B32 |
| Terracotta | #C78960 |
| Sage | #B7C4B0 |
| Warm yellow | #F2D38B |

## Dark Mode

Paleta inicial proposta:

| Token | Valor |
|---|---|
| Background | #121C17 |
| Surface | #202E25 |
| Primary text | #F4F0E8 |
| Secondary text | #D4DED4 |
| Forest green accent | #304A3C |
| Terracotta accent | #D69A75 |
| Sage | #B7C4B0 |
| Warm yellow | #E9C979 |

Esses valores são pontos de partida. Ajustar as combinações após testes reais de contraste.

## Regras de implementação das cores

1. Centralizar as cores do produto em tokens semânticos.
2. Usar cores adaptáveis, preferencialmente assets do catálogo com variantes Any/Dark.
3. Criar variantes de contraste aumentado quando necessário.
4. Evitar espalhar valores hexadecimais diretamente pelas Views.
5. Utilizar cores semânticas do sistema quando apropriado para controles e elementos nativos.
6. Não implementar o Dark Mode invertendo simplesmente todas as cores.
7. Garantir que textos, cartões, bordas e botões sejam legíveis nas duas aparências.
8. Não usar apenas cores para comunicar seleções, consequências ou estados.
9. Adaptar ilustrações escuras quando perderem visibilidade sobre novos fundos.
10. Evitar sombras e transparências que funcionem em Light Mode, mas comprometam o contraste no Dark Mode.

## Ilustrações em Dark Mode

Avaliar cada recurso visual.

Quando necessário, criar variantes Light e Dark no catálogo de assets.

Não aplicar filtros globais que distorçam a identidade das ilustrações.

A garrafa e as pessoas devem continuar reconhecíveis nos dois modos.

## Critérios de qualidade

Verificar contraste considerando WCAG AA como referência mínima:

- Aproximadamente 4,5:1 para texto comum.
- Aproximadamente 3:1 para texto grande.

Buscar contraste superior quando possível, especialmente para textos pequenos.

Testar também a opção Increase Contrast do sistema.

O Dark Mode deve parecer uma versão intencional da marca Vesum, não apenas uma adaptação automática improvisada.

---

# 7. Acessibilidade — Requisitos obrigatórios

A acessibilidade é um requisito de produto, não uma etapa opcional de polimento.

## Dynamic Type

Utilizar fontes escaláveis do sistema.

Evitar tamanhos fixos que impeçam a ampliação de texto.

Ao aumentar o tamanho da fonte:

- Os títulos não devem ficar cortados.
- Os botões devem continuar legíveis.
- Os controles devem continuar acessíveis.
- O conteúdo pode rolar quando necessário.
- Cards devem crescer e layouts podem reorganizar-se.

Não limitar artificialmente os tamanhos de acessibilidade para preservar uma composição visual.

## VoiceOver

Todos os controles devem possuir nomes e ações compreensíveis.

Ilustrações exclusivamente decorativas devem ser ocultadas do leitor de tela.

Ilustrações informativas devem possuir descrições significativas.

Na simulação:

- Os controles de pessoas e dias devem anunciar valores e opções.
- O total deve ser acessível.
- A visualização de milhares de garrafas não deve ser anunciada como milhares de elementos individuais.
- Fornecer um resumo acessível da quantidade representada.

Exemplo de informação acessível:

"100 people using one bottle each day for 30 days. Total: 3,000 bottles. Hypothetical example."

## Reduce Motion

Consultar a preferência do sistema por redução de movimento.

Ao ativá-la:

- Reduzir ou substituir deslocamentos grandes.
- Evitar efeitos de zoom prolongados.
- Utilizar transições discretas.
- Preservar todas as informações.
- Nunca depender exclusivamente de movimento para explicar a narrativa.

## Differentiate Without Color

Não comunicar escolhas usando apenas cor.

Utilizar também:

- Texto.
- Contornos.
- Símbolos.
- Estados selecionados acessíveis.
- Mudanças de conteúdo.

## Interatividade

Garantir áreas de toque adequadas, utilizando 44 × 44 pontos como referência mínima para controles principais.

Permitir navegação por toque, sem exigir gestos ocultos.

Oferecer feedback visual de interação.

Garantir ordem lógica de leitura e foco.

## Testes

Antes de considerar qualquer cena concluída, verificar:

- Light Mode.
- Dark Mode.
- Dynamic Type ampliado.
- VoiceOver.
- Reduce Motion.
- Increase Contrast.
- Differentiate Without Color.
- iPhone com tela menor.
- iPhone com Dynamic Island.
- iPad em diferentes tamanhos de janela.

Não afirmar que a acessibilidade foi testada quando ela foi apenas implementada teoricamente.

---

# 8. Padrões nativos Apple e HIG

Seguir a documentação oficial da Apple:

https://developer.apple.com/design/human-interface-guidelines/

Priorizar:

- Navegação previsível.
- Safe areas.
- Controles nativos quando apropriados.
- Tipografia dinâmica.
- Hierarquia de informações.
- Adaptação aos dispositivos.
- Estados de interação claros.
- Comportamento consistente com iOS e iPadOS.

## Navegação

A experiência do Vesum é narrativa e linear.

Não adicionar Tab Bar sem necessidade.

Utilizar uma navegação simples entre as cenas.

Preferir NavigationStack ou uma abordagem equivalente e acessível.

As ações de voltar devem preservar corretamente o estado da experiência quando adequado.

A tela Sources & notes deve ser apresentada como uma sheet nativa.

## Layout

Não posicionar elementos essenciais usando coordenadas absolutas dependentes de um único iPhone.

Respeitar áreas seguras.

Usar `safeAreaInset` para ações inferiores quando apropriado.

Não cobrir conteúdos com a Dynamic Island ou o Home Indicator.

Evitar páginas muito longas e empilhamentos excessivos de cartões.

Manter as interações principais próximas de seus resultados visuais.

## iPadOS

A interface deve funcionar também no iPad.

Não simplesmente esticar o layout do iPhone.

Utilizar composições adaptativas, com ilustrações e textos lado a lado quando houver espaço.

Suportar orientações e tamanhos de janela relevantes.

Não presumir que o aplicativo estará sempre em tela cheia.

## Animações

Priorizar técnicas nativas:

- `withAnimation`
- Transições.
- `scaleEffect`
- `opacity`
- `offset`
- Animações de estado.
- Animações discretas com spring quando apropriado.

Evitar tecnologias complexas que não sejam necessárias para o MVP.

As animações devem explicar a narrativa e não servir apenas como decoração.

---

# 9. Requisitos técnicos

## Obrigatórios

- Swift.
- SwiftUI.
- Dados locais.
- Sem dependência de conexão à internet.
- Sem login.
- Sem backend.
- Sem banco de dados remoto.
- Sem analytics.
- Sem rastreamento de usuários.
- Sem câmera ou GPS.
- Sem APIs externas.
- Sem dependências externas desnecessárias.

Não utilizar WebView para reproduzir o protótipo do Figma Make.

A implementação final deve ser realmente nativa.

## Arquitetura

Preferir uma estrutura pequena, simples e organizada por responsabilidade.

Estrutura sugerida, adaptável ao estado real do repositório:

VesumApp

ExperienceFlowView

Models:
- DisposalChoice
- ExperienceStep
- WasteSimulation

Views:
- ChoiceView
- ConsequenceView
- AccumulationView
- RealityView
- ReflectionView

Components:
- VesumButton
- ChoiceCard
- BottleIllustration
- BottleCluster
- ConsequencePath

DesignSystem:
- VesumColors
- VesumTypography
- VesumSpacing

Resources:
- Assets
- EnvironmentalSources

Não criar uma arquitetura complexa com camadas de serviços, repositórios, injeção de dependência ou persistência se elas não forem necessárias.

Utilizar estado SwiftUI apropriado à simplicidade do projeto.

Centralizar a lógica matemática da simulação para facilitar testes.

---

# 10. Qualidade, testes e manutenção

## Requisitos mínimos de qualidade

- Código legível.
- Nomes consistentes.
- Componentes reutilizáveis quando houver benefício real.
- Ausência de dependências desnecessárias.
- Separação entre dados, apresentação e lógica quando apropriado.
- Tratamento correto de estados.
- Interface responsiva.
- Funcionamento offline.
- Acessibilidade implementada junto com cada cena.

## Testes da simulação

Validar todas as nove combinações de pessoas e dias.

Testar também alterações rápidas e repetidas.

O contador deve sempre apresentar o resultado esperado.

## Testes de navegação

Verificar:

- Escolha de lixo comum.
- Escolha de separação para reciclagem.
- Retorno à escolha.
- Try the other path.
- Avanço pela narrativa.
- Sources & notes.
- Fechamento da sheet.
- Explore again.
- Restauração do estado inicial.

## Build

Após implementar cada etapa relevante, tentar compilar e executar os testes disponíveis.

Caso não seja possível executar o Xcode ou o Simulator, informar explicitamente o que não foi verificado.

Não afirmar que o aplicativo funciona sem ter evidências suficientes.

---

# 11. Escopo proibido nesta versão

Não desenvolver:

- Login e cadastro.
- Perfil de usuário.
- Histórico pessoal de resíduos.
- Rastreamento de hábitos.
- Ranking.
- Gamificação com pontos.
- Sistema de notificações.
- Chat.
- Reconhecimento de materiais por câmera.
- Mapas de pontos de coleta.
- Novos cenários de resíduos.
- Dashboard.
- Integrações externas.
- Estatísticas não verificadas.
- Simuladores adicionais fora do fluxo aprovado.

A qualidade da experiência é mais importante que a quantidade de funcionalidades.

---

# 12. Fluxo de trabalho com a desenvolvedora

A comunicação deve acontecer em português brasileiro.

Os nomes técnicos, identificadores de código e textos visíveis no aplicativo devem estar em inglês.

Para cada tarefa:

1. Ler o estado atual dos arquivos envolvidos.
2. Verificar alterações locais existentes antes de editar.
3. Explicar brevemente o objetivo da implementação.
4. Identificar possíveis riscos.
5. Implementar apenas o escopo solicitado.
6. Verificar o resultado com os recursos disponíveis.
7. Relatar arquivos alterados, decisões e testes.
8. Identificar eventuais pontos pendentes.

Não descartar mudanças locais da desenvolvedora.

Não executar operações destrutivas no Git sem autorização.

Não fazer commits ou pushes automaticamente sem solicitação.

Quando houver mais de uma solução possível, preferir a que respeite a HIG, preserve a identidade visual e seja mais simples de manter.

Se o Figma Make apresentar uma interação difícil de reproduzir nativamente, propor uma alternativa SwiftUI que preserve a intenção da experiência.

Não tentar reproduzir cegamente HTML, CSS ou padrões de navegação web.

O protótipo é uma referência visual e funcional; a implementação deve ser adaptada às características do ecossistema Apple.

---

# 13. Prioridades de implementação

Trabalhar em entregas pequenas e verificáveis.

Ordem sugerida:

**Etapa 1 — Fundação**
- Design tokens com Light/Dark Mode.
- Navegação.
- Modelos principais.
- Tela de escolha funcional.

**Etapa 2 — Consequências**
- Dois caminhos distintos.
- Progressão acessível.
- Try the other path.

**Etapa 3 — Acúmulo coletivo**
- Controles de pessoas e dias.
- Lógica matemática.
- Contador.
- Visualização agrupada.

**Etapa 4 — Narrativa completa**
- Revelação de outras pessoas.
- Estatística nacional.
- Reflexão final.
- Sources & notes.

**Etapa 5 — Polimento**
- Ilustrações finais.
- Animações.
- Acessibilidade.
- Dark Mode.
- Adaptação para iPad.
- Testes completos.

Apesar dessa divisão, Light/Dark Mode e acessibilidade devem ser considerados desde a primeira etapa, não adicionados somente no final.

---

# 14. Critérios de sucesso do MVP

O aplicativo será considerado funcional quando:

1. Abrir corretamente no iPhone.
2. Funcionar também no iPad.
3. Acompanhar o modo claro ou escuro do sistema.
4. Permitir as duas escolhas de descarte.
5. Mostrar consequências distintas e cientificamente responsáveis.
6. Permitir comparar os caminhos.
7. Apresentar a mudança de perspectiva individual para coletiva.
8. Calcular corretamente o acúmulo de garrafas.
9. Exibir o dado nacional com a devida contextualização.
10. Mostrar alternativas realistas.
11. Permitir reiniciar a experiência.
12. Disponibilizar fontes e informações sem conexão à internet.
13. Respeitar preferências essenciais de acessibilidade.
14. Funcionar sem backend ou serviços externos.
15. Ser compreensível sem leitura excessiva.

O produto deve demonstrar a Big Idea:

**Small choices. Collective consequences.**

E encerrar com a identidade:

**vesum. — Every trace adds up.**

---

# 15. Comportamento esperado do agente

Você é responsável por proteger a coerência técnica e a experiência do Vesum.

Não priorize velocidade a ponto de comprometer a acessibilidade.

Não priorize animações a ponto de comprometer a funcionalidade.

Não priorize a reprodução exata do Figma a ponto de comprometer os padrões Apple.

Não adicione funcionalidades apenas porque são fáceis de gerar.

Seu objetivo é ajudar a desenvolvedora a entregar um aplicativo pequeno, original, expressivo, funcional, acessível e genuinamente nativo.

Ao finalizar cada tarefa, responda com:

- O que foi implementado.
- Quais arquivos foram alterados.
- Quais testes foram executados.
- O que ainda precisa ser validado.
- Qual é a próxima etapa recomendada.