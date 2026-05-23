#!/bin/bash

# Script de Provisionamento de Infraestrutura Azure para o Projeto Zelo
# Baseado na Aula 08 - Utilizando a CLI do Azure (Prof. João Menk)
# Estrutura idêntica ao deploy_dimdim.sh fornecido pelo Professor

# Definição das variáveis de ambiente para reutilização
RESOURCE_GROUP="rg-zelo-dev"
LOCATION="eastus"
VM_NAME="vm-zelo-app"
IMAGE="Ubuntu2404"
VM_SIZE="Standard_B2s"
ADMIN_USERNAME="admlnx"
ADMIN_PASSWORD="Fiap@2tdsvms"
VNET_NAME="vnet-zelo"
NSG_NAME="nsg-zelo"
PUBLIC_IP_NAME="pip-zelo"
PORT_APP=8080
PORT_H2=8082
TAG_OWNER="Zelo"
TAG_PURPOSE="Challenge2026"

# Cabeçalho
echo "*************************************"
echo "  Projeto Zelo - Provisionamento Azure"
echo "  Script CLI para criação de VM e configuração do ambiente"
echo "*************************************"
echo ""

# Criar grupo de recursos
echo "Criando grupo de recursos '$RESOURCE_GROUP' na localização '$LOCATION'..."
az group create --name "$RESOURCE_GROUP" --location "$LOCATION"
echo ""

# Mostrar informações do grupo de recursos criado
echo "Informações do grupo de recursos criado:"
az group show -n "$RESOURCE_GROUP" --query "{Name:name, Location:location, Tags:tags}" --output table
echo ""

# Criar VM com as configurações definidas nas variáveis
echo "Criando VM '$VM_NAME' no grupo de recursos '$RESOURCE_GROUP'..."
az vm create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --image "$IMAGE" \
  --size "$VM_SIZE" \
  --authentication-type password \
  --admin-username "$ADMIN_USERNAME" \
  --admin-password "$ADMIN_PASSWORD" \
  --vnet-name "$VNET_NAME" \
  --nsg "$NSG_NAME" \
  --public-ip-address "$PUBLIC_IP_NAME" \
  --tags "owner=$TAG_OWNER" "purpose=$TAG_PURPOSE"
echo ""

# Abrir a porta SSH (22) na VM
echo "Abrindo a porta 22 (SSH) na VM '$VM_NAME'..."
az vm open-port --resource-group "$RESOURCE_GROUP" --name "$VM_NAME" --port 22 --priority 1000
echo ""

# Abrir a porta da Aplicação (8080) na VM
echo "Abrindo a porta $PORT_APP (Aplicação Java) na VM '$VM_NAME'..."
az vm open-port --resource-group "$RESOURCE_GROUP" --name "$VM_NAME" --port "$PORT_APP" --priority 1001
echo ""

# Abrir a porta do Console H2 (8082) na VM
echo "Abrindo a porta $PORT_H2 (Console H2) na VM '$VM_NAME'..."
az vm open-port --resource-group "$RESOURCE_GROUP" --name "$VM_NAME" --port "$PORT_H2" --priority 1002
echo ""

# Obter o IP Público da VM
echo "Obtendo IP Público da VM..."
az vm show -d --resource-group "$RESOURCE_GROUP" --name "$VM_NAME" --query publicIps -o tsv
echo ""

echo "*************************************"
echo "  VM criada com sucesso!"
echo "  Conecte via SSH: ssh $ADMIN_USERNAME@<IP_PUBLICO>"
echo "  Senha: $ADMIN_PASSWORD"
echo "*************************************"
echo ""

# Instalação de ferramentas na VM via extensão customScript
echo "Instalando Docker, Docker Compose, Git e Nano na VM '$VM_NAME'..."
az vm run-command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --command-id RunShellScript \
  --scripts "
    sudo apt-get update &&
    sudo apt-get install -y docker.io docker-compose git nano &&
    sudo systemctl start docker &&
    sudo systemctl enable docker &&
    sudo usermod -aG docker $ADMIN_USERNAME
  "
echo ""

echo "*************************************"
echo "  Ferramentas instaladas com sucesso!"
echo "  Docker, Docker Compose, Git e Nano estão prontos."
echo "  Próximo passo: Conecte via SSH e faça o deploy."
echo "*************************************"
echo ""

echo "Script finalizado com sucesso!"
