#!/bin/bash

echo "🌐 Iniciando configuração do Apache e Virtual Host..."

# Verificar se o script está sendo executado como root ou com sudo
if [ "$EUID" -ne 0 ]; then
    echo "❌ Este script precisa ser executado com sudo"
    exit 1
fi

# Verificar se o nome do usuário foi fornecido como argumento
if [ -z "$1" ]; then
    echo "❌ Uso: $0 <nome_do_usuario> <domínio>"
    exit 1
fi

if [ -z "$2" ]; then
    echo "❌ Uso: $0 <nome_do_usuario> <domínio>"
    exit 1
fi

# Atribuir o nome do usuário ao parâmetro
USER_NAME="$1"
DOMAIN="$2"

# Verificar se o usuário existe no sistema
if id "$USER_NAME" &>/dev/null; then
    echo "ℹ️ Usuário $USER_NAME já existe no sistema."
else
    echo "👤 Criando usuário $USER_NAME..."
    useradd -m -s /bin/bash "$USER_NAME"
    usermod -aG adm,sudo,netdev "$USER_NAME"
    echo "✅ Usuário $USER_NAME criado com sucesso."
fi

# Configurar diretório raiz dos projetos e domínio
SITE_DIR="/home/$USER_NAME/apache"

echo "📁 Criando diretório do site..."
if [ ! -d "$SITE_DIR" ]; then
    mkdir -p $SITE_DIR
fi  

# Criar arquivo index.html básico
echo "📄 Criando página inicial..."
cat > $SITE_DIR/index.html << EOF
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bem-vindo ao $DOMAIN</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        h1 {
            color: #333;
            margin-bottom: 20px;
        }
        .success {
            color: #28a745;
            font-size: 1.2em;
            margin-bottom: 20px;
        }
        .info {
            background: #e7f3ff;
            padding: 15px;
            border-radius: 5px;
            margin: 20px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎉 Virtual Host Configurado!</h1>
        <div class="success">O domínio $DOMAIN está funcionando corretamente!</div>
        <div class="info">
            <strong>Informações do servidor:</strong><br>
            Domínio: $DOMAIN<br>
            Diretório: $SITE_DIR<br>
            Data: $(date)<br>
            Servidor: Apache/<?php echo \$_SERVER['SERVER_SOFTWARE'] ?? 'Apache'; ?>
        </div>
        <p>Você pode começar a desenvolver editando os arquivos em <code>$SITE_DIR</code></p>
    </div>
</body>
</html>
EOF

# Criar arquivo PHP de teste
echo "🐘 Criando arquivo PHP de teste..."
cat > $SITE_DIR/info.php << 'EOF'
<?php
echo "<h1>PHP está funcionando!</h1>";
echo "<p>Versão do PHP: " . phpversion() . "</p>";
echo "<p>Data/Hora: " . date('Y-m-d H:i:s') . "</p>";
phpinfo();
?>
EOF

# Definir permissões corretas
echo "🔐 Configurando permissões..."
chown -R $USER_NAME:$USER_NAME $SITE_DIR
chmod -R 755 $SITE_DIR

# Criar arquivo de configuração do Virtual Host
echo "⚙️ Criando configuração do Virtual Host..."
cat > /etc/apache2/sites-available/$DOMAIN.conf << EOF
<VirtualHost *:80>
    ServerName $DOMAIN
    ServerAlias www.$DOMAIN
    DocumentRoot $SITE_DIR
    
    # Logs
    ErrorLog \${APACHE_LOG_DIR}/$DOMAIN-error.log
    CustomLog \${APACHE_LOG_DIR}/$DOMAIN-access.log combined
    
    # Configurações do diretório
    <Directory $SITE_DIR>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    SuexecUserGroup $USER_NAME $USER_NAME
    
    # Conexão do Apache com PHP-FPM via socket
    <FilesMatch \.php$>
        SetHandler "proxy:unix:/run/php/php8.1-fpm-$USER_NAME.sock|fcgi://localhost/"
    </FilesMatch>
</VirtualHost>
EOF

# Atualizar usuário e grupo de todas as instalações do PHP-FPM
echo "🔄 Atualizando usuário e grupo em todas as instalações do PHP-FPM..."
PHP_VERSOES=("5.6" "7.4" "8.1" "8.2" "8.3" "8.4")

for v in "${PHP_VERSOES[@]}"; do
    for PHP_FPM_CONF in /etc/php/$v/fpm/pool.d/*.conf; do
        echo "⚙️ Atualizando $PHP_FPM_CONF..."
        sed -i "s/^user = .*/user = $USER_NAME/" "$PHP_FPM_CONF"
        sed -i "s/^group = .*/group = $USER_NAME/" "$PHP_FPM_CONF"
        sed -i "s|^listen = .*|listen = /run/php/php$v-fpm-$USER_NAME.sock|" "$PHP_FPM_CONF"
    done
done


# Reiniciar serviços PHP-FPM
echo "🔄 Reiniciando serviços PHP-FPM..."
systemctl restart php*-fpm

# Habilitar o site
echo "🔄 Habilitando o Virtual Host..."
a2ensite $DOMAIN.conf

# Desabilitar site padrão (opcional)
echo "🚫 Desabilitando site padrão do Apache..."
a2dissite 000-default.conf

# Testar configuração do Apache
echo "🧪 Testando configuração do Apache..."
if apache2ctl configtest; then
    echo "✅ Configuração do Apache está correta!"
else
    echo "❌ Erro na configuração do Apache!"
    exit 1
fi

# Reiniciar Apache
echo "🔄 Reiniciando Apache..."
systemctl restart apache2

# Verificar se o Apache está rodando
if systemctl is-active --quiet apache2; then
    echo "✅ Apache está rodando corretamente!"
else
    echo "❌ Apache não está rodando!"
    systemctl status apache2
    exit 1
fi

# Adicionar entrada no /etc/hosts se não existir
echo "📝 Configurando /etc/hosts..."
if ! grep -q "$DOMAIN" /etc/hosts; then
    echo "127.0.0.1    www.$DOMAIN" >> /etc/hosts
    echo "127.0.0.1    $DOMAIN" >> /etc/hosts
    echo "✅ Entrada adicionada ao /etc/hosts"
else
    echo "ℹ️ Entrada já existe no /etc/hosts"
fi

# Mostrar informações finais
echo ""
echo "🎉 Configuração concluída com sucesso!"
echo "════════════════════════════════════════"
echo "🌐 Domínio: http://$DOMAIN"
echo "📁 Diretório: $SITE_DIR"
echo "📄 Página teste: http://$DOMAIN/info.php"
echo "📋 Logs de erro: /var/log/apache2/$DOMAIN-error.log"
echo "📋 Logs de acesso: /var/log/apache2/$DOMAIN-access.log"
echo ""
echo "💡 Para testar:"
echo "   curl -H 'Host: $DOMAIN' http://localhost"
echo "   ou abra http://$DOMAIN no seu navegador"
echo ""
echo "🔧 Para editar o site, modifique os arquivos em: $SITE_DIR"