#!/bin/bash

echo "🚀 Iniciando configuração do ambiente de desenvolvimento..."

# Atualizar pacotes
echo "📦 Atualizando pacotes..."
sudo apt update && sudo apt upgrade -y

# Instalar ferramentas básicas
echo "🔧 Instalando ferramentas essenciais..."
sudo apt install -y build-essential curl wget unzip zip software-properties-common apt-transport-https ca-certificates gnupg lsb-release

# Git
echo "🐙 Instalando Git..."
sudo apt install -y git
git config --global core.editor "nano"

# Python
echo "🐍 Instalando Python..."
sudo apt install -y python3 python3-pip python3-venv

# Node.js via NVM
echo "⬢ Instalando Node.js via NVM..."
if [ ! -d "$HOME/.nvm" ]; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi
nvm install --lts
nvm alias default 'lts/*'

# Finalização
echo "✅ Ambiente configurado com sucesso!"
python3 --version
node -v
npm -v
git --version
