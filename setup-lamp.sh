#!/bin/bash

echo "🚀 Iniciando instalação do Apache, PHP (múltiplas versões), MySQL e MariaDB..."

# Verificar se o script está sendo executado como root ou com sudo
if [ "$EUID" -ne 0 ]; then
    echo "❌ Este script precisa ser executado com sudo"
    exit 1
fi

# Atualizar pacotes
apt update && apt upgrade -y

# -------------------------
# Apache + FastCGI + PHP-FPM
# -------------------------
echo "🌐 Instalando Apache2 e módulos necessários..."
apt install -y apache2 apache2-utils libapache2-mod-fcgid apache2-suexec-pristine

echo "⚡ Habilitando FastCGI e proxy para PHP-FPM..."
a2enmod proxy_fcgi setenvif actions rewrite alias suexec

# -------------------------
# Repositório para múltiplas versões do PHP
# -------------------------
echo "📦 Adicionando repositório do PHP (Ondrej PPA)..."
apt install -y software-properties-common ca-certificates lsb-release apt-transport-https
add-apt-repository ppa:ondrej/php -y
apt update

# -------------------------
# Instalar múltiplas versões do PHP + extensões comuns
# -------------------------
PHP_VERSOES=("5.6" "7.4" "8.1" "8.2" "8.3" "8.4")
EXTENSOES=("cli" "fpm" "common" "mysql" "xml" "curl" "mbstring" "zip" "gd" "bcmath" "intl" "soap" "imagick")

for v in "${PHP_VERSOES[@]}"; do
  echo "📥 Instalando PHP $v..."
  apt install -y php$v php$v-fpm php$v-dev
  for ext in "${EXTENSOES[@]}"; do
    apt install -y php$v-$ext
  done
done

# -------------------------
# MariaDB Server
# -------------------------
echo "🛢 Instalando MariaDB Server..."
apt install -y mariadb-server

# -------------------------
# Configuração final
# -------------------------
echo "⚙️ Habilitando serviços..."
systemctl enable apache2
systemctl enable mariadb

echo "🔄 Reiniciando serviços..."
systemctl restart apache2
systemctl restart mariadb

echo "✅ Instalação concluída!"
echo "👉 Apache: http://localhost"
echo "👉 PHP: php -v / múltiplas versões disponíveis"
echo "👉 MariaDB: mariadb -u root -p"
