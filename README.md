# infra

Ambiente Docker Compose do sistema Doceterapia. O único repositório necessário
para executar a pilha: baixa imagens prontas e fixadas do GHCR e nunca faz build
por padrão.

## Ambientes suportados

- Windows 10 ou 11 com Docker Desktop e WSL2, com pelo menos 8 GB de RAM. Os limites
  de memória somam cerca de 2,1 GB, ou 2,4 GB com o adaptador Baileys.
- Linux com Docker Engine, como alternativa.
- Demonstração só com dados fictícios (`DEMO_DATA=true`).

## Requisitos

- Docker Engine 25 ou mais novo e Compose 2.20 ou mais novo. Versões antigas ignoram
  ou recusam o `start_interval` dos health checks.
- Um `.env` preenchido (veja abaixo). Nada mais no host.

## Soft launcher (Windows)

No Windows, o caminho recomendado é o **painel**: dar dois cliques em `doceterapia.cmd` (ou no
atalho `Doceterapia`) abre uma janela, sem console, que precisa só do Docker Desktop:
nada de editar arquivos à mão, instalar Node ou mudar a política de execução da máquina. Veja
[Painel do Windows](#painel-do-windows). Pelo terminal, na pasta do `infra`:

```bat
doceterapia init
doceterapia up
```

O `init` confere a máquina, cria o `.env` com segredos fortes e pergunta o nome (opcional, `Dona` se
em branco), o e-mail e a senha da DONA (a senha não aparece na tela), se quer dados de demonstração, o canal do WhatsApp e
os tokens externos; aperte Enter para adiar um token. O `up` sobe o sistema, confirma o
primeiro acesso entrando com esses dados, apaga a senha do `.env` e mostra o endereço. O
sistema web funciona com os tokens adiados; o assistente do WhatsApp só depois de
preenchê-los com um novo `doceterapia init`. O perfil `tunnel` só entra quando
`CHANNEL=cloud_api` e o token e o domínio do ngrok estão preenchidos; antes disso, um túnel
sem credencial nunca ficaria saudável e impediria a subida.

| Subcomando | O que faz |
|---|---|
| `doceterapia ajuda` | Lista os subcomandos |
| `doceterapia abrir` | Abre o sistema em tela cheia numa janela própria, se ele estiver respondendo |
| `doceterapia criar-atalho` | Cria na Área de Trabalho o atalho `Doceterapia`, que abre o painel |
| `doceterapia doctor` | Confere PowerShell, Docker Engine 25+, Compose 2.20+, memória e portas, com a correção de cada problema |
| `doceterapia init` | Cria ou completa o `.env`. Pode rodar de novo: nunca troca um segredo existente |
| `doceterapia up` | Sobe tudo, confirma o primeiro acesso e mostra o endereço |
| `doceterapia aplicar <serviço>` | Recria o serviço para valer uma mudança feita no `.env`. O `docker compose restart` não relê o `.env` |
| `doceterapia down` | Para o sistema. Nunca apaga dados e recusa qualquer argumento |
| `doceterapia backup` | Grava o banco e a sessão do WhatsApp em `backups\AAAA-MM-DD_HHmmss\` |
| `doceterapia restore <pasta>` | Sem pasta, lista os backups. Com pasta, pede que se digite `RESTAURAR`, faz um backup de segurança e restaura |
| `doceterapia atualizar` | Compara as tags do `.env.example` com as do `.env`, faz backup, troca as tags, acrescenta as variáveis novas, baixa as imagens e sobe |
| `doceterapia logs <serviço>` | Acompanha o log do serviço. Sem nome, lista os serviços |
| `doceterapia resetar-banco` | Pede que se digite `APAGAR`, faz backup e recria só o banco, perguntando de novo o nome, o e-mail e a senha da DONA e os dados de demonstração |

### Painel do Windows

O `doceterapia.cmd` sem argumentos chama o `doceterapia.vbs`, que abre o painel com o PowerShell
oculto. Com argumentos, o `.cmd` continua sendo o terminal descrito acima.

Só um painel roda por vez: clicar de novo no atalho, com o painel aberto ou escondido atrás do
sistema, traz o painel existente para a frente em vez de abrir outro.

O painel é uma janela só: o menu, o andamento das operações, o assistente e as configurações são
telas que se trocam dentro dela. Ao escolher uma ação, a janela mostra na hora uma tela de
carregamento, enquanto a próxima tela é preparada.

- **Topo:** um farol verde com "Sistema ligado", ou vermelho com "Sistema desligado" ou "Sistema
  não configurado".
- **Botão principal:** `Abrir sistema`. Ele confere se o sistema responde, oferece ligá-lo quando
  está parado e abre o Microsoft Edge (ou o Google Chrome) em modo aplicativo e em tela cheia, sem
  abas nem barra de endereço, na porta configurada, com um perfil separado em
  `%LOCALAPPDATA%\Doceterapia\navegador`. Para sair da tela cheia, use F11; para fechar, Alt+F4.
  Sem Edge nem Chrome, o endereço abre no navegador padrão. O painel mostra "Abrindo o sistema..."
  até a janela do sistema aparecer e então se esconde; quando essa janela fecha, o painel volta ao
  menu. Se a janela não aparecer em 30 segundos, o painel volta ao menu. Antes da primeira
  configuração, o botão principal é `Configurar o sistema`.
- **Configurar o sistema:** botão único de configuração. Sem arquivo de configuração ou sem banco,
  abre o assistente da primeira vez; com o banco já criado, abre as configurações. A conta da DONA
  e os dados de demonstração só são perguntados ao criar o banco; para perguntá-los de novo, use
  **Apagar e recriar o banco**.
- **Assistente da primeira vez:** até três telas, com Voltar, Avançar e Concluir:
  conta da DONA (só enquanto não há banco), WhatsApp (canal, telefone e chaves, com a opção de
  configurar as chaves depois) e resumo. Cada tela confere os campos antes de avançar e marca o
  campo com problema. Concluir grava a configuração e liga o sistema.
- **Configurações:** muda depois o canal, o telefone e as chaves. Chave em branco
  mantém a atual. Ao salvar, só os serviços que leem o valor alterado são recriados (por exemplo,
  a chave do Gemini recria só o `orquestrador`); trocar o canal desliga e liga tudo, sem apagar
  dados. Com o sistema desligado, a mudança vale na próxima vez que ele ligar. A porta do
  front-end e a conta da DONA não mudam por aqui.
- **Ver logs:** escolhe qualquer serviço já criado, ligado ou parado, e abre um console com as
  últimas 200 linhas e as novas, em tempo real. Para um serviço parado, avisa antes que o registro
  é o histórico até ele parar.
- **Estado dos serviços:** tela com um farol por serviço (saudável, ligando, reiniciando, com
  problema ou parado) e o botão Atualizar. O menu continua mostrando só ligado ou desligado.
- **Parear WhatsApp** (canal `baileys`): mostra o QR desenhado na própria janela, atualizado
  sozinho a cada 5 segundos enquanto a conta não está pareada. Depois de parear, lista os grupos
  da conta pelo nome; **Usar este grupo** grava o `GRUPO_JID` e recria só o adaptador. Sem grupo
  escolhido, o adaptador sobe, pareia e ignora as mensagens.
- **Senha do banco recusada:** se o banco foi criado com outra senha, o ligar para com essa
  explicação em vez de só dizer que o back-end não ficou pronto.
- **Ações longas** (ligar, desligar, backup, restaurar, atualizar, recriar o banco, verificar)
  mostram, na mesma janela, a etapa atual e o registro do Docker. No fim aparece o resultado e o
  botão `Voltar ao menu`; depois de ligar, também `Abrir sistema`. Durante uma operação, o painel
  não fecha.
- **Perguntas curtas** (como digitar `APAGAR` ou `RESTAURAR`, ou confirmar a atualização) e avisos
  aparecem em caixas sobre o painel; senhas e chaves ficam ocultas. Para restaurar, uma caixa pede
  a pasta do backup. Um erro mostra a mensagem e volta ao menu, sem fechar o painel.

### Atalho

Quando o sistema fica no ar (`up`, `atualizar`, `resetar-banco`), o launcher cria o atalho
`Doceterapia` na Área de Trabalho, com o ícone de `assets\doceterapia.ico`. Ele abre o painel pelo
`wscript.exe`, sem console. O botão `Criar atalho` (ou `doceterapia criar-atalho`) cria o mesmo
atalho a qualquer momento.

Executável único: avaliado e não adotado por enquanto. Um `.exe` sem assinatura digital dispara o
SmartScreen e alertas de antivírus, e o `ps2exe` seria uma dependência de terceiros. O `.vbs` mais o
atalho cobrem o mesmo uso sem esses problemas. Se um arquivo único for exigido, a opção indicada é
um pequeno programa em C# compilado com o `csc.exe` do .NET Framework do próprio Windows.

Qualquer subcomando aceita `-Simular`: mostra os comandos do Docker e as variáveis que
mudariam, com os valores mascarados, sem executar nem gravar nada.

Regras do launcher:

- **Nunca roda `docker compose down -v`.** O único volume que ele apaga é o do banco, no
  `resetar-banco`, depois do backup e da confirmação digitada. O volume do Redis e o da
  sessão do WhatsApp ficam.
- Um backup feito com outra versão pode não subir, porque o Flyway confere o checksum das
  migrações. O `info.txt` de cada backup guarda as tags da época.
- Se uma versão nova mudar a estrutura do banco, o `atualizar` para e aponta o
  `resetar-banco`. Ele nunca recria o banco sozinho.
- O `.env` fica em UTF-8 sem BOM e com fim de linha LF, com acesso só para o usuário atual.
- O Windows pode bloquear um `.cmd` baixado da internet: em Propriedades do arquivo, marque
  **Desbloquear**.

| Código de saída | Significado |
|---|---|
| 0 | Sucesso |
| 1 | Uso incorreto ou erro inesperado |
| 2 | Pré-requisito ausente, como o Docker fechado |
| 3 | `.env` ausente ou incompleto |
| 4 | Um serviço não ficou saudável em 5 minutos |
| 5 | Primeiro acesso não confirmado; a senha continua no `.env` |
| 6 | Cancelado pela pessoa |
| 7 | Falha de backup ou restauração |

Os testes do launcher rodam só na máquina local, não no CI, porque abrem janelas do Windows. Eles usam
Pester 3.4.0, que já vem no Windows PowerShell 5.1:

```bat
powershell -NoProfile -Command "Import-Module Pester -RequiredVersion 3.4.0; Invoke-Pester -Path tests -EnableExit"
```

Para testar o launcher contra o Docker sem tocar nos volumes de uma instalação, copie a
pasta para outro lugar e defina `COMPOSE_PROJECT_NAME` com outro nome: ele usa esse nome
para localizar os volumes, como o Compose. Defina também outro `FRONTEND_HOST_PORT`.

## Comandos

Equivalentes em Docker Compose, para Linux ou para quem não usa o launcher:

| Objetivo | Comando | No Windows |
|---|---|---|
| Subir a pilha | `docker compose up -d` | `doceterapia up` |
| Subir com o túnel (canal `cloud_api`) | `docker compose --profile tunnel up -d` | `doceterapia up` |
| Subir com o adaptador (canal `baileys`) | `docker compose --profile baileys up -d` | `doceterapia up` |
| Aplicar uma mudança do `.env` | `docker compose up -d <serviço>` | `doceterapia aplicar <serviço>` |
| Ver o estado | `docker compose ps` | |
| Ver o uso de memória | `docker stats --no-stream` | |
| Parar sem apagar dados | `docker compose down` | `doceterapia down` |
| Recriar só o banco | veja [Recriar o banco](#recriar-o-banco) | `doceterapia resetar-banco` |

## Configuração

```sh
cp .env.example .env   # depois preencha os segredos
```

O `.env` é ignorado pelo git. Já vem com as tags das imagens definidas nas
versões publicadas atualmente, então a pilha padrão executa como está; só os
segredos `replace-me` precisam ser preenchidos. Toda variável é obrigatória a
menos que seu comentário diga que tem um padrão; uma ausente interrompe o
`docker compose` com o nome da variável.

Exceções a essa regra:

- Opcionais com padrão seguro: `DISCOVER_GROUPS`, `ACCEPT_OWN_MESSAGES`,
  `COOKIE_SECURE`, `SWAGGER_ENABLED` e `DEMO_DATA` assumem `false` quando ausentes.
- Dados do primeiro usuário: `ADMIN_NOME`, `ADMIN_EMAIL` e `ADMIN_SENHA` podem ficar
  vazios ou ausentes, porque só são lidos enquanto a tabela de usuários está vazia.
  Com `ADMIN_NOME` em branco ou ausente, o nome do usuário é `Dona`.
- `CORS_ALLOWED_ORIGINS`: a linha precisa existir, mas o valor pode ser vazio,
  já que a aplicação web acessa a API pela mesma origem, em `/api`.

## Modos

### Executar a pilha publicada (padrão)

```sh
docker compose up
```

Baixa as imagens nas tags definidas no `.env` e inicia `banco-de-dados`,
`back-end`, `front-end`, `redis` e `orquestrador`. A aplicação web é publicada em
`http://localhost:3000` (substitua com `FRONTEND_HOST_PORT`). O banco de dados, o
back-end e o redis ficam na rede interna do Docker `interna` (sem alcance ao host
ou à internet); o orquestrador também está na `interna`, mas entra na ponte de
saída `saida` para suas chamadas externas (LLM, Meta Cloud API). Apenas o
front-end está na rede `publica`, voltada ao host, e publica uma porta. Sem o
perfil `baileys` nenhum adaptador do WhatsApp executa; com `CHANNEL=baileys` use
esse perfil. O canal `cloud_api` (o padrão no `.env.example`) precisa de uma rota
HTTPS pública para o `/webhook` do orquestrador, fornecida pelo perfil `tunnel`.

Cada serviço tem um limite de memória (`mem_limit`):

| Serviço | Limite |
|---|---|
| `banco-de-dados` | 768 MiB |
| `back-end` | 768 MiB (a imagem reserva 75% para o heap da JVM) |
| `front-end` | 128 MiB |
| `redis` | 128 MiB, com `maxmemory` de 96 MiB |
| `orquestrador` | 256 MiB |
| `ngrok` (perfil `tunnel`) | 64 MiB |
| `adaptador-baileys` (perfil `baileys`) | 256 MiB |

### Túnel HTTPS (canal Cloud API)

```sh
docker compose --profile tunnel up -d
```

Inicia um túnel `ngrok` para o webhook do orquestrador (`NGROK_UPSTREAM`, padrão
`orquestrador:8000`) no domínio fixo da conta (`NGROK_DOMAIN`), que não muda entre
reinícios. Requer `NGROK_AUTHTOKEN` e `NGROK_DOMAIN`. Nada além do `docker-compose.yml`
é necessário.

Registre o webhook na Meta Cloud API usando a rota de entrada do orquestrador:

```
https://<NGROK_DOMAIN>/webhook
```

Use `CLOUD_API_VERIFY_TOKEN` como o verify token que a Meta envia no handshake GET.
O túnel publica a porta inteira do `NGROK_UPSTREAM`, então essa porta não pode
servir rotas internas.

### WhatsApp via o adaptador Baileys

```sh
docker compose --profile baileys up
```

Defina `CHANNEL=baileys` no `.env` e, no modo de número único (a conta pareada é
também a remetente autorizada), `ACCEPT_OWN_MESSAGES=true`.

Adiciona `adaptador-baileys` à pilha. Ele mantém a sessão do WhatsApp no volume
nomeado `adaptador-baileys-session` (sobrevive ao `docker compose down`),
processa apenas mensagens do grupo em `GRUPO_JID` e encaminha os eventos de
entrada ao webhook do orquestrador (`WEBHOOK_URL`) pela rede interna.

Pareie o dispositivo na primeira vez lendo o QR nos logs do adaptador:

```sh
docker compose --profile baileys logs -f adaptador-baileys
```

Escaneie o QR exibido com o WhatsApp (Aparelhos conectados) no telefone do
assistente. A sessão então persiste no volume, então as inicializações
posteriores reconectam sem um novo QR.

Encontre o id do grupo para `GRUPO_JID` após o pareamento: defina
`DISCOVER_GROUPS=true` no `.env`, reinicie o adaptador, leia os ids e nomes
registrados nos logs e depois desative-o novamente:

```sh
docker compose --profile baileys up -d adaptador-baileys
docker compose --profile baileys logs adaptador-baileys | grep 'group discovery'
```

Copie o `jid` do grupo dedicado para `GRUPO_JID`, defina `DISCOVER_GROUPS` de
volta como `false` e execute `docker compose --profile baileys up -d` novamente.
O log lista nomes de grupos, então mantenha-o privado.

### Desenvolver um serviço localmente

Faça o build de um ou mais serviços a partir dos checkouts vizinhos
(`../back-end`, `../front-end`, `../banco-de-dados`,
`../assistente-whatsapp/orquestrador`,
`../assistente-whatsapp/adaptador-baileys`) em vez de baixá-los; os serviços que
você não nomear mantêm suas imagens publicadas:

```sh
docker compose -f docker-compose.yml -f compose.local.yml up --build back-end
```

O override também publica a porta do back-end para o Swagger UI
(`http://localhost:8080/swagger-ui/index.html`, substitua com `BACK_END_HOST_PORT`).
Ela está presa em `127.0.0.1` por padrão; defina `BACK_END_HOST_BIND=0.0.0.0`
para alcançá-la a partir de outros hosts (veja Expor as portas locais).
Para tornar essa porta publicada alcançável, ele também anexa o back-end à rede
`publica`; na pilha padrão o back-end fica somente na `interna`.

## Redes

- `interna`: interna do Docker (`internal: true`). Contém `banco-de-dados`,
  `back-end`, `redis` e os serviços do assistente (`orquestrador`,
  `adaptador-baileys`). Os serviços aqui não têm alcance ao host ou à internet
  e não podem publicar portas, então o banco de dados nunca é exposto.
- `publica`: ponte normal para o tráfego voltado ao host. Apenas o front-end
  está nela na pilha padrão (e o back-end quando o override local publica
  sua porta).
- `saida`: ponte somente de saída. Carrega o tráfego externo de internet de
  `orquestrador`, `ngrok` e `adaptador-baileys`; estes também ficam na `interna`
  para o tráfego dentro da pilha. Não publica porta.
- `front-end` está anexado a ambas: publica sua porta na `publica` e
  faz proxy de `/api` para o back-end pela `interna`.

### Expor as portas locais

A porta do back-end, publicada pelo override local, e a da UI de inspeção do
ngrok, publicada pelo perfil `tunnel`, estão presas em `127.0.0.1` por padrão,
então apenas a máquina que executa a pilha pode alcançá-las:

| Variável | Porta | O que expõe |
|---|---|---|
| `BACK_END_HOST_BIND` | `BACK_END_HOST_PORT` (8080) | API do back-end e Swagger UI; as rotas de negócio exigem sessão ou a credencial do orquestrador |
| `NGROK_WEB_BIND` | `NGROK_WEB_PORT` (4040) | UI de inspeção do ngrok; mostra corpos de requisição e assinaturas, sem autenticação |

Em um servidor provisionado, defina a variável como `0.0.0.0` no `.env` para
alcançar o painel de fora, e restrinja a porta com um firewall ou security group
(permita apenas o seu próprio endereço). A porta do front-end não é afetada: é a
aplicação web e é publicada em todas as interfaces.

## Parar

No Windows, use `doceterapia down`. Em outros ambientes:

```sh
docker compose down        # mantém os volumes nomeados (banco, Redis, sessão do WhatsApp)
```

Com o túnel ou o adaptador no ar, inclua o perfil (`--profile tunnel` ou
`--profile baileys`): sem ele, o `down` deixa esse container rodando, e as redes dele
continuam existindo. O `doceterapia down` já passa os dois perfis.

`docker compose down -v` **apaga tudo, sem volta**: além do banco, a fila do Redis e a
sessão do WhatsApp, que exige parear o dispositivo de novo. Para recomeçar só o banco, use
o procedimento abaixo.

## Recriar o banco

No Windows, `doceterapia resetar-banco` faz os passos abaixo, com backup antes.

O schema é criado pelas migrações Flyway do back-end na primeira subida de um banco
vazio. Recrie o banco quando:

- trocar para imagens de `banco-de-dados` e `back-end` com Flyway (troque as duas
  tags juntas: uma sem a outra deixa o banco sem schema ou com um schema que o Flyway
  recusa);
- a migração inicial for editada (o checksum deixa de bater);
- o valor de `DEMO_DATA` mudar.

Procedimento:

1. Se houver dados que importam, faça um backup antes.
2. `docker compose --profile tunnel --profile baileys down` (sem `-v`). Os dois perfis
   fazem parar também o túnel e o adaptador, que um `down` sem perfil deixa rodando.
3. `docker volume rm doceterapia_banco-de-dados-data`. Remove só o banco; o volume do
   Redis e o da sessão do WhatsApp ficam.
4. `docker compose up -d`, com o `--profile` do seu canal (`tunnel` ou `baileys`), e
   confira `Successfully applied` em `docker compose logs back-end`.

## Checklist de subida

No Windows, `doceterapia doctor`, `init` e `up` cobrem os passos 1 a 4 (o passo 3 só com o
token e o domínio do ngrok preenchidos), e `doceterapia down` e `up`, o passo 7.

1. `docker compose pull` com as tags do `.env`.
2. Banco novo (procedimento acima), com `DEMO_DATA=true` e `ADMIN_NOME`, `ADMIN_EMAIL` e
   `ADMIN_SENHA` fictícios.
3. `docker compose --profile tunnel up -d`; cronometre até todos ficarem `healthy` em
   `docker compose ps`.
4. Em `http://localhost:3000`, entre com o primeiro usuário e abra a Agenda com os dados
   de demonstração.
5. Confira o webhook pelo domínio fixo: `GET https://<NGROK_DOMAIN>/webhook?hub.mode=subscribe&hub.verify_token=<CLOUD_API_VERIFY_TOKEN>&hub.challenge=123`
   devolve `123`. Depois, envie uma mensagem de teste pela Cloud API.
6. Rode `docker stats --no-stream` três vezes durante o uso e anote o pico por serviço;
   revise o limite de quem passar de 90%.
7. `docker compose --profile tunnel down` e `docker compose --profile tunnel up -d` de
   novo: os dados continuam lá.
8. Canal alternativo: `CHANNEL=baileys`, `ACCEPT_OWN_MESSAGES=true` e
   `docker compose --profile baileys up -d`.

## Variáveis de ambiente

O `.env.example` lista cada variável agrupada por serviço, com valores de
exemplo. Grupos:

- Tags das imagens: `BANCO_DE_DADOS_TAG`, `BACK_END_TAG`, `FRONT_END_TAG`, `REDIS_TAG`,
  `ORQUESTRADOR_TAG`, `ADAPTADOR_BAILEYS_TAG` (fixadas nas versões publicadas
  atualmente, nunca `latest`; atualize para um build publicado mais novo definindo
  o novo `sha-<short>` ou semver). `ALPINE_TAG` não entra no Compose: é a imagem
  auxiliar que o launcher usa para empacotar o volume da sessão do WhatsApp.
- banco-de-dados: `MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`.
- back-end: `SPRING_PROFILES_ACTIVE`, `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`,
  `ORQUESTRADOR_TOKEN`, `CORS_ALLOWED_ORIGINS`, `ADMIN_NOME`, `ADMIN_EMAIL`, `ADMIN_SENHA`,
  `COOKIE_SECURE`, `SWAGGER_ENABLED`, `DEMO_DATA`.
- front-end: `API_UPSTREAM`, `API_UPSTREAM_HOST`, `FRONTEND_HOST_PORT`.
- redis: `REDIS_PASSWORD`.
- orquestrador: `CHANNEL`, `BENEFICIARIA_TELEFONE`, `CORE_BASE_URL`, `ORQUESTRADOR_TOKEN`,
  `ORQUESTRADOR_REDIS_URL`, `CONV_TTL_MIN`, `MAX_AJUSTES`, `RETRY_MAX_TENTATIVAS`,
  `RETRY_BASE_S`, `RETRY_CAP_S`, `TZ`, `ADAPTER_URL`, `ADAPTER_SECRET`,
  `WEBHOOK_SECRET`, `CLOUD_API_PHONE_ID`, `CLOUD_API_TOKEN`, `CLOUD_API_APP_SECRET`,
  `CLOUD_API_VERIFY_TOKEN`, `CLOUD_API_GRAPH_VERSION`, `LLM_PROVIDER`,
  `GEMINI_API_KEY`, `GEMINI_MODEL`.
- adaptador-baileys (perfil `baileys`): `GRUPO_JID`, `WEBHOOK_URL`,
  `BAILEYS_SESSION_DIR`, `BAILEYS_LOG_LEVEL`, `DISCOVER_GROUPS`, `ACCEPT_OWN_MESSAGES` (além de
  `ADAPTER_SECRET` e `WEBHOOK_SECRET`, compartilhadas com o orquestrador).
- ngrok (perfil `tunnel`): `NGROK_TAG`, `NGROK_AUTHTOKEN`, `NGROK_DOMAIN`,
  `NGROK_UPSTREAM`, `NGROK_WEB_PORT`, `NGROK_WEB_BIND`.
- Apenas no override local: `BACK_END_HOST_PORT`, `BACK_END_HOST_BIND`.

O Compose interpola o arquivo inteiro, então as variáveis obrigatórias dos perfis
`tunnel` e `baileys` precisam existir mesmo sem o perfil ativo; o exemplo já traz
todas com valor.

Variáveis com regra própria e quem as recebe:

| Variável | Serviço | Padrão | Para que serve |
|---|---|---|---|
| `ORQUESTRADOR_TOKEN` | `back-end`, `orquestrador` | obrigatória | Credencial de serviço do orquestrador nas rotas do back-end |
| `CORS_ALLOWED_ORIGINS` | `back-end` | a linha é obrigatória; pode ser vazia | Origens cruzadas permitidas, separadas por vírgula |
| `ADMIN_NOME`, `ADMIN_EMAIL`, `ADMIN_SENHA` | `back-end` | vazias | Primeiro usuário, criado só com a tabela de usuários vazia; nome em branco gera `Dona` (3 a 50 caracteres), senha de 6 a 20 caracteres |
| `COOKIE_SECURE` | `back-end` | `false` | Cookie de sessão só por HTTPS |
| `SWAGGER_ENABLED` | `back-end` | `false` | Swagger UI e documentação da API no perfil `prod` |
| `DEMO_DATA` | `back-end` | `false` | Dados fictícios de demonstração num banco novo; trocar depois exige recriar o banco |
| `ACCEPT_OWN_MESSAGES` | `adaptador-baileys` | `false` | Modo de número único: processa as mensagens da própria conta pareada |
| `NGROK_DOMAIN` | `ngrok` | obrigatória | Domínio fixo da conta ngrok, sem o esquema |
| `API_UPSTREAM_HOST` | `front-end` | obrigatória | Back-end como `host:porta`, para o `upstream` do nginx |
