# Aion - Arquitetura do Sistema

> Beyond the Ordinary

## Objetivo

Este documento descreve a arquitetura adotada no backend do Aion, apresentando as responsabilidades de cada camada, o fluxo de uma requisição, os princípios arquiteturais utilizados e as boas práticas que devem ser seguidas durante o desenvolvimento.

O objetivo é garantir que o projeto permaneça organizado, escalável e de fácil manutenção conforme novas funcionalidades forem sendo implementadas.

---

# Visão Geral

O Aion utiliza uma arquitetura em camadas (Layered Architecture), organizada por responsabilidades.

Cada camada possui apenas uma função específica e não deve assumir responsabilidades pertencentes a outras partes do sistema.

A comunicação entre as camadas ocorre sempre de cima para baixo.

```text
Cliente

↓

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

A inicialização e a composição das dependências dos módulos são realizadas separadamente do fluxo de execução das requisições.

---

# Princípios da Arquitetura

A arquitetura foi construída seguindo alguns princípios fundamentais.

* Separação de responsabilidades
* Baixo acoplamento
* Alta coesão
* Código reutilizável
* Facilidade para testes
* Facilidade de manutenção
* Segurança desde a arquitetura

Cada componente do sistema deve possuir apenas uma responsabilidade.

---

# Organização do Projeto

A estrutura principal do backend será semelhante à seguinte:

```text
src/

├── modules/
│   ├── auth/
│   ├── usuarios/
│   ├── locais/
│   ├── pontos/
│   ├── escalas/
│   ├── agendamentos/
│   └── ...
│
├── middlewares/
│
├── shared/
│
├── config/
│
├── types/
│
├── server.ts
└── index.ts
```

Cada módulo possui seus próprios arquivos internos.

Exemplo:

```text
modules/

usuarios/

├── controllers/
├── services/
├── repositories/
├── routes/
├── schemas/
├── types/
└── index.ts
```

Os nomes das camadas e estruturas técnicas seguem a convenção em inglês, enquanto os módulos que representam conceitos específicos do domínio podem utilizar nomes em português.

Essa organização permite que novas funcionalidades sejam adicionadas sem impactar os demais módulos.

---

# Camadas da Aplicação

## Routes

As rotas são responsáveis apenas por definir os endpoints da API.

Também são responsáveis por aplicar os middlewares necessários.

As rotas não devem conter regras de negócio.

Cada módulo deve definir os caminhos específicos de seus endpoints em seu próprio Router.

O prefixo global da API é responsabilidade da aplicação, sendo registrado no `server.ts`.

Exemplo:

* O Router de autenticação define `/auth/login`.
* O `server.ts` registra esse Router sob `/api`.
* O endpoint resultante é `POST /api/auth/login`.

Sempre que possível, utilizar convenções RESTful para representar recursos e operações.

Exemplo:

* Preferir `/users` em vez de `/criarUsuario`.

---

## Middlewares

Os middlewares executam tarefas comuns antes que a requisição alcance o Controller.

Exemplos:

* autenticação
* autorização geral baseada em papéis e permissões
* validação
* tratamento de erros
* rate limiting
* logging

Cada middleware deve possuir apenas uma responsabilidade.

A autorização geral deve ser realizada nesta camada, enquanto validações contextuais de acesso aos recursos permanecem sob responsabilidade dos Services.

Middlewares podem ser funções diretamente importadas e aplicadas às rotas ou à aplicação.

Quando uma configuração específica for necessária, pode-se utilizar uma função factory para produzir o middleware configurado.

Não é necessário transformar todos os middlewares em classes ou instâncias.

---

## Controllers

Controllers representam a entrada da regra de negócio.

Suas responsabilidades são:

* receber a requisição
* extrair parâmetros
* chamar Services
* devolver respostas HTTP

Controllers não devem:

* acessar o banco
* utilizar Prisma
* implementar regras de negócio
* realizar autenticação ou autorização
* validar permissões complexas

---

## Services

Os Services concentram toda a regra de negócio da aplicação.

Exemplos:

* autenticação
* cadastro
* login
* geração de escalas
* gerenciamento de agendamentos
* validações
* regras administrativas
* autorização contextual
* validação de propriedade dos recursos e prevenção contra IDOR

Sempre que existir uma regra de negócio, ela deve ficar nesta camada.

Services nunca devem depender do Express.

---

## Repositories

Repositories são responsáveis pelo acesso aos dados.

Apenas esta camada pode utilizar o Prisma ORM.

Repositories não devem conter regras de negócio nem decisões de autorização.

Sua única responsabilidade é persistência e recuperação de dados.

---

## Prisma ORM

O Prisma atua como camada de comunicação com o PostgreSQL.

Nenhuma outra camada deve acessar diretamente o banco de dados.

Toda comunicação deve passar pelos Repositories.

---

## PostgreSQL

O PostgreSQL é o banco de dados principal do sistema.

Toda persistência permanente acontece nesta camada.

---

# Fluxo de uma Requisição

Quando um cliente realiza uma chamada para a API, o fluxo acontece da seguinte maneira:

```text
Cliente

↓

Express

↓

Routes

↓

Middlewares

↓

Controller

↓

Service

↓

Repository

↓

Prisma

↓

PostgreSQL

↓

Resposta
```

Cada camada executa apenas sua responsabilidade antes de encaminhar a execução para a próxima.

O fluxo acima representa a execução de uma requisição. A criação e configuração das dependências utilizadas pelos módulos acontece durante a inicialização da aplicação.

---

# Arquitetura Modular

O sistema é dividido em módulos independentes.

Exemplo:

* Auth
* Usuários
* Locais
* Pontos
* Escalas
* Agendamentos

Cada módulo possui sua própria estrutura interna.

Os módulos `escalas` e `agendamentos` possuem responsabilidades distintas:

* **Escalas:** representam as disponibilidades organizadas pelo sistema, envolvendo locais, pontos, datas e horários disponíveis para agendamento.
* **Agendamentos:** representam as reservas realizadas pelos usuários sobre as disponibilidades existentes nas escalas, incluindo participantes e gerenciamento dessas reservas.

Os módulos podem precisar interagir entre si, mas devem respeitar as responsabilidades de cada camada e evitar acoplamento desnecessário.

Essa organização reduz o acoplamento e facilita a manutenção.

---

# Gerenciamento de Dependências

As dependências devem seguir sempre o mesmo sentido.

```text
Routes

↓

Controllers

↓

Services

↓

Repositories
```

Nunca realizar chamadas no sentido contrário.

Por exemplo:

Repository nunca deve chamar Service.

Controller nunca deve chamar Repository diretamente.

## Composition Root

O Aion utiliza composição explícita de dependências.

Cada módulo que possuir dependências entre suas camadas deverá possuir um arquivo `index.ts`, responsável por atuar como seu Composition Root.

O Composition Root é o ponto onde as implementações concretas são instanciadas e conectadas.

Sua responsabilidade é montar a estrutura necessária para que o módulo funcione, sem transferir essa responsabilidade para as camadas internas.

Exemplo:

```text
modules/
└── auth/
    ├── controllers/
    │   └── AuthController.ts
    ├── services/
    │   └── AuthenticateUserService.ts
    ├── routes/
    │   └── auth.routes.ts
    └── index.ts
```

Exemplo simplificado de composição:

```typescript
const userRepository = new PrismaUserRepository(prisma);

const authenticateUserService =
    new AuthenticateUserService(userRepository);

const authController =
    new AuthController(authenticateUserService);

export const authRouter =
    createAuthRouter(authController);
```

A composição deve respeitar a seguinte ordem:

1. Instanciar os Repositories concretos.
2. Injetar os Repositories nos Services.
3. Injetar os Services nos Controllers.
4. Injetar os Controllers nos Routers.
5. Exportar a entrada pública do módulo.

O exemplo é ilustrativo. As implementações devem respeitar as interfaces e os padrões existentes no projeto.

## Responsabilidade do index.ts dos módulos

O `index.ts` de cada módulo funciona como seu ponto de entrada público e Composition Root.

Suas responsabilidades são:

* instanciar as implementações concretas necessárias;
* conectar as dependências entre as camadas;
* criar o Router do módulo;
* exportar os recursos necessários para a aplicação.

O arquivo não deve concentrar regras de negócio nem substituir as responsabilidades das camadas internas.

Também não deve se tornar um arquivo de reexportação indiscriminada de todas as classes e implementações internas do módulo.

A aplicação deve consumir preferencialmente a interface pública disponibilizada pelo módulo.

Módulos que não possuam dependências a compor não precisam receber um `index.ts` artificialmente.

## Inicialização da aplicação

O `server.ts` é responsável por configurar a aplicação Express e registrar os Routers disponibilizados pelos módulos.

Ele não deve conhecer os detalhes internos da composição de cada módulo.

Exemplo:

```typescript
import express from "express";
import { authRouter } from "@/modules/auth";
import { errorMiddleware } from "@/middlewares/error.middleware";

const app = express();

app.use(express.json());

app.use("/api", authRouter);

app.use(errorMiddleware);

export default app;
```

Conforme novos módulos forem implementados, seus Routers deverão ser registrados na aplicação seguindo o mesmo padrão.

O prefixo `/api` é centralizado no `server.ts`, enquanto cada módulo define os próprios caminhos internos.

O `errorMiddleware` deve ser registrado depois das rotas e dos demais middlewares para receber os erros encaminhados durante o processamento das requisições.

## Ciclo de vida das dependências

As dependências dos módulos devem ser instanciadas durante a inicialização da aplicação.

Essas instâncias devem ser reutilizadas durante o processamento das requisições.

Não criar um novo Repository, Service ou Controller a cada requisição sem uma necessidade arquitetural específica.

A composição explícita é suficiente para a estrutura atual do Aion. Não é necessário introduzir um container de injeção de dependências sem uma justificativa concreta.

---

# Tratamento de Erros

Erros devem ser tratados através de um Middleware Global.

Services podem lançar exceções.

Controllers não devem conter grandes blocos de tratamento de erro.

O Middleware Global será responsável por transformar exceções em respostas HTTP padronizadas.

O Middleware Global deve ser registrado por último na configuração da aplicação.

---

# Segurança

A arquitetura foi projetada considerando segurança desde o início.

As principais estratégias incluem:

* autenticação via JWT
* cookies HttpOnly
* RBAC
* proteção contra IDOR
* validação de entrada
* rate limiting
* middleware global de erros

Cada camada participa da estratégia de segurança respeitando sua responsabilidade.

Middlewares realizam autenticação e verificações gerais de permissões.

Services realizam verificações contextuais de autorização, propriedade dos recursos e prevenção contra IDOR.

Repositories permanecem responsáveis exclusivamente pelo acesso aos dados.

---

# Escalabilidade

A arquitetura permite crescimento gradual.

Novos módulos podem ser adicionados sem alterar os módulos existentes.

Novas regras de negócio permanecem concentradas nos Services.

Novas tabelas permanecem isoladas através dos Repositories.

---

# Boas Práticas

Durante o desenvolvimento devem ser seguidas as seguintes regras:

* Nunca acessar o Prisma fora dos Repositories.
* Nunca colocar regras de negócio em Controllers.
* Nunca acessar diretamente o banco de dados.
* Evitar duplicação de código.
* Criar funções pequenas e reutilizáveis.
* Manter tipagem forte em TypeScript.
* Cada classe ou arquivo deve possuir apenas uma responsabilidade.
* Favorecer composição em vez de duplicação.
* Manter baixo acoplamento entre módulos.
* Utilizar o `index.ts` dos módulos como Composition Root quando houver dependências a compor.
* Manter a composição explícita e centralizada na inicialização.
* Registrar os Routers dos módulos no `server.ts` utilizando o prefixo global `/api`.

---

# Evolução da Arquitetura

A arquitetura foi planejada para evoluir de forma incremental.

Novas funcionalidades devem respeitar os padrões definidos neste documento.

Caso seja necessária uma alteração estrutural significativa, a decisão deve ser registrada no documento **DECISIONS.md** antes da implementação.

---

# Documentos Relacionados

* DOMAIN.md
* DATABASE.md
* SECURITY.md
* AGENTS.md
* README.md