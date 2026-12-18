#!/bin/bash
# Fluxo da demo da parcial. Precisa do backend rodando (./gradlew bootRun).
A=http://localhost:8080/api
J='Content-Type: application/json'
step() { echo; echo "=== $1"; }

step "1. Login"
TOKEN=$(curl -s -X POST $A/users/login -H "$J" -d '{"email":"admin@authserver.com","password":"admin"}' | python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])')
echo "token: ${TOKEN:0:25}..."

step "2. Tags existentes"
curl -s $A/tags; echo

step "3. Criar board games"
curl -s -X POST $A/board-games -H "$J" -d '{"name":"Pandemic","minPlayers":2,"maxPlayers":4,"durationMinutes":45,"weight":3,"description":"Coop contra doencas"}'; echo
curl -s -X POST $A/board-games -H "$J" -d '{"name":"Codenames","minPlayers":2,"maxPlayers":8,"durationMinutes":15,"weight":1}'; echo
curl -s -X POST $A/board-games -H "$J" -d '{"name":"Azul","minPlayers":2,"maxPlayers":4,"durationMinutes":40,"weight":2}'; echo

step "4. Associar tag coop (id 3) ao Pandemic (id 1)"
curl -s -o /dev/null -w 'HTTP %{http_code}\n' -X POST $A/board-games/1/tags/3

step "5. Filtro e ordenacao"
curl -s "$A/board-games?tag=coop"; echo
echo "--- filtro dinâmico: campo.operador=valor"
curl -s "$A/board-games?durationMinutes.lte=45&weight.gte=2&sort=name,asc"; echo
curl -s -w '\nHTTP %{http_code}\n' "$A/board-games?preco.lte=10"
curl -s "$A/board-games?minPlayers=2&sort=durationMinutes,desc"; echo
curl -s -w '\nHTTP %{http_code}\n' "$A/board-games?sort=preco"

step "6. Criar noite e adicionar jogos e membros"
curl -s -X POST $A/game-nights -H "$J" -d '{"title":"Noite coop","scheduledAt":"2026-11-07T22:00:00Z","location":"Casa do Lucas"}'; echo
curl -s -o /dev/null -w 'add jogo 1: HTTP %{http_code}\n' -X POST $A/game-nights/1/games/1
curl -s -o /dev/null -w 'add jogo 2: HTTP %{http_code}\n' -X POST $A/game-nights/1/games/2
curl -s -o /dev/null -w 'add membro 1 HOST: HTTP %{http_code}\n' -X POST $A/game-nights/1/members/1 -H "$J" -d '{"role":"HOST"}'
curl -s -o /dev/null -w 'add membro 2: HTTP %{http_code}\n' -X POST $A/game-nights/1/members/2
curl -s $A/game-nights/1; echo

step "7. Confirmar draft (sem token e com token)"
curl -s -o /dev/null -w 'sem token (401): HTTP %{http_code}\n' -X PUT $A/game-nights/1/draft
curl -s -X PUT $A/game-nights/1/draft -H "Authorization: Bearer $TOKEN"; echo

step "8. Placar"
curl -s -X POST $A/game-nights/1/scores -H "$J" -d '{"memberId":1,"boardGameId":1,"placement":1,"bonusPoints":2}'; echo
curl -s -X POST $A/game-nights/1/scores -H "$J" -d '{"memberId":2,"boardGameId":1,"placement":2}'; echo
curl -s $A/game-nights/1/scores; echo

step "9. DELETE sem token e com token"
curl -s -o /dev/null -w 'sem token (401): HTTP %{http_code}\n' -X DELETE $A/board-games/3
curl -s -o /dev/null -w 'com token: HTTP %{http_code}\n' -X DELETE $A/board-games/3 -H "Authorization: Bearer $TOKEN"
curl -s -w '\nHTTP %{http_code}\n' $A/board-games/3

step "10. Musica: sala, faixa, fila, voto e tocar"
curl -s -X POST $A/game-nights/1/music-room -H "$J" -H "Authorization: Bearer $TOKEN" -d '{"mood":"chill"}'; echo
curl -s -X POST $A/tracks -H "$J" -d '{"title":"Clair de Lune","artist":"Debussy","durationSeconds":300}'; echo
curl -s -X POST $A/game-nights/1/queue -H "$J" -d '{"trackId":1,"memberId":2}'; echo
curl -s -X POST $A/game-nights/1/queue/1/votes -H "$J" -d '{"type":"UP","memberId":1}'; echo
curl -s -X PUT $A/game-nights/1/queue/1/playing -H "Authorization: Bearer $TOKEN"; echo
