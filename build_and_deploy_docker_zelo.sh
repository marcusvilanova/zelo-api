#!/bin/bash

# Script de Deploy do Projeto Zelo na VM Azure
# Baseado na Aula 11 - Docker Compose (Prof. João Menk)
# Execute este script APÓS o provisionamento (provisionar_azure_zelo.sh)

# Definição das variáveis (ALTERE CONFORME SEU PROJETO)
RESOURCE_GROUP="rg-zelo-dev"
VM_NAME="vm-zelo-app"
ADMIN_USERNAME="admlnx"
GITHUB_REPO="https://github.com/<SEU_USUARIO>/zelo-api.git"
PROJECT_DIR="zelo-api"

# Cabeçalho
echo "*************************************"
echo "  Projeto Zelo - Deploy na VM Azure"
echo "*************************************"
echo ""

# Obter IP Público da VM
echo "Obtendo IP Público da VM..."
PUBLIC_IP=$(az vm show -d --resource-group "$RESOURCE_GROUP" --name "$VM_NAME" --query publicIps -o tsv)
echo "IP Público: $PUBLIC_IP"
echo ""

# Passo 1: Conectar na VM e clonar o repositório do GitHub
echo "Passo 1: Clonando repositório do GitHub na VM..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  rm -rf $PROJECT_DIR &&
  git clone $GITHUB_REPO &&
  cd $PROJECT_DIR &&
  echo 'Arquivos do projeto:' &&
  ls -la
"
echo ""

# Passo 2: Subir os containers com Docker Compose (Conforme Aula 11 - Slide 20)
echo "Passo 2: Subindo containers com Docker Compose (background + build)..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  cd $PROJECT_DIR &&
  sudo docker compose up -d --build
"
echo ""

# Passo 3: Verificar status dos containers (Conforme Aula 11 - Slide 27)
echo "Passo 3: Verificando status dos containers..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  cd $PROJECT_DIR &&
  sudo docker compose ps
"
echo ""

# Passo 4: Verificar volumes criados (Conforme Aula 11 - Slide 26)
echo "Passo 4: Verificando volumes criados..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  sudo docker volume ls
"
echo ""

# Passo 5: Verificar redes criadas (Conforme Aula 11 - Slide 26)
echo "Passo 5: Verificando redes criadas..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  sudo docker network ls
"
echo ""

# Passo 6: Verificar logs (Conforme Aula 11 - Slide 28)
echo "Passo 6: Verificando logs dos containers..."
ssh -o StrictHostKeyChecking=no $ADMIN_USERNAME@$PUBLIC_IP "
  cd $PROJECT_DIR &&
  sudo docker compose logs
"
echo ""

echo "*************************************"
echo "  Deploy concluído com sucesso!"
echo "  Acesse a aplicação: http://$PUBLIC_IP:8080"
echo "  Console H2: http://$PUBLIC_IP:8082"
echo "*************************************"
echo ""
echo "Script finalizado com sucesso!"
