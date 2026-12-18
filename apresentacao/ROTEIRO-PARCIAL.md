# Roteiro — Apresentação parcial (29/10)

Vale 30% da nota. Requisito da parcial: pelo menos metade dos endpoints implementada (estão todos).
Tempo sugerido: ~10 min (5 de slides + 5 de demo). As falas de cada slide estão nas notas do deck.

## Antes de entrar (15 min antes)

1. Reiniciar o backend para zerar o banco H2 (os IDs da demo assumem banco limpo):
   `./gradlew bootRun` na raiz do projeto.
2. Abrir no navegador: `http://localhost:8080/api` (Swagger).
3. Deixar um terminal aberto na raiz do projeto.
4. Plano B se algo falhar ao vivo: `./gradlew test` (113 testes passando).

## Slides (≈5 min)

| # | Slide | Mensagem principal |
|---|---|---|
| 1 | Capa | Mesa Redonda, Opção 1: estendi o servidor da aula |
| 2 | Ideia | Catálogo, noites, placar e música |
| 3 | Stack | Kotlin + Spring Boot 4, JPA/H2, JWT, 113 testes, CI |
| 4 | Modelo | 11 entidades; N:N, N:N com tabela no meio, 1:1, N:1 |
| 5 | Critérios | Checklist do enunciado, todos atendidos |
| 6 | Endpoints | 37 novos, todos no Swagger |
| 7 | Filtro | `GET /board-games?tag=coop&minPlayers=2&sort=name,desc` |
| 8 | Segurança | GET público, DELETE exige JWT (sem token: 401) |
| 9 | Logs | log.info/warn nos services; exceções → 400/401/403/404 |
| 10 | Demo | (troca para o terminal) |
| 11 | Próximos | Vídeo, README, ajustes até 12/11 |
| 12 | Fim | Perguntas |

## Demo (≈5 min)

Rodar tudo de uma vez: `bash apresentacao/demo.sh`, ou passo a passo pelo Swagger.
Dados que já vêm do Bootstrapper: tags `party`(1) `euro`(2) `coop`(3) `deducao`(4);
membros Lucas(1) Ana(2) Bruno(3) Carla(4); admin `admin@authserver.com` / `admin`.

| Passo | Requisição | Resultado esperado | Critério mostrado |
|---|---|---|---|
| 1 | `POST /users/login` | token JWT | autenticação |
| 2 | `POST /board-games` (Pandemic, Codenames, Azul) | 201, ids 1–3 | CRUD |
| 3 | `POST /board-games/1/tags/3` | 200 | associação N:N |
| 4 | `GET /board-games?tag=coop` | só Pandemic | filtro |
| 5 | `GET /board-games?minPlayers=2&sort=durationMinutes,desc` | Pandemic, Azul, Codenames | ordenação |
| 6 | `GET /board-games?sort=preco` | 400 "Invalid sort field" | exceções |
| 7 | `POST /game-nights` + `POST /game-nights/1/games/1` e `/2` | noite DRAFT com 2 jogos | tabela do meio |
| 8 | `POST /game-nights/1/members/1` body `{"role":"HOST"}` | membro com papel | tabela do meio com atributo |
| 9 | `PUT /game-nights/1/draft` sem token / com token | 401 / status OPEN | segurança |
| 10 | `POST /game-nights/1/scores` | Lucas 12 pts, Ana 9 pts | relação com 3 entidades |
| 11 | `DELETE /board-games/3` sem token / com token / `GET` | 401 / 204 / 404 | ação destrutiva protegida |
| 12 | (opcional) sala de música, fila, voto, tocar | status PLAYING | 1:1 MusicRoom |

Mostre também o terminal do `bootRun`: aparecem as linhas `Board game 3 deleted` (warn) etc.

## Perguntas prováveis

- **Sem token é 401 ou 403?** 401 (`HttpStatusEntryPoint`). 403 só para logado sem permissão.
- **Por que POST/PUT são liberados?** O enunciado pede autenticação nas ações destrutivas;
  cadastro fica aberto para facilitar o uso durante a noite. DELETE e confirmar draft são protegidos.
- **Onde está a tabela do meio?** `NightGame` (draftOrder, confirmed) e `NightRegistration` (role).
  `BoardGame`↔`Tag` usa `@ManyToMany` + `@JoinTable` (`BoardGameTag`).
- **Como é calculado o placar?** `max(0, 11 - colocação) + bônus` (em `ScoreService`).
  1º lugar com 2 de bônus = 12 pts; 2º lugar = 9. Os pontos somam em `seasonPoints` do membro.
- **Testes?** Kotest + MockK: testes de service, controller, repositório e web.

## Para a entrega final (12/11, 23h59)

- [ ] Gravar o vídeo explicando a implementação e subir no YouTube (não listado)
- [ ] Colocar o link do vídeo no README (hoje está "Link do YouTube entra aqui antes da entrega")
- [ ] Ajustar o que o professor sugerir hoje
- [ ] Entregar o link do GitHub no Canvas
