#!/bin/bash

# Script de Remoção dos Recursos Azure - Projeto Zelo
# Baseado na Aula 08 - Utilizando a CLI do Azure (Slide 31/37)
# ATENÇÃO: Execute este script SOMENTE após gravar o vídeo e tirar os prints!

RESOURCE_GROUP="rg-zelo-dev"

echo "*************************************"
echo "  Projeto Zelo - Remoção de Recursos"
echo "*************************************"
echo ""

echo "ATENÇÃO: Você está prestes a deletar TODOS os recursos do grupo '$RESOURCE_GROUP'."
echo "Isso inclui a VM, discos, IPs públicos e configurações de rede."
echo ""

# Deletar o grupo de recursos (Conforme Aula 08 - Slide 31)
az group delete -n $RESOURCE_GROUP --yes --no-wait

echo ""
echo "[OK] Comando de remoção enviado com sucesso."
echo "Os recursos estão sendo deletados em background (--no-wait)."
echo ""
echo "IMPORTANTE: Tire um PRINT desta tela agora!"
echo "Este print é obrigatório para a Tarefa 04 do Challenge."
echo ""
echo "Script finalizado com sucesso!"
