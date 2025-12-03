#!/bin/bash

EMAIL="$1"
NOME="$2"

if [ -z "$EMAIL" ] || [ -z "$NOME" ]; then
    echo "Uso: ./setup_github_ssh.sh seu-email@exemplo.com 'Seu Nome'"
    exit 1
fi

echo "🔐 Criando chave SSH ED25519..."
ssh-keygen -t ed25519 -C "$EMAIL" -f ~/.ssh/id_ed25519 -N ""

echo "🚀 Iniciando ssh-agent..."
eval "$(ssh-agent -s)"

echo "🔗 Adicionando chave ao ssh-agent..."
ssh-add ~/.ssh/id_ed25519

echo "🔧 Ajustando permissões..."
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub

echo "📄 Sua chave pública (adicione no GitHub → Settings → SSH Keys):"
echo "---------------------------------------------------------------"
cat ~/.ssh/id_ed25519.pub
echo "---------------------------------------------------------------"

echo "🧪 Testando conexão com GitHub..."
ssh -T git@github.com

echo "✅ Configuração completa!"

echo "⚙️ Configurando Git com seu nome e email..."
git config --global user.name "$NOME"
git config --global user.email "$EMAIL"

echo "✅ Git configurado com sucesso!"
git config --global --list
