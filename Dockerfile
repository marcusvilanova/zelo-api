# Dockerfile para a Aplicação Java do Projeto Zelo
# Baseado na Aula 10 - Docker File (Gabarito Java Spring Boot - Prof. João Menk)

# Imagem base conforme Gabarito da Aula 10
FROM maven:3.9.9-eclipse-temurin-17-alpine

# Atualizar repositório do Alpine (Conforme Gabarito)
RUN apk update

# Criar usuário sem privilégios (Conforme Gabarito - Segurança - Evita penalidade -0,5)
RUN adduser -h /home/userapp -s /bin/sh -D userapp

# Definir diretório padrão de trabalho
WORKDIR /app

# Copiar arquivos do projeto para o container
COPY . .

# Dar permissão de execução ao Gradle Wrapper
RUN chmod +x zelo-api/gradlew

# Realizar o Build da aplicação com Gradle Wrapper
# O perfil 'docker' usa o banco H2 conteinerizado
RUN cd zelo-api && ./gradlew clean build -x test

# Declarar volume para persistência (Conforme Aula 10)
VOLUME /tmp

# Alterar para o usuário sem privilégios (Conforme Gabarito - Tarefa 02.2)
USER userapp

# Expor a porta da aplicação
EXPOSE 8080

# Comando para executar a aplicação com o perfil docker (H2 conteinerizado)
CMD ["java", "-jar", "-Dspring.profiles.active=docker", "zelo-api/build/libs/zelo-api-0.0.1-SNAPSHOT.jar"]
