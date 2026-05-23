# Projeto Zelo: Cuidado Preventivo e Longitudinal para Pets

> **Challenge FIAP 2026 - Primeiro Semestre**
> **Parceiro de Negócio:** Clyvo-vet
> **Disciplina:** DevOps Tools & Cloud Computing

---

## Índice

1. [Descrição do Projeto](#1-descrição-do-projeto)
2. [Benefícios para o Negócio](#2-benefícios-para-o-negócio)
3. [Desenho Macro da Arquitetura na Nuvem](#3-desenho-macro-da-arquitetura-na-nuvem)
4. [Rotas da API (Endpoints do CRUD)](#4-rotas-da-api-endpoints-do-crud)
5. [Como Instalar e Executar a Solução (How to)](#5-como-instalar-e-executar-a-solução-how-to)
6. [Arquivos de Configuração de DevOps](#6-arquivos-de-configuração-de-devops)
7. [Script do Azure CLI](#7-script-do-azure-cli)

---

## 1. Descrição do Projeto

O **Projeto Zelo** é uma plataforma de HealthTech desenvolvida para revolucionar a forma como a saúde dos animais de estimação é gerenciada, atacando diretamente a dor de descontinuidade do cuidado identificada pela **Clyvo-vet**.

A plataforma funciona como um ecossistema integrado que conecta tutores de pets, clínicas veterinárias e hospitais. Através de um aplicativo mobile para o tutor e um portal web para as clínicas, o Zelo centraliza todo o histórico de saúde do animal (prontuários, exames, vacinas, alergias e receitas).

O grande diferencial do Zelo é o seu motor de **cuidado preventivo**: a plataforma utiliza inteligência artificial para analisar os dados clínicos e o comportamento do pet, gerando alertas proativos para tutores e veterinários. Isso transforma a medicina veterinária de reativa (tratar a doença quando ela aparece) em preventiva (manter o animal saudável de forma contínua).

---

## 2. Benefícios para o Negócio

| Benefício | Descrição | Impacto no Negócio |
|:---|:---|:---|
| **Fidelização de Clientes** | O acompanhamento contínuo cria um vínculo forte entre o tutor e a clínica | Aumento do LTV (Lifetime Value) do cliente |
| **Redução do Churn** | Alertas preventivos garantem que o tutor retorne à clínica para consultas de rotina | Receita recorrente mais estável para as clínicas |
| **Eficiência Operacional** | Prontuários centralizados e integrados reduzem o tempo de atendimento e erros médicos | Otimização do tempo dos veterinários em até 25% |
| **Decisões Baseadas em Dados** | Relatórios consolidados sobre a saúde da população pet atendida | Capacidade de oferecer planos de saúde pet mais personalizados |

---

## 3. Desenho Macro da Arquitetura na Nuvem

```
                          [ PORTAL WEB / APP MOBILE ]
                                       |
                                       | HTTP (Porta 8080)
                                       v
+------------------------------------------------------------------+
|                    MICROSOFT AZURE (EAST US)                      |
|                                                                  |
|  +------------------------------------------------------------+  |
|  |              GRUPO DE RECURSOS (rg-zelo-dev)               |  |
|  |                                                            |  |
|  |  +------------------------------------------------------+  |  |
|  |  |           MAQUINA VIRTUAL LINUX (vm-zelo-app)         |  |  |
|  |  |                Ubuntu 24.04 - Standard_B2s            |  |  |
|  |  |                                                      |  |  |
|  |  |  +---------------------+   +----------------------+  |  |  |
|  |  |  |  CONTAINER api-zelo |   | CONTAINER h2-zelo    |  |  |  |
|  |  |  |  Porta 8080         |-->| Portas 9092 / 8082   |  |  |  |
|  |  |  |  USER: userapp      |   | oscarfonts/h2        |  |  |  |
|  |  |  |  (sem root)         |   |                      |  |  |  |
|  |  |  +---------------------+   +----------+-----------+  |  |  |
|  |  |                                        |              |  |  |
|  |  |                              (Volume Nomeado)         |  |  |
|  |  |                                        v              |  |  |
|  |  |                            +--------------------+     |  |  |
|  |  |                            |   h2-zelo-data     |     |  |  |
|  |  |                            |   (Persistencia)   |     |  |  |
|  |  |                            +--------------------+     |  |  |
|  |  +------------------------------------------------------+  |  |
|  +------------------------------------------------------------+  |
+------------------------------------------------------------------+
```

**Componentes:**
- **VM Linux (Ubuntu 24.04):** Servidor provisionado via Azure CLI com Docker instalado
- **Container api-zelo:** API Java Spring Boot rodando com usuario `userapp` (sem privilegios root)
- **Container h2-zelo:** Banco de dados H2 conteinerizado (imagem `oscarfonts/h2`)
- **Volume Nomeado (h2-zelo-data):** Garante persistencia dos dados mesmo apos restart dos containers
- **Rede Docker (zelo-network):** Comunicacao segura entre os containers

---

## 4. Rotas da API (Endpoints do CRUD)

### Autenticacao

| Metodo | Rota | Descricao |
|--------|------|-----------|
| `POST` | `/auth/login` | Realiza login e retorna o token JWT |

### Entidade: Tutor

| Metodo | Rota | Descricao |
|--------|------|-----------|
| `GET` | `/tutores` | Lista todos os tutores cadastrados |
| `GET` | `/tutores/{id}` | Busca um tutor especifico pelo ID |
| `POST` | `/tutores` | Cadastra um novo tutor |
| `PUT` | `/tutores/{id}` | Atualiza os dados de um tutor existente |
| `DELETE` | `/tutores/{id}` | Remove um tutor do sistema |

### Entidade: Pet

| Metodo | Rota | Descricao |
|--------|------|-----------|
| `GET` | `/pets` | Lista todos os pets cadastrados |
| `GET` | `/pets/{id}` | Busca um pet especifico pelo ID |
| `POST` | `/pets` | Cadastra um novo pet |
| `PUT` | `/pets/{id}` | Atualiza os dados de um pet existente |
| `DELETE` | `/pets/{id}` | Remove um pet do sistema |

> **Swagger UI disponivel em:** `http://<IP_DA_VM>:8080/swagger-ui.html`

---

## 5. Como Instalar e Executar a Solucao (How to)

### Pre-requisitos
- Docker e Docker Compose instalados
- Git instalado

### Passo a Passo

**1. Clonar o Repositorio:**
```bash
git clone https://github.com/Hebertlps/zelo-java-api.git
cd zelo-java-api
```

**2. Iniciar a Aplicacao com Docker Compose:**
```bash
docker compose up -d --build
```

**3. Verificar se os Containers estao Rodando:**
```bash
docker compose ps
```

**4. Verificar os Volumes Criados (Persistencia):**
```bash
docker volume ls
```

**5. Acessar a Aplicacao:**
- **API Java:** `http://localhost:8080`
- **Swagger UI:** `http://localhost:8080/swagger-ui.html`
- **Console H2:** `http://localhost:8082`
  - URL de Conexao: `jdbc:h2:tcp://h2-zelo:9092/opt/h2-data/zelodb`
  - Usuario: `sa` | Senha: *(vazio)*

**6. Parar a Aplicacao:**
```bash
docker compose down
```

---

## 6. Arquivos de Configuracao de DevOps

### 6.1. Dockerfile

```dockerfile
FROM maven:3.9.9-eclipse-temurin-17-alpine
RUN apk update
RUN adduser -h /home/userapp -s /bin/sh -D userapp
WORKDIR /app
COPY . .
RUN chmod +x zelo-api/gradlew
RUN cd zelo-api && ./gradlew clean build -x test
VOLUME /tmp
USER userapp
EXPOSE 8080
CMD ["java", "-jar", "-Dspring.profiles.active=docker", "zelo-api/build/libs/zelo-api-0.0.1-SNAPSHOT.jar"]
```

### 6.2. Docker Compose (docker-compose.yml)

```yaml
services:
  h2-zelo:
    image: oscarfonts/h2:latest
    container_name: h2-zelo
    ports:
      - "9092:9092"
      - "8082:8181"
    networks:
      - zelo-network
    volumes:
      - h2-zelo-data:/opt/h2-data
    environment:
      - H2_OPTIONS=-tcpAllowOthers -webAllowOthers
    restart: on-failure
    healthcheck:
      test: ["CMD", "nc", "-z", "localhost", "9092"]
      interval: 15s
      timeout: 10s
      retries: 5
  api-zelo:
    container_name: api-zelo
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - "8080:8080"
    networks:
      - zelo-network
    env_file:
      - .env
    depends_on:
      h2-zelo:
        condition: service_healthy
    restart: unless-stopped
networks:
  zelo-network:
volumes:
  h2-zelo-data:
```

---

## 7. Script do Azure CLI

O script para provisionamento automatizado da infraestrutura na Azure esta disponivel em `scripts/provisionar_azure_zelo.sh`.

Ele realiza automaticamente:
1. Criacao do Grupo de Recursos na Azure
2. Provisionamento da Maquina Virtual Linux (Ubuntu 24.04)
3. Abertura das portas necessarias (22, 8080, 8082)
4. Instalacao do Docker, Docker Compose, Git e Nano na VM

**Para executar no Azure Cloud Shell:**
```bash
chmod +x scripts/provisionar_azure_zelo.sh
./scripts/provisionar_azure_zelo.sh
```
