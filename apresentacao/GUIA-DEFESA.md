# Guia de defesa — Mesa Redonda

Objetivo: mostrar que você **entende** o que construiu, não só que o código roda.
Regra de ouro: para cada coisa que disser, **aponte o arquivo** onde ela está.

---

## 1. O pitch (60 segundos, decore isto)

> "Mesa Redonda é o backend de uma liga de board games. Estendi o servidor visto em aula
> (usuários, roles e JWT) com 11 entidades novas: catálogo de jogos com tags, noites de jogo
> com draft e membros, placar com pontuação de temporada e uma fila de música com votação.
> São 47 endpoints novos, 168 testes automatizados e CI no GitHub Actions. Ações destrutivas
> exigem JWT, e as consultas aceitam filtro e ordenação por query param."

---

## 2. O que é seu e o que veio da aula (o professor VAI perguntar)

Comparando a base da aula (commit `4ab4d7c`) com o projeto hoje:

| | Origem | Onde |
|---|---|---|
| Usuários, roles, login, JWT, `UserService`, `Jwt`, `JwtTokenFilter` | **Aula** (ViniGodoy/backend-dev) | `users/`, `roles/`, `security/` |
| Exceções `NotFound/BadRequest/Unauthorized/Forbidden` | **Aula** | `exceptions/` |
| Board games + tags (CRUD completo dos dois) | **Seu** | `boardgames/` |
| Membros da liga (CRUD completo) | **Seu** | `nights/Member*` |
| Noites de jogo, draft, membros | **Seu** | `nights/GameNight*`, `NightGame`, `NightRegistration`, `Member` |
| Placar e pontos de temporada | **Seu** | `nights/Score*` |
| Fila de música com votos | **Seu** | `music/` |
| Tela web de ensaio (Vite) | **Seu** | `web/` |
| `ApiExceptionHandler` (JSON de erro) | **Seu** | `exceptions/ApiExceptionHandler.kt` |

Números: **64 arquivos novos em `src/main`** (+2.743 linhas) e **15 arquivos de teste novos** (+3.202 linhas).
Só 2 arquivos da base foram alterados: `Bootstrapper.kt` (tags e membros iniciais) e
[SecurityConfig.kt](../src/main/kotlin/br/pucpr/authserver/security/SecurityConfig.kt) (as regras das rotas novas).

Frase pronta: *"A autenticação e o JWT vieram da aula; eu usei e estendi com as regras das minhas rotas.
O domínio — jogos, noites, placar e música — é meu."*

---

## 3. Tópicos para dominar (explique com suas palavras)

### 3.1 Relacionamentos (o critério central do trabalho)

| Relação | Onde | Como explicar |
|---|---|---|
| `@ManyToMany` + `@JoinTable` | [BoardGame.kt:34](../src/main/kotlin/br/pucpr/authserver/boardgames/BoardGame.kt) | Um jogo tem várias tags e uma tag está em vários jogos. O JPA cria a tabela `BoardGameTag` sozinho. |
| N:N **com tabela no meio** (entidade própria) | `NightGame`, `NightRegistration` | Preciso guardar dados da relação: `draftOrder`/`confirmed` e `role`. Com `@JoinTable` não dá, então a ligação virou entidade com dois `@ManyToOne`. |
| `@OneToOne` | `MusicRoom` → `GameNight` | Cada noite tem no máximo uma sala (`unique = true`). |
| `@ManyToOne` | `ScoreEntry`, `QueueEntry`, `Vote` | Muitas linhas apontam para uma noite/jogo/membro. |

Regra extra: `MemberService.delete` recusa (400) apagar membro que já tem noite, placar ou voto, para não perder o histórico do placar. `TagService.delete` solta a tag dos jogos antes de apagar.

**Pergunta clássica:** *"Por que NightGame é uma entidade e não um @ManyToMany?"*
→ Porque a ligação tem atributos próprios (ordem do draft e confirmação). Se fosse só ligar, `@JoinTable` bastaria.

### 3.2 Regras de negócio que você implementou (mostram que não é só CRUD)

1. **Draft da noite** ([GameNightService.kt:165](../src/main/kotlin/br/pucpr/authserver/nights/GameNightService.kt)) —
   `confirmDraft` faz `DRAFT → OPEN → LIVE`; `LIVE` fica `LIVE`; `SCORED`/`CANCELLED` dão 400.
   Marca todos os `NightGame` como `confirmed = true`.
2. **Ordem do draft** — `addGame` usa `max(draftOrder) + 1`. Adicionar o mesmo jogo duas vezes devolve 204 (idempotente), não erro.
3. **Pontuação** (`ScoreService`) — `max(0, 11 - colocação) + bônus`. Criar, editar ou apagar um placar **recalcula**
   `seasonPoints` do membro (soma de todos os placares dele). Ex.: 1º com bônus 2 = 12; 2º = 9.
4. **Apagar em cascata na ordem certa** — `GameNightService.delete` apaga música, placares, jogos e inscrições antes da noite
   (por causa das chaves estrangeiras). `BoardGameService.delete` também limpa placares do jogo.
5. **Fila de música** (`MusicService`) — posição `max + 1` (inclusive depois de removidos); remover é *soft delete*
   (status `REMOVED`); tocar uma faixa move a que estava tocando para `DONE`; **um voto por membro por faixa**, votar de novo troca o tipo.

### 3.3 Filtro dinâmico e ordenação (critério do enunciado, pedido do professor)

`GET /board-games?durationMinutes.lte=60&weight.gte=2&name.like=cat&tag=coop&sort=durationMinutes,desc`
- **Dinâmico** = o cliente compõe o critério na URL e a consulta é montada na hora, sem rota nova. Cada parâmetro é
  `campo` (igual) ou `campo.operador` (`eq, ne, gt, gte, lt, lte, like`); os critérios se combinam com AND.
  Implementação: [DynamicFilter.kt](../src/main/kotlin/br/pucpr/authserver/filters/DynamicFilter.kt) devolve uma `Specification`
  (JPA Criteria); o repositório estende `JpaSpecificationExecutor` e o service chama `findAll(spec, sort)`.
- **Segurança do filtro:** só entram campos de uma **lista permitida por entidade** (`FILTER_FIELDS`), o valor é convertido para o
  tipo do campo (Int, Long, Boolean, Instant, enum, texto) e `like` só vale em texto. Qualquer coisa fora disso → 400 com mensagem
  (`Invalid filter field: preco`). Nada de filtrar por coluna arbitrária nem concatenar SQL.
- **Por que `Specification` e não JPQL fixa** (`(:p is null or ...)`)? A query fixa só aceita os parâmetros que eu previ; aqui o cliente
  escolhe campo e operador. Cada critério é um predicado independente.
- Os parâmetros nomeados (`tag`, `minPlayers`, `status`, `from`, `to`, `artist`, `name`...) continuam valendo e se somam ao filtro dinâmico.
- Vale para jogos, noites (`title, location, status, scheduledAt`), faixas (`title, artist, durationSeconds`) e membros
  (`displayName, email, seasonPoints`, com `sort=seasonPoints,desc` para o ranking).
- `sort=campo,direção` também é validado contra lista fixa → 400 se o campo não existir.

### 3.4 Segurança

Fluxo para explicar de ponta a ponta:
1. `POST /users/login` confere e-mail/senha → `Jwt.createToken` assina com HMAC (chave em `security.yaml`), com expiração
   (48h normal, 1h admin) e o usuário/roles dentro do token.
2. Nas próximas chamadas o cliente manda `Authorization: Bearer <token>`.
3. [JwtTokenFilter](../src/main/kotlin/br/pucpr/authserver/security/JwtTokenFilter.kt) roda **antes** do `BasicAuthenticationFilter`,
   valida assinatura e issuer e coloca o usuário no `SecurityContext`.
4. [SecurityConfig.kt:35](../src/main/kotlin/br/pucpr/authserver/security/SecurityConfig.kt): lista o que é `permitAll`;
   o resto cai em `.anyRequest().authenticated()` — então **todo DELETE** e `PUT .../draft`, `PUT .../playing`, `PUT .../skipped` exigem token.
5. Sessão `STATELESS` (nada de cookie de sessão); CSRF desligado porque a API usa token no header, não cookie.

### 3.5 Erros e logs

- `ApiExceptionHandler` (`@RestControllerAdvice` sobre `ResponseEntityExceptionHandler`) devolve **ProblemDetail (RFC 9457)**:
  `{"type","title","status","detail","instance"}` + `errors` (campo → lista de mensagens) nas validações e `message` (igual ao `detail`).
- Três caminhos: (1) `@Valid` falhou → **422** `Invalid request body` com `errors` (campo → mensagens); JSON malformado, enum inválido ou tipo errado na URL → 400 com o campo em `errors`; (2) exceção de domínio com `@ResponseStatus`
  (400/401/403/404) mantém o status; (3) qualquer outra → **500 genérico**, stacktrace só no log. `AccessDenied`/`Authentication`
  são repassadas ao Spring Security (senão virariam 500).
- Validação de entrada: `@NotBlank`, `@NotNull`, `@Min`, `@Max`, `@Email` nos `*Request` + `@Valid` no controller.
- Logs: `log.info` para criar/atualizar, `log.warn` para apagar/remover, `log.error` no 500; arquivo em `./logs` (no `.gitignore`).
  Nunca logo senha.

### 3.6 Testes (168, 91% de cobertura de linhas)

Três camadas — saiba dizer o que cada uma testa:
- **Service** (MockK, sem Spring): regra de negócio. Ex.: `GameNightServiceTest` — "insert deve dar BadRequest com título vazio".
- **Controller** / **Web** (`*ControllerTest`, `*WebTest`): rotas, status HTTP, JSON, segurança.
- **Repository** (`*RepositoryTest`, JPA com H2): as queries de filtro de verdade.

Provar ao vivo: `./gradlew test` → BUILD SUCCESSFUL.

---

## 4. Pontos fracos — conheça antes de te perguntarem

Melhor **você** apontar do que o professor descobrir. Resposta honesta, sem se desculpar demais:

| Ponto fraco | Resposta honesta |
|---|---|
| **Senha em texto puro** (`UserService.login` compara `user.password != password`) | "Veio da base da aula e eu não alterei. Em produção usaria `BCryptPasswordEncoder` e guardaria só o hash." |
| **Valor padrão do segredo JWT no repositório** (`security.yaml`) | "`security.yaml` lê `${JWT_SECRET:...}`: em produção a variável de ambiente sobrescreve o valor de desenvolvimento (Aula 08, ordem de busca das configurações). O padrão só existe para rodar local." ⚠️ O `.env.example` também lista `POSTGRES_*`, que **nada usa** (o banco é H2). |
| **POST/PUT de cadastro são públicos** | "Decisão consciente: o enunciado pede autenticação nas ações **destrutivas**, e cadastrar durante a noite não deveria exigir login. Se a regra fosse mais rígida, é só tirar as linhas do `SecurityConfig`." |
| **`GET` público, inclusive `/users`** (testado: 200 sem token) | "O `permitAll` em GET cobre tudo. A resposta não expõe senha (só id, e-mail e nome), mas dá para restringir `/users` com `@PreAuthorize`." |
| **CORS aberto (`*`) e console H2 liberado** | "Para desenvolvimento e para a tela de ensaio. Em produção restringiria origens e desligaria o H2 console." |
| **Banco H2 em memória** | "Dados somem ao reiniciar. Para produção trocaria o datasource por PostgreSQL/MySQL; o JPA não muda." |
| **Qualquer um pode votar como qualquer membro** (`memberId` vem no body) | "Os membros da liga ainda não são `User` com login. O próximo passo seria ligar o `Member` ao usuário autenticado." |

---

## 5. Perguntas prováveis, com a resposta curta

1. **O que é JWT?** Token assinado com 3 partes (header, payload, assinatura). O servidor valida a assinatura sem guardar sessão — por isso `STATELESS`.
2. **Por que o filtro vem antes do `BasicAuthenticationFilter`?** Para o usuário já estar autenticado quando as regras de `authorizeHttpRequests` rodam.
3. **Diferença entre `@Valid` e as exceções de domínio?** `@Valid` valida o *formato* do input (campo vazio, mínimo); a exceção de domínio valida *regra* (jogo já existe, estado inválido).
4. **O que faz `@Transactional`?** Várias operações no banco viram uma só: se uma falhar, tudo é desfeito. Usei no delete em cascata e no recálculo de pontos.
5. **Por que DTOs (`Request`/`Response`) e não a entidade direto?** Não expor a estrutura do banco, controlar o que entra e sai, evitar loops de serialização e campos que o cliente não deve mandar.
6. **O que é `@OnDelete(CASCADE)`?** Deixa o banco apagar as filhas junto com a mãe; uso em `NightGame`, `QueueEntry`, `Vote`.
7. **Como evitou duplicar jogo na mesma noite?** `UniqueConstraint(idGameNight, idBoardGame)` no banco **e** checagem no service (devolve 204).
8. **Por que `sort` e o filtro têm lista fixa de campos?** Segurança e previsibilidade: nada de ordenar por coluna arbitrária.
9. **Por que `seasonPoints` é recalculado e não incrementado?** Editar ou apagar um placar tornaria o incremento inconsistente; recalcular a soma é sempre correto.
10. **Como o Swagger sabe quais rotas exigem JWT?** `@SecurityRequirement(name = "jwt-auth")` nos controllers + `@SecurityScheme` no `SecurityConfig`; aparece o cadeado e o botão Authorize.
11. **O que mudaria para produção?** Hash de senha, segredo por variável de ambiente, banco real, 401 correto, CORS restrito, migrations (Flyway).
12. **Por que Kotlin?** Foi a linguagem da disciplina; `data class` para DTOs, null-safety e menos boilerplate.

---

## 6. Antes de apresentar (checklist, 15 min)

- [ ] `git pull` / `git status` limpo; repositório público no GitHub abre?
- [ ] **Reiniciar o backend** (`./gradlew bootRun`) — banco zerado, IDs da demo contam com isso
- [ ] Swagger abre em `http://localhost:8080/api`
- [ ] `bash apresentacao/demo.sh` roda sem erro (ensaie 1 vez, depois reinicie o backend de novo)
- [ ] `./gradlew test` passando (plano B se a demo falhar)
- [ ] Slides abertos + notas do orador visíveis
- [ ] **README tem o link do vídeo** (hoje ainda diz "entra aqui antes da entrega")
- [ ] Token do Canvas revogado

## 7. Se algo der errado ao vivo

- API não sobe: porta 8080 ocupada? `lsof -i :8080`. Mostre os **testes** e o Swagger/código.
- Um passo da demo falha: não entre em pânico, diga o que esperava e mostre o teste correspondente (nomes de teste descrevem a regra).
- Pergunta que você não sabe: *"Não implementei isso. Faria assim: ..."* — descrever o caminho vale mais do que inventar.
