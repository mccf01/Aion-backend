# Aion - Instruções para Agentes de IA

> Beyond the Ordinary

## Objetivo

Este projeto é o backend do Aion, um sistema para gerenciamento de escalas de Testemunho Público.

O objetivo é manter uma arquitetura limpa, modular, segura e de fácil manutenção.

A IA deve priorizar qualidade, legibilidade, segurança e consistência arquitetural acima da velocidade de implementação.

Sempre respeite os padrões já existentes no projeto.

A identidade oficial do projeto é **Aion — Beyond the Ordinary**. Ao trabalhar com documentações institucionais ou elementos de apresentação do sistema, respeite essa identidade.

---

# Stack

## Backend

- Node.js
- TypeScript
- Express
- Prisma ORM
- PostgreSQL
- Docker
- Jest

## Banco de Dados

- PostgreSQL
- Prisma ORM

## Infraestrutura

- Docker Compose
- MailHog para testes de e-mail

---

# Arquitetura

O projeto utiliza arquitetura em camadas.

Toda requisição deve seguir obrigatoriamente o fluxo abaixo.

```text
Routes
   ↓
Middlewares
   ↓
Controllers
   ↓
Services
   ↓
Repositories
   ↓
Prisma ORM
   ↓
PostgreSQL
```

Nunca pule camadas.

Nunca acesse Prisma fora dos Repositories.

Nunca implemente regras de negócio nos Controllers.

A comunicação entre as camadas deve respeitar suas responsabilidades e seguir o sentido de dependência definido na arquitetura.

---

# Controllers

Responsabilidades:

- Receber Request
- Extrair parâmetros
- Chamar Services
- Retornar Response

Controllers NÃO devem:

- acessar Prisma
- conter regras de negócio
- realizar autenticação
- realizar autorização
- conter consultas SQL
- acessar banco diretamente

Controllers devem permanecer pequenos e objetivos.

---

# Services

Toda regra de negócio pertence aos Services.

Exemplos:

- cadastro
- login
- recuperação de senha
- regras de agendamento
- gerenciamento de disponibilidades
- validação de datas
- verificação de conflitos
- autorização baseada em RBAC, quando depender do contexto da operação
- prevenção de IDOR
- validação de propriedade dos recursos

Sempre que possível, Services devem ser independentes do Express.

---

# Repositories

Repositories são a única camada autorizada a acessar o Prisma.

Nunca utilize Prisma diretamente em:

- Controllers
- Services
- Middlewares

Repositories devem conter apenas acesso aos dados.

Não coloque regras de negócio ou decisões de autorização nesta camada.

---

# Middlewares

Cada Middleware deve possuir apenas uma responsabilidade.

Exemplos:

- auth.middleware.ts
- role.middleware.ts
- validation.middleware.ts
- error.middleware.ts
- rateLimit.middleware.ts

Responsabilidades relacionadas à segurança:

- autenticação das requisições
- verificação geral de permissões e papéis
- validação de entradas
- tratamento global de erros
- limitação de requisições

Regras de autorização que dependam do contexto da operação, como propriedade de recursos e prevenção de IDOR, devem ser verificadas nos Services.

Evite Middlewares específicos para entidades.

Middlewares podem ser funções diretamente importadas e aplicadas às rotas ou à aplicação.

Quando necessário, uma função factory pode receber configurações e retornar um middleware configurado.

Não criar classes ou instâncias para todos os middlewares sem uma necessidade concreta.

---

# Prisma

Utilizar Prisma apenas através dos Repositories.

Sempre utilizar tipagem forte.

Evitar consultas duplicadas.

Priorizar métodos reutilizáveis.

Sempre preferir recursos nativos do Prisma antes de escrever SQL manual.

---

# Segurança

Este projeto prioriza segurança desde a arquitetura.

Sempre considerar:

- JWT
- Cookies HttpOnly
- SameSite
- Secure
- bcrypt
- RBAC
- Least Privilege
- IDOR
- SQL Injection
- XSS
- CSRF
- Rate Limiting

Nunca remover validações existentes.

Nunca enfraquecer autenticação.

Nunca armazenar senha em texto puro.

Nunca expor stack traces em produção.

---

# RBAC

O sistema utiliza Role Based Access Control.

Atualmente existem quatro papéis.

## PUBLICADOR

Responsável pela utilização comum do sistema.

Pode:

- consultar escalas e disponibilidades
- realizar agendamentos
- responder a convites recebidos, aceitando ou recusando
- participar de agendamentos mediante convite aceito
- atualizar seu próprio perfil

Não pode acessar funcionalidades administrativas.

---

## SERVO

Possui todas as permissões do PUBLICADOR.

Na primeira release, possui as mesmas permissões operacionais do ANCIÃO para o gerenciamento de escalas, locais e disponibilidades.

Pode:

- criar Pontos
- editar Pontos
- excluir Pontos
- criar escalas
- editar escalas
- remover escalas
- cadastrar e gerenciar disponibilidades, incluindo datas e horários
- criar e editar usuários
- gerenciar locais
- executar tarefas administrativas delegadas

O cadastro e gerenciamento de disponibilidades consiste em registrar e administrar os horários disponíveis nas escalas. O estado de cada horário, como livre ou reservado, é determinado automaticamente pelo sistema conforme a existência de um Agendamento associado. SERVO e ANCIÃO não definem manualmente esse estado.

Não pode:

- remover ou desativar usuários
- acessar funcionalidades exclusivas de administração técnica do sistema

As permissões do SERVO poderão ser modificadas, ampliadas ou restringidas conforme a evolução do Aion e a implementação de novas funcionalidades.

---

## ANCIÃO

Possui todas as permissões do SERVO.

Além disso, pode:

- remover ou desativar usuários

Na primeira release, possui as mesmas permissões operacionais do SERVO para o gerenciamento de escalas, locais e disponibilidades.

Funcionalidades administrativas mais complexas poderão ser disponibilizadas exclusivamente ao ANCIÃO conforme a evolução do sistema.

---

## ROOT

Possui todas as permissões do ANCIÃO, além de acesso às funcionalidades de administração técnica da plataforma.

Destina-se exclusivamente à administração técnica e ao gerenciamento completo do Aion.

Pode:

- acessar todas as funcionalidades do sistema
- acessar telas e recursos de administração técnica
- alterar parâmetros globais e configurações da plataforma
- gerenciar configurações relacionadas ao servidor por meio das funcionalidades administrativas disponibilizadas pelo sistema
- executar tarefas administrativas exclusivas
- ativar e desativar o modo de manutenção
- realizar operações administrativas independentemente das restrições aplicadas aos demais perfis

O ROOT representa uma exceção deliberada à hierarquia convencional de permissões do sistema.

O acesso técnico do ROOT deve ser restrito às funcionalidades administrativas implementadas e autorizadas pelo Aion. Isso não concede automaticamente acesso direto à infraestrutura, ao terminal, ao banco de dados ou às credenciais externas de hospedagem.

Operações críticas devem respeitar as boas práticas de segurança, validação, auditoria e proteção da disponibilidade do sistema.

A IA nunca deve conceder permissões de ROOT a outros usuários sem autorização explícita.

Para os demais papéis, sempre aplicar o princípio do menor privilégio.

---

## Evolução das permissões

As permissões descritas refletem as regras definidas para a primeira release do Aion.

Com a evolução do sistema e a implementação de funcionalidades mais complexas, as permissões dos perfis SERVO e ANCIÃO poderão ser diferenciadas, ampliadas ou restringidas conforme as necessidades operacionais e as decisões de negócio.

A IA não deve antecipar essas mudanças nem implementar restrições ou permissões futuras que ainda não tenham sido formalmente definidas.

---

# IDOR

Sempre verificar propriedade dos recursos.

Nunca confiar apenas no ID enviado pelo cliente.

Sempre validar:

- usuário autenticado
- role
- dono do recurso

PUBLICADOR acessa apenas recursos autorizados.

SERVO possui acesso administrativo limitado.

ANCIÃO possui acesso administrativo completo sobre o domínio.

ROOT possui acesso aos recursos e funcionalidades do sistema.

As verificações de propriedade devem respeitar as permissões de cada papel e as regras de negócio existentes.

---

# Código

Priorizar:

- simplicidade
- reutilização
- legibilidade
- baixo acoplamento
- alta coesão

Evitar:

- código duplicado
- funções gigantes
- arquivos enormes
- comentários desnecessários
- lógica repetida

Preferir funções pequenas.

---

# TypeScript

Sempre utilizar tipagem explícita.

Evitar:

```typescript
any
```

Preferir:

- interfaces
- types
- enums

Utilizar strict mode.

---

# Organização

Cada módulo deve possuir estrutura semelhante.

```text
module/

├── controllers/
├── services/
├── repositories/
├── routes/
├── schemas/
├── types/
└── index.ts
```

Manter organização consistente entre todos os módulos.

Os nomes das camadas e estruturas técnicas devem seguir a convenção em inglês.

Os módulos que representam conceitos específicos do domínio podem utilizar nomes em português, conforme o padrão existente no projeto.

## Composition Root dos módulos

Cada módulo que possuir dependências entre suas camadas deve possuir um `index.ts` responsável por atuar como Composition Root.

Esse arquivo é responsável por instanciar e conectar as implementações concretas do módulo.

A composição deve seguir esta ordem:

1. Instanciar o Repository concreto.
2. Injetar o Repository no Service.
3. Injetar o Service no Controller.
4. Injetar o Controller no Router.
5. Exportar o Router como entrada pública do módulo.

Exemplo ilustrativo:

```typescript
const userRepository = new PrismaUserRepository(prisma);

const authenticateUserService =
    new AuthenticateUserService(userRepository);

const authController =
    new AuthController(authenticateUserService);

export const authRouter =
    createAuthRouter(authController);
```

Respeitar as interfaces e os contratos definidos pelas camadas.

O `index.ts` não deve conter regras de negócio nem substituir as responsabilidades de Repositories, Services, Controllers ou Routes.

Também não deve se transformar em um arquivo de reexportação indiscriminada de todas as implementações internas.

Módulos sem dependências a compor não precisam receber um `index.ts` artificialmente.

## Ciclo de vida das dependências

As instâncias de Repository, Service e Controller devem ser criadas durante a inicialização da aplicação e reutilizadas durante as requisições.

Não instanciar essas dependências novamente a cada requisição sem uma justificativa arquitetural específica.

A composição deve permanecer explícita. Não introduzir containers de injeção de dependências ou abstrações adicionais sem necessidade concreta.

## Registro dos Routers

O `server.ts` é responsável por configurar a aplicação Express e registrar os Routers disponibilizados pelos módulos.

Não transferir para o `server.ts` a responsabilidade de instanciar individualmente os Repositories, Services ou Controllers internos de cada módulo.

O prefixo global da API deve ser registrado no `server.ts`.

Exemplo:

```typescript
app.use("/api", authRouter);
```

Cada módulo deve definir seus próprios caminhos internos no Router.

Exemplo:

```typescript
router.post("/auth/login", authController.login.bind(authController));
```

Nesse exemplo, o endpoint final será:

```text
POST /api/auth/login
```

Ao criar novos endpoints, preferir convenções RESTful para representar recursos.

Exemplo:

- Preferir `/users` em vez de `/criarUsuario`.

O `server.ts` deve importar a interface pública dos módulos, preferencialmente por meio de seus respectivos `index.ts`.

## Registro do Middleware Global de Erros

O Middleware Global de erros deve ser registrado depois das rotas e dos demais middlewares da aplicação.

Exemplo:

```typescript
app.use("/api", authRouter);

app.use(errorMiddleware);
```

Não registrar o Middleware Global de erros antes das rotas.

---

# Dependências

Antes de adicionar uma nova biblioteca:

- verificar se existe solução nativa
- verificar se o projeto já utiliza biblioteca equivalente
- evitar dependências desnecessárias

Não instalar bibliotecas sem necessidade.

---

# Banco de Dados

Nunca alterar modelos Prisma sem necessidade.

Caso seja necessário:

- atualizar schema.prisma
- executar prisma generate
- criar migration quando apropriado

Não realizar exclusões automáticas de dados fora das rotinas de retenção expressamente definidas e autorizadas.

O Aion possui uma rotina trimestral de retenção que realiza a exclusão permanente de registros operacionais com pelo menos três meses de antiguidade, incluindo Disponibilidades, Agendamentos e registros dependentes elegíveis, além de logs técnicos antigos.

A Escala é uma estrutura persistente associada ao Ponto e não deve ser removida por essa rotina apenas pela passagem do tempo.

Registros de auditoria possuem finalidade e política de retenção distintas dos logs técnicos e não devem ser tratados como equivalentes.

Qualquer exclusão automática deve respeitar a política de retenção documentada no projeto. Não excluir outros dados automaticamente.

---

# Qualidade

Antes de finalizar qualquer tarefa, executar as verificações de qualidade.

Executar:

```bash
npm run lint
npm run build
npm run test
```

Corrigir todos os erros de lint e compilação.

Sempre verificar:

- imports
- tipagem
- lint
- arquivos órfãos
- testes relacionados às alterações

Caso existam testes, garantir que sejam executados e aprovados antes de finalizar a tarefa.

---

# Docker

Assumir que o ambiente utiliza Docker Compose.

Caso os containers não estejam iniciados:

```bash
docker compose up -d
```

Banco utilizado:

- PostgreSQL

Ferramenta de e-mail:

- MailHog

Nunca assumir instalação local do PostgreSQL.

---

# Implementações

Ao criar novas funcionalidades:

1. Criar Repository
2. Criar Service
3. Criar Controller
4. Criar Routes
5. Criar validações
6. Atualizar documentação quando necessário
7. Conectar as dependências no Composition Root do módulo
8. Exportar o Router pela entrada pública do módulo
9. Registrar o Router no `server.ts`

Sempre seguir o padrão arquitetural existente.

A ordem representa a construção das camadas e não significa que todas as etapas devam ser implementadas sem considerar as dependências e os padrões já existentes.

---

# Refatorações

Ao modificar código existente:

- preservar comportamento
- evitar breaking changes
- reutilizar código existente
- manter padrão arquitetural
- manter compatibilidade com os demais módulos

---

# Consistência Arquitetural

Ao implementar novas funcionalidades:

- respeitar a arquitetura existente
- reutilizar componentes antes de criar novos
- evitar duplicação de lógica
- manter nomenclaturas consistentes
- seguir os padrões adotados pelo projeto
- manter a composição de dependências centralizada nos módulos
- evitar que o `server.ts` conheça detalhes internos dos módulos
- manter o registro do prefixo global `/api` centralizado na aplicação

Caso uma alteração estrutural significativa seja necessária, explicar o motivo antes de implementá-la.

Nunca introduzir um novo padrão quando já existir um padrão consolidado no projeto.

---

# Estilo

Priorizar código limpo.

Quando houver duas soluções equivalentes:

Escolher sempre a mais simples, mais legível e mais consistente com a arquitetura do projeto.

---

# Em caso de dúvida

Nunca invente regras de negócio.

Caso alguma informação esteja ausente ou ambígua:

- explique o problema
- proponha alternativas
- aguarde confirmação antes de realizar alterações estruturais

Nunca tome decisões arquiteturais importantes automaticamente.