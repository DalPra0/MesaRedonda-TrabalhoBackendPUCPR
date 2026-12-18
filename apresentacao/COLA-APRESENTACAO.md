# Cola da apresentação — "o professor pede X, eu mostro Y"

Você vai usar **3 janelas**. Deixe todas abertas antes dele chegar:

| Janela | O que é | Endereço |
|---|---|---|
| **Swagger** | onde você mostra a API funcionando | http://localhost:8080/api |
| **IntelliJ** | onde você mostra o código | projeto aberto |
| **Terminal** | logs do servidor e testes | `./gradlew bootRun` rodando |

Extra: aba do GitHub (https://github.com/DalPra0/MesaRedonda-TrabalhoBackendPUCPR) para mostrar o CI verde.

## Antes de ele chegar (5 min)

1. **Reinicie o servidor** (`./gradlew bootRun`): o banco H2 é em memória e zera, e os IDs do roteiro contam com banco limpo.
2. Abra o Swagger e faça **login** (passo 1 abaixo). **O token do admin vale só 1 hora** (`adminExpireHours: 1` em `security.yaml`). Se passar disso, faça login de novo.
3. Deixe `./gradlew test` pronto para rodar, se ele pedir.

## Como usar o Swagger (decore)

1. Clique no controller (ex.: `board-game-controller`), depois na rota, depois **Try it out**, preencha e **Execute**.
2. **Cadeado / Authorize** (topo da página): cole **só o token**, sem a palavra "Bearer". Rotas com cadeado fechado exigem isso.
3. Para mostrar "sem token": **Authorize → Logout**, execute (dá 401), depois autorize de novo.

---

## Ordem da demo (se ele disser "me mostra o que você fez")

Dados que já nascem prontos: **tags** party(1) euro(2) coop(3) deducao(4), **membros** Lucas(1) Ana(2) Bruno(3) Carla(4), admin `admin@authserver.com` / `admin`.

| # | O que fazer no Swagger | Resultado esperado | O que dizer |
|---|---|---|---|
| 1 | `user-controller` → `POST /users/login` `{"email":"admin@authserver.com","password":"admin"}` | token JWT | "Autenticação com JWT, vem da aula" |
| 2 | **Authorize**, colar o token | cadeados fecham | |
| 3 | `POST /board-games` (3 vezes, ver bodies abaixo) | 201, ids 1, 2, 3 | "CRUD de jogos" |
| 4 | `POST /board-games/1/tags/3` | 200 | "Associação many-to-many: jogo e tag" |
| 5 | `GET /board-games?tag=coop` | só o jogo 1 | "Filtro" |
| 6 | `GET /board-games` com `durationMinutes.lte=45` e `weight.gte=2` na **URL** (ver nota) | jogos que atendem aos dois | "**Filtro dinâmico**: eu escolho campo e operador" |
| 7 | `GET /board-games?preco.lte=10` | 400 `Invalid filter field: preco` | "Só campos permitidos, não filtra coluna qualquer" |
| 8 | `POST /game-nights` | noite `DRAFT` | |
| 9 | `POST /game-nights/1/games/1` e `/games/2` | 200 | "Tabela no meio: `NightGame` guarda a ordem do draft" |
| 10 | `POST /game-nights/1/members/1` body `{"role":"HOST"}` | 200 | "Tabela no meio: `NightRegistration` guarda o papel" |
| 11 | `PUT /game-nights/1/draft` **sem token** | **401** | "Ação protegida" |
| 12 | Authorize de novo, repete | status `OPEN` | |
| 13 | `POST /game-nights/1/scores` `{"memberId":1,"boardGameId":1,"placement":1,"bonusPoints":2}` | Lucas **12 pts** | "Regra de negócio: 11 − colocação + bônus" |
| 14 | `POST .../scores` `{"memberId":2,"boardGameId":1,"placement":2}` | Ana **9 pts** | |
| 15 | `DELETE /board-games/3` **sem token** → 401; com token → **204**; `GET /board-games/3` → 404 | | "DELETE exige autenticação" |
| 16 | (opcional) música: sala, faixa, fila, voto, tocar (ver passo 13 do `PASSO-A-PASSO-SWAGGER.txt`) | status `PLAYING` | "OneToOne: sala ↔ noite" |

**Bodies dos jogos (passo 3):**

```json
{"name":"Termo","minPlayers":1,"maxPlayers":4,"durationMinutes":30,"weight":3,"description":"joguinho de acertar palavra"}
{"name":"Codenames","minPlayers":2,"maxPlayers":8,"durationMinutes":15,"weight":1}
{"name":"Azul","minPlayers":2,"maxPlayers":4,"durationMinutes":40,"weight":2}
```

**Nota do passo 6 (filtro dinâmico):** o Swagger não tem campo para `durationMinutes.lte`. Mostre pelo **navegador** ou pelo **terminal**:

```bash
curl "http://localhost:8080/api/board-games?durationMinutes.lte=45&weight.gte=2&sort=name,asc"
```

(Ou cole a URL na barra do navegador: `http://localhost:8080/api/board-games?durationMinutes.lte=45&weight.gte=2`.)
A descrição da rota no Swagger também explica a sintaxe: abra `GET /board-games` e leia o texto abaixo do título.

---

## "Mostra onde está…" (o professor aponta, você abre)

Caminhos a partir de `src/main/kotlin/br/pucpr/authserver/`.

| Ele pede | Mostre no código | E na API |
|---|---|---|
| **Classes novas / relacionamentos** | `boardgames/BoardGame.kt:34` (`@ManyToMany` + `@JoinTable`), `nights/NightGame.kt` e `nights/NightRegistration.kt` (tabela no meio), `music/MusicRoom.kt:29` (`@OneToOne`), `music/QueueEntry.kt`, `Vote.kt`, `nights/ScoreEntry.kt` (`@ManyToOne`) | |
| **"Cadê o one-to-many?"** | `@ManyToOne` é o lado "muitos" do one-to-many (ex.: várias `QueueEntry` apontam para uma `GameNight`). "Mapeei só pelo lado many, que é o dono da chave." | |
| **CRUD completo** | `boardgames/BoardGameController.kt` (GET, POST, PUT, DELETE), também `TagController`, `nights/MemberController`, `GameNightController` | no Swagger, abra o controller |
| **Autenticação em ação destrutiva** | `security/SecurityConfig.kt:41` (o que é `permitAll`; o resto cai em `authenticated`) e `@SecurityRequirement` nos DELETE | DELETE sem token → 401 |
| **Endpoint de associação** | `BoardGameController` (`POST /{gameId}/tags/{tagId}`), `GameNightController` (jogos e membros) | passos 4, 9, 10 |
| **Filtro dinâmico** | `filters/DynamicFilter.kt` e `boardgames/BoardGameRepository.kt` (`boardGameSearch`) | passos 6 e 7 |
| **Ordenação** | `BoardGameService.kt` (`parseSort`, lista fixa de campos) | `?sort=durationMinutes,desc` e `?sort=preco` → 400 |
| **Logs** | `log.info` / `log.warn` nos services (ex.: `BoardGameService.kt`, 39 chamadas no total) | **terminal do bootRun**: apague um jogo e mostre `Board game 3 deleted`. Arquivo em `./logs/spring.log` |
| **Exceções / validação** | `exceptions/ApiExceptionHandler.kt` (ProblemDetail, campo `errors`) | `POST /board-games` com `{"name":""}` → **422** com `errors`; `GET /board-games/999` → 404 |
| **JWT** | `security/JWT.kt:24` (cria o token), `JwtTokenFilter.kt` (lê o `Bearer`), `SecurityConfig.kt` (`STATELESS`) | login → token |
| **Configuração externalizada** | `resources/security.yaml` (`${JWT_SECRET:...}`) e `security/SecurityProperties.kt` (`@ConfigurationProperties`) | |
| **Testes** | pasta `src/test/`, ex.: `nights/MemberServiceTest.kt` (MockK) e `filters/DynamicFilterTest.kt` (banco H2) | **terminal**: `./gradlew test` → `BUILD SUCCESSFUL`, 168 testes. Cobertura: `build/reports/jacoco/test/html/index.html` (91%) |
| **CI** | `.github/workflows/gradle.yml` | aba **Actions** no GitHub, check verde |
| **O que é seu e o que veio da aula?** | `apresentacao/GUIA-DEFESA.md`, seção 2 | |
| **Health check** | `HealthController.kt` | `GET /health` → `{"status":"OK"}` |

---

## Se ele perguntar o que NÃO tem (responda sem se desculpar)

| Pergunta | Resposta |
|---|---|
| Senha está em texto puro? | "Veio da base da aula e eu não mexi. Em produção usaria `BCryptPasswordEncoder` e guardaria só o hash." |
| POST e PUT não exigem login? | "Decisão consciente: o enunciado pede autenticação nas ações **destrutivas**; cadastrar durante a noite não deveria exigir login." |
| Banco em memória? | "H2, os dados somem ao reiniciar. Em produção troco o datasource por PostgreSQL; o JPA não muda." |
| Qualquer um vota por qualquer membro? | "`Member` ainda não é `User`. O próximo passo seria ligar o membro ao usuário autenticado." |
| O que você usou de IA? | "Usei o Claude Code para escrever código, testes e documentação, e revisei e testei tudo. Consigo explicar cada parte." |

Mais respostas prontas: `GUIA-DEFESA.md`, seções 4 e 5.

## Se algo der errado ao vivo

- **Swagger não abre:** porta 8080 ocupada → `lsof -i :8080`, mate o processo e suba de novo.
- **Rota deu 404 / IDs diferentes:** o servidor não foi reiniciado, então há dados de ensaio. Reinicie e refaça a ordem.
- **Token expirou (401 em tudo):** faça login de novo e autorize.
- **Um passo falha:** diga o que esperava e mostre o **teste** correspondente (os nomes dos testes descrevem a regra). Rodar `./gradlew test` com tudo verde é o plano B.
