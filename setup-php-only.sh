#!/bin/bash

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
PHP_VERSOES=("8.1" "8.2" "8.3" "8.4")
EXTENSOES=("cli" "common" "mysql" "xml" "curl" "mbstring" "zip" "gd" "bcmath" "intl" "soap" "imagick")

for v in "${PHP_VERSOES[@]}"; do
  echo "📥 Instalando PHP $v..."
  apt install -y php$v php$v-dev
  for ext in "${EXTENSOES[@]}"; do
    apt install -y php$v-$ext
  done
done

#---------------------------
# Composer installation
#---------------------------
echo "📦 Instalando Composer..."
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php -r "if (hash_file('sha384', 'composer-setup.php') === 'c8b085408188070d5f52bcfe4ecfbee5f727afa458b2573b8eaaf77b3419b0bf2768dc67c86944da1544f06fa544fd47') { echo 'Installer verified'.PHP_EOL; } else { echo 'Installer corrupt'.PHP_EOL; unlink('composer-setup.php'); exit(1); }"
php composer-setup.php
php -r "unlink('composer-setup.php');"
mv composer.phar /usr/local/bin/composer