# Roteiro do SEU vídeo (entrega no YouTube) — o que mostrar e o que falar

O enunciado **não define duração** para o vídeo. Ele pede: "elabore um vídeo explicando detalhes de sua implementação", com o link no README e **todos os membros participando**. Pela conta de palavras e ações (veja "Tempo estimado" no fim), ele leva **cerca de 17:38 completo** ou **14:35 enxuto**, mas é estimativa: **não corte nada da lista de obrigatórios abaixo** para encurtar.

## O que o vídeo PRECISA ter (vem do enunciado do Canvas)

| Exigido pelo professor | Cena do roteiro | Obrigatório? |
|---|---|---|
| Pelo menos 4 classes novas, relacionadas por pelo menos 2 tipos de relação (one-to-one, one-to-many, many-to-many, many-to-many com tabela no meio) | **3** | **Sim** |
| CRUD completo de pelo menos 2 classes | **4b** (jogos: criar, ler, alterar, apagar) + **4e** (noites) | **Sim** |
| Autenticação nas ações destrutivas | **4f**, **4h** | **Sim** |
| Endpoints que associam as classes entre si | **4c** (jogo e tag), **4e** (jogo e membro na noite) | **Sim** |
| Endpoint de consulta com filtro e ordenação por query | **4d** | **Sim** (e foi o que ele cobrou) |
| Práticas das aulas: **logs**, **exceções** e **segurança** | **5**, **4i**, **4f** | **Sim** (o enunciado diz "pelo menos 2 dos principais serviços") |
| Explicar detalhes da implementação | cenas **2** e **3** e os trechos de código | **Sim** |
| Todos os membros aparecem | você é o único membro | **Sim** |

**Recomendado (das aulas, mas não está na lista do enunciado):** testes e CI (cena 6), configuração externalizada (4f), validação do DTO (4i), `/health` e Bootstrapper (4a).

**Extras que você pode tirar se quiser encurtar (marcados *opcional* na tabela de tempo):** 4g (placar), 4j (Tag e Membro), 4k (música) e a cena 7. Os de relacionamento já aparecem no código da cena 3, então nada obrigatório se perde.

**Como usar este roteiro**
- Cada cena tem **NA TELA** (o que abrir) e **FALE** (o texto, em primeira pessoa). Fale com as suas palavras; o texto é um guia, não precisa ser decorado.
- Entre parênteses está o minuto do **vídeo guia** onde eu mostro a mesma coisa, para você assistir antes de gravar.
  - **Swagger** = `video-guia/guia-swagger-completo.mp4`
  - **Código** = `video-guia/guia-codigo-e-terminal.mp4`
- Tudo que aparece aqui foi executado de verdade: login, filtro dinâmico, 401, 204, 404, 422, placar 12/9 pontos, 168 testes, 91% de cobertura.

---

## Antes de gravar (10 min)

1. **Reinicie o servidor** (`Ctrl+C` e `./gradlew bootRun`): o banco zera e os IDs batem com o roteiro.
2. Abra 3 janelas: **Swagger** (http://localhost:8080/api), **IntelliJ** com o projeto, **terminal** na pasta do projeto.
3. Faça **login no Swagger e Authorize antes** de gravar, se quiser pular essa parte. O token do admin vale **1 hora**.
4. **Gravação de tela:** `Cmd + Shift + 5` → "Gravar tela inteira" ou uma região → Opções → microfone. Feche notificações (modo Não Perturbe).
5. **Aumente a fonte** do IntelliJ e do terminal (`Cmd +`) para dar para ler no YouTube.
6. Grave em **uma tomada só** ou em cenas curtas, e junte depois. Errou? Respire, repita a frase e corte na edição.
7. Suba no YouTube como **Não listado** e cole o link no README (linha "Link do YouTube entra aqui antes da entrega").

---

## CENA 1 — Abertura (≈ 0:48)

**NA TELA:** README do GitHub ou a pasta do projeto no IntelliJ.

**FALE:**
> "Olá, professor. Eu sou o Lucas Brascher e este é o meu trabalho final de Backend, na Opção 1, estendendo o servidor visto em aula.
> O projeto se chama Mesa Redonda: é o backend de uma liga de board games, com catálogo de jogos, noites de jogo, placar e uma fila de música com votação.
> A autenticação com JWT, os usuários e as roles vieram da aula. O resto, jogos, tags, noites, membros, placar e música, é meu: são 11 entidades novas e 47 endpoints novos, todos documentados no Swagger, com 168 testes automatizados."

---

## CENA 2 — Estrutura do projeto  (Código 0:06) (≈ 0:44)

**NA TELA:** IntelliJ, pasta `src/main/kotlin/br/pucpr/authserver`, abrindo cada pacote.

**FALE:**
> "Organizei por entidades e não por camadas, como vimos na aula 02. Cada pasta é um assunto: boardgames, nights, music, security. Dentro dela tem controller, service, repository e os DTOs de request e response.
> Assim fica fácil achar tudo de uma funcionalidade e não devolvo a entidade direto nos controllers, só DTOs."

---

## CENA 3 — Modelo de dados e relacionamentos  (Código 0:16 a 1:22) (≈ 1:34)

Abra cada arquivo e **aponte as linhas**.

**3a. Many-to-many simples**
**NA TELA:** `boardgames/BoardGame.kt`, linha 34 (`@ManyToMany`, `@JoinTable`).
> "Aqui está um many-to-many: um jogo tem várias tags e uma tag pode estar em vários jogos. O JPA cria sozinho a tabela do meio, a `board_game_tag`, só com os ids dos dois lados."

**3b. Many-to-many com tabela no meio**
**NA TELA:** `nights/NightGame.kt`, depois `nights/NightRegistration.kt`.
> "Quando a relação precisa guardar informação própria, `@JoinTable` não basta, então a ligação vira uma entidade. O `NightGame` liga a noite ao jogo e guarda a ordem do draft e se está confirmado. O `NightRegistration` liga a noite ao membro e guarda o papel dele: host, player, DJ.
> Também tem restrições no banco: o mesmo jogo não entra duas vezes na mesma noite."

**3c. One-to-one**
**NA TELA:** `music/MusicRoom.kt`, linha 29 (`@OneToOne`).
> "Aqui um one-to-one: cada noite tem no máximo uma sala de música. O `unique = true` garante isso no banco, e o `@OnDelete CASCADE` apaga a sala junto com a noite."

**3d. Many-to-one**
**NA TELA:** `music/QueueEntry.kt`.
> "E o lado 'muitos' do one-to-many aparece como many-to-one: várias entradas da fila apontam para uma sala, uma faixa e um membro."

---

## CENA 4 — Demo no Swagger  (Swagger inteiro, 12 min)

**NA TELA:** `http://localhost:8080/api`.

**4a. Swagger, Bootstrapper, /health, login e Authorize** (Swagger 0:00 a 0:34)
*(O `/health` não aparece no vídeo guia: abra `health-controller` → `GET /health` → Execute, 5 segundos. Para o Bootstrapper, abra `Bootstrapper.kt` por 10 segundos.)*
> "Vou demonstrar pelo Swagger, que é a documentação gerada automaticamente pelo springdoc a partir dos controllers; as rotas com cadeado são as que têm `@SecurityRequirement`.
> Ao subir, o `Bootstrapper` já cria o admin, 4 tags e 4 membros, como vimos na aula 05. Também existe um `GET /health`, que devolve `status OK`, usado em load balancers.
> Primeiro o login: `POST /users/login` com o admin. O servidor devolve um token JWT. Eu copio só o token, sem a palavra Bearer, clico em Authorize e colo. Daqui para frente o Swagger manda o token em cada requisição."

**4b. CRUD de jogos** (Swagger 0:34)
> "Agora o CRUD de jogos. No POST eu crio o Pandemic e recebo 201 Created. Crio o Codenames e o Azul. O GET por id busca um deles, e o PUT altera: vou acrescentar uma descrição ao Codenames."

**4c. Associação many-to-many** (Swagger 2:14)
> "Para associar, `POST /board-games/1/tags/3` coloca a tag coop no Pandemic. Posso colocar várias tags no mesmo jogo: o Codenames recebe dedução e party. No GET dele aparecem as duas tags, porque é muitos para muitos."

**4d. Filtro dinâmico** (Swagger 3:20) — *a parte que o professor cobrou*
> "O enunciado pede um endpoint de consulta com filtro e ordenação por parâmetros de query. Eu fiz um filtro dinâmico: quem chama escolhe o campo e o operador. No campo `filters` eu mando um JSON, por exemplo duração menor ou igual a 45 e peso maior ou igual a 2. O servidor monta a consulta na hora e devolve o Pandemic e o Azul; o Codenames fica de fora porque tem peso 1.
> Os operadores são igual, diferente, maior, maior ou igual, menor, menor ou igual e like para texto. O `sort` ordena, por exemplo pela duração decrescente.
> E o filtro é seguro: se eu pedir um campo que não existe, como `preco`, o servidor responde 400 com a mensagem 'Invalid filter field'. Só campos de uma lista permitida entram."

**NA TELA (mostrar o código por 40 s):** `filters/DynamicFilter.kt`. (Código 2:40 a 3:46)
> "No código, o `DynamicFilter` recebe os parâmetros, valida campo, operador e tipo do valor, e devolve uma `Specification` do JPA, que é uma consulta montada em tempo de execução. O repositório estende `JpaSpecificationExecutor` e o service chama `findAll` com essa especificação e a ordenação. Isso vale para jogos, noites, faixas e membros."

**4e. Noite de jogo** (Swagger 4:46)
> "Agora uma noite. Crio a noite, que nasce com status DRAFT. Adiciono dois jogos ao draft, e cada um recebe uma ordem. Depois adiciono dois membros, o Lucas como host e a Ana como player. No detalhe da noite aparecem os jogos com a ordem e os membros com o papel."

**4f. Segurança: 401 sem token** (Swagger 6:36)
> "Agora a segurança. Vou tirar o token pelo Logout e tentar confirmar o draft: `PUT /game-nights/1/draft`. A resposta é 401 Unauthorized, porque a rota é protegida. Autorizo de novo e agora funciona, e a noite passa para OPEN."

**NA TELA (mostrar o código por 40 s):** `security/SecurityConfig.kt` e `security/JWT.kt`. (Código 1:22 a 2:40)
> "No `SecurityConfig` a sessão é stateless, sem sessão no servidor, e o CSRF fica desligado porque uso token no header e não cookie. Os GET e os cadastros são públicos, e tudo o resto, incluindo todo DELETE, exige autenticação. Sem token a resposta é 401.
> O `JwtTokenFilter` roda antes da autenticação, lê o header Authorization, valida a assinatura e o emissor e coloca o usuário no contexto de segurança. O token é criado no `Jwt`, assinado com HMAC e com expiração: 48 horas para usuário comum, 1 hora para admin. O segredo vem do `security.yaml`, por variável de ambiente `JWT_SECRET`."

**NA TELA (mostrar por 25 s):** `resources/security.yaml` e `security/SecurityProperties.kt`. (Código 2:20 a 2:40)
> "Isso é a configuração externalizada da aula 08: o `security.yaml` é importado pelo `application.yaml`, e a classe `SecurityProperties`, com `@ConfigurationProperties`, recebe emissor, segredo e tempos de expiração. A variável de ambiente `JWT_SECRET`, quando existe, sobrescreve o valor de desenvolvimento, então o segredo não precisa ficar no código em produção."

**4g. Placar** (Swagger 7:25)
> "O placar tem regra de negócio. O Lucas em primeiro lugar no Pandemic, com 2 de bônus, faz 11 menos 1, mais 2, igual a 12 pontos. A Ana em segundo faz 9. Esses pontos somam na pontuação de temporada de cada membro, que eu recalculo a cada mudança, e o ranking sai com o filtro dinâmico: pontos maior ou igual a 1, ordenado por pontos decrescente. Lucas 12, Ana 9."

**4h. DELETE protegido** (Swagger 8:27)
> "As ações destrutivas exigem autenticação, que é um requisito do enunciado. Sem token, o DELETE do jogo 3 dá 401. Com token, dá 204 No Content. Se eu buscar o jogo 3 de novo, recebo 404 com a mensagem em JSON.
> Por baixo, esse delete é `@Transactional`: apaga os placares do jogo, solta as tags e apaga o jogo, tudo ou nada. Se uma etapa falhar, nada é desfeito pela metade."

**4i. Validação e erros** (Swagger 9:31)
> "Para entrada inválida, mando um jogo sem nome nem campos. O servidor responde 422 no formato ProblemDetail, o padrão RFC 9457 que vimos na aula 03, com um campo `errors` listando cada problema."

**NA TELA (mostrar o código por 20 s):** `boardgames/requests/CreateBoardGameRequest.kt`.
> "A validação vem do DTO de entrada: `@NotBlank`, `@NotNull`, `@Min` e `@Max` nos campos, e `@Valid` no controller. Todos os campos são nuláveis, como ensinado na aula 03, para a validação apontar o campo faltando em vez de quebrar na leitura do JSON."

**NA TELA (mostrar o código por 25 s):** `exceptions/ApiExceptionHandler.kt`. (Código 3:46)
> "O `ApiExceptionHandler` trata a validação, o JSON malformado e o tipo errado na URL. As exceções de domínio mantêm o status do `@ResponseStatus`, e qualquer erro inesperado vira 500 sem detalhes para o cliente, com o stacktrace só no log."

**4j. Tag e Membro** (Swagger 9:48) — *pode cortar se estiver passando de 11 min*
> "Também fiz o CRUD completo de Tag e de Membro. O DELETE de tag exige token. E o membro não aceita pontos no cadastro: os pontos vêm do placar."

**4k. Fila de música** (Swagger 10:38) — *opcional*
> "E a fila de música: cada noite tem uma sala, as faixas entram na fila, os membros votam, um voto por membro por faixa, e a faixa vai para PLAYING com `PUT .../playing`. As rotas usam substantivos e não verbos, como na aula 02."

---

## CENA 5 — Logs  (Código 3:46 a 4:40) (≈ 0:39)

**NA TELA:** terminal do `bootRun`, depois de apagar um jogo no Swagger. Aponte as linhas com `INFO` e `WARN` (ignore as do Hibernate).
> "Os logs: cada service registra o que acontece. `INFO` quando cria ou atualiza, por exemplo 'Board game 1 created', e `WARN` quando apaga, 'Board game 3 deleted', para dar para auditar ações destrutivas. Os logs também vão para o arquivo `logs/spring.log`. As linhas do Hibernate são o SQL, que deixei ligado em desenvolvimento."

---

## CENA 6 — Testes e integração contínua  (Código 4:40 a 5:12) (≈ 0:56)

**NA TELA:** terminal, rode `./gradlew test` e espere o `BUILD SUCCESSFUL` (leva uns 12 s; pode acelerar na edição). Depois abra a aba **Actions** do GitHub.
> "Os testes: 168 testes, todos passando. São de três tipos: de service, com MockK e sem subir o Spring, que testam a regra de negócio; de controller e web, com MockMvc, que testam rotas, status HTTP e segurança; e de repositório, com H2 de verdade, que testam as consultas. A cobertura de linhas é de 91%.
> E o GitHub Actions roda esses testes a cada pull request. O repositório só aceita mesclar no `main` com esse check verde."

---

## CENA 7 — Limitações, com honestidade (≈ 0:46)

**NA TELA:** README ou o `SecurityConfig`/`UserService`.
> "Alguns pontos que eu sei que não são para produção. A senha do usuário está em texto puro, porque veio assim da base da aula, e eu usaria BCrypt. O banco é H2 em memória, então os dados somem ao reiniciar; em produção eu trocaria por PostgreSQL. Os cadastros de POST e PUT são públicos de propósito, porque o enunciado pede autenticação nas ações destrutivas. E o voto da fila recebe o membro no corpo, porque o `Member` ainda não está ligado ao `User` autenticado. É o próximo passo."

---

## CENA 8 — Declaração de uso de IA e encerramento (≈ 0:35)

> **Importante:** o plano de ensino (item 6.1) e a Resolução 274/2024 do CONSUN (item 2, IX) exigem declarar o uso de IA **nos materiais produzidos**, com este texto padrão. Se você usou IA para fazer o trabalho (e você declarou que usou o Claude Code), **fale isto no vídeo e mantenha no README**. Você me pediu para tirar do README para revisarmos; recoloque antes de entregar.

**FALE:**
> "Declaração de uso de IA, conforme a Resolução 274 do CONSUN: durante a preparação deste projeto de software, eu usei o Claude Code, da Anthropic, para escrever e revisar código, escrever testes e redigir a documentação. Após usar essa ferramenta, eu revisei e editei o conteúdo conforme necessário e assumo total responsabilidade pelo conteúdo.
> Obrigado, professor. O código está no GitHub, e o link está no README."

*(Só diga "revisei e assumo total responsabilidade" se for verdade. Por isso vale ensaiar tudo e ser capaz de explicar cada parte: ele pode pedir.)*

---

## Tempo estimado (calculado, não chutado)

**Como calculei:** contei as palavras de cada fala (**1502 palavras no total**) e dividi por **130 palavras por minuto** (ritmo calmo, com pausa). Somei, por cena, **10 segundos por ação na tela** (digitar o corpo, clicar em Execute, esperar a resposta), contando só **metade** disso porque você fala enquanto faz, mais **5 segundos** para trocar de janela.

| Cena | Fala | Total estimado | Começa em (completo) | Começa em (enxuto) |
|---|---|---|---|---|
| 1. Abertura | 0:43 | 0:48 | 0:00 | 0:00 |
| 2. Estrutura | 0:24 | 0:44 | 0:48 | 0:48 |
| 3. Relacionamentos | 1:09 | 1:34 | 1:32 | 1:32 |
| 4a. Swagger, Bootstrapper, /health, login | 0:43 | 1:03 | 3:06 | 3:06 |
| 4b. CRUD de jogos | 0:17 | 0:47 | 4:10 | 4:10 |
| 4c. Many-to-many jogo e tag | 0:16 | 0:41 | 4:58 | 4:58 |
| 4d. Filtro dinâmico (+ código) | 1:24 | 1:49 | 5:39 | 5:39 |
| 4e. Noite de jogo | 0:23 | 0:58 | 7:28 | 7:28 |
| 4f. Segurança 401 (+ código, config) | 1:26 | 1:51 | 8:26 | 8:26 |
| 4g. Placar e ranking *(opcional)* | 0:32 | 0:52 | 10:18 | — |
| 4h. DELETE protegido | 0:32 | 1:02 | 11:10 | 10:18 |
| 4i. Validação e erros (+ código) | 0:53 | 1:03 | 12:13 | 11:20 |
| 4j. Tag e Membro *(opcional)* | 0:13 | 0:33 | 13:17 | — |
| 4k. Fila de música *(opcional)* | 0:20 | 0:50 | 13:50 | — |
| 5. Logs | 0:24 | 0:39 | 14:40 | 12:24 |
| 6. Testes e CI | 0:36 | 0:56 | 15:20 | 13:03 |
| 7. Limitações *(opcional)* | 0:41 | 0:46 | 16:16 | — |
| 8. Declaração de IA e encerramento | 0:30 | 0:35 | 17:02 | 13:59 |
| **TOTAL** | **11:33** | **17:38** | | **14:35** (enxuto) |

**Leitura honesta dos números**
- O vídeo **completo** fica em torno de **17:38**. O **enxuto** (sem as cenas opcionais) em torno de **14:35**.
- Isso é **estimativa**. Muda bastante com o seu ritmo: falando a 150 palavras por minuto, só a fala cai de 11:33 para 10:00. Se parar para o Swagger carregar ou errar e repetir, passa disso.
- **A tabela é um guia de proporção, não um cronômetro.** Depois de ensaiar uma vez, troque estes números pelos seus.
- O enunciado **não limita a duração**. Se achar longo, tire só as cenas marcadas como opcionais. As obrigatórias ficam.

## Antes de enviar

- [ ] O vídeo mostra o **Swagger funcionando** e o **código** (o enunciado pede "detalhes de sua implementação").
- [ ] **Todos os membros participam.** No seu caso, só você.
- [ ] Subiu no YouTube como **Não listado**.
- [ ] Colou o **link no README** (e recolocou a **declaração de IA**).
- [ ] Fez o commit e o PR dessas duas mudanças do README.
