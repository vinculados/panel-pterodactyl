#!/bin/bash

# ========================================
# Script de Instalação do Pterodactyl Panel
# Versão: 2.0
# Compatível: Ubuntu 20.04/22.04/24.04
# ========================================

set -e

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Variáveis
PANEL_VERSION="1.11.7"
PHP_VERSION="8.1"
MYSQL_ROOT_PASSWORD=""
PANEL_DB_PASSWORD=""
PANEL_URL=""
ADMIN_EMAIL=""
ADMIN_USERNAME=""
ADMIN_PASSWORD=""

# Funções de logging
log() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[✓]${NC} $1"; }
warning() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }
step() { echo -e "${PURPLE}[ETAPA]${NC} $1"; }

# Banner
show_banner() {
    clear
    echo -e "${CYAN}"
    echo "╔═══════════════════════════════════════════════════╗"
    echo "║                                                   ║"
    echo "║        PTERODACTYL PANEL - INSTALADOR            ║"
    echo "║                 Versão 2.0                        ║"
    echo "║                                                   ║"
    echo "╚═══════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Verifica root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Execute como root: sudo bash $0"
        exit 1
    fi
}

# Detecta OS
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        VER=$VERSION_ID
    else
        error "Sistema não identificado"
        exit 1
    fi

    if [[ "$OS" != "ubuntu" ]]; then
        error "Apenas Ubuntu é suportado"
        exit 1
    fi

    log "Sistema: Ubuntu $VER"
}

# Coleta informações
collect_info() {
    step "Configuração Inicial"
    echo ""
    
    read -p "URL do painel (ex: panel.seudominio.com): " PANEL_URL
    read -p "Email do administrador: " ADMIN_EMAIL
    read -p "Nome de usuário admin: " ADMIN_USERNAME
    read -sp "Senha do administrador: " ADMIN_PASSWORD
    echo ""
    read -sp "Senha root do MySQL: " MYSQL_ROOT_PASSWORD
    echo ""
    read -sp "Senha do banco de dados do painel: " PANEL_DB_PASSWORD
    echo ""
    echo ""
    
    log "Configurações salvas!"
}

# Atualiza sistema
update_system() {
    step "Atualizando sistema..."
    export DEBIAN_FRONTEND=noninteractive
    apt update -qq
    apt upgrade -y -qq
    apt install -y curl wget git tar unzip zip software-properties-common apt-transport-https ca-certificates gnupg
    success "Sistema atualizado"
}

# Instala PHP
install_php() {
    step "Instalando PHP ${PHP_VERSION}..."
    
    add-apt-repository -y ppa:ondrej/php
    apt update -qq
    
    apt install -y \
        php${PHP_VERSION} \
        php${PHP_VERSION}-cli \
        php${PHP_VERSION}-gd \
        php${PHP_VERSION}-mysql \
        php${PHP_VERSION}-pdo \
        php${PHP_VERSION}-mbstring \
        php${PHP_VERSION}-tokenizer \
        php${PHP_VERSION}-bcmath \
        php${PHP_VERSION}-xml \
        php${PHP_VERSION}-fpm \
        php${PHP_VERSION}-curl \
        php${PHP_VERSION}-zip \
        php${PHP_VERSION}-intl
    
    success "PHP instalado"
}

# Instala Composer
install_composer() {
    step "Instalando Composer..."
    
    curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
    
    success "Composer instalado"
}

# Instala MySQL
install_mysql() {
    step "Instalando MySQL..."
    
    apt install -y mysql-server
    systemctl start mysql
    systemctl enable mysql
    
    # Configura MySQL
    mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_ROOT_PASSWORD}';"
    mysql -e "DELETE FROM mysql.user WHERE User='';"
    mysql -e "DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');"
    mysql -e "DROP DATABASE IF EXISTS test;"
    mysql -e "DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';"
    mysql -e "FLUSH PRIVILEGES;"
    
    success "MySQL instalado e configurado"
}

# Cria banco de dados
create_database() {
    step "Criando banco de dados..."
    
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" <<EOF
CREATE DATABASE IF NOT EXISTS panel;
CREATE USER IF NOT EXISTS 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${PANEL_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON panel.* TO 'pterodactyl'@'127.0.0.1' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EOF
    
    success "Banco criado"
}

# Instala NGINX
install_nginx() {
    step "Instalando NGINX..."
    
    apt install -y nginx
    systemctl start nginx
    systemctl enable nginx
    
    success "NGINX instalado"
}

# Instala Redis
install_redis() {
    step "Instalando Redis..."
    
    apt install -y redis-server
    systemctl start redis-server
    systemctl enable redis-server
    
    success "Redis instalado"
}

# Baixa Pterodactyl
download_pterodactyl() {
    step "Baixando Pterodactyl Panel..."
    
    mkdir -p /var/www/pterodactyl
    cd /var/www/pterodactyl
    
    curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
    tar -xzvf panel.tar.gz
    chmod -R 755 storage/* bootstrap/cache/
    
    success "Pterodactyl baixado"
}

# Instala dependências do painel
install_panel_dependencies() {
    step "Instalando dependências do painel..."
    
    cd /var/www/pterodactyl
    composer install --no-dev --optimize-autoloader --no-interaction
    
    success "Dependências instaladas"
}

# Configura ambiente
configure_environment() {
    step "Configurando ambiente..."
    
    cd /var/www/pterodactyl
    
    cp .env.example .env
    php artisan key:generate --force
    
    # Configura .env
    sed -i "s|APP_URL=.*|APP_URL=https://${PANEL_URL}|g" .env
    sed -i "s|DB_HOST=.*|DB_HOST=127.0.0.1|g" .env
    sed -i "s|DB_PORT=.*|DB_PORT=3306|g" .env
    sed -i "s|DB_DATABASE=.*|DB_DATABASE=panel|g" .env
    sed -i "s|DB_USERNAME=.*|DB_USERNAME=pterodactyl|g" .env
    sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=${PANEL_DB_PASSWORD}|g" .env
    
    success "Ambiente configurado"
}

# Executa migrations
run_migrations() {
    step "Executando migrations..."
    
    cd /var/www/pterodactyl
    php artisan migrate --seed --force
    
    success "Database migrado"
}

# Cria usuário admin
create_admin_user() {
    step "Criando usuário administrador..."
    
    cd /var/www/pterodactyl
    php artisan p:user:make \
        --email="${ADMIN_EMAIL}" \
        --username="${ADMIN_USERNAME}" \
        --name-first="Admin" \
        --name-last="User" \
        --password="${ADMIN_PASSWORD}" \
        --admin=1 \
        --no-interaction
    
    success "Usuário admin criado"
}

# Configura permissões
set_permissions() {
    step "Configurando permissões..."
    
    chown -R www-data:www-data /var/www/pterodactyl/*
    
    success "Permissões configuradas"
}

# Configura crontab
setup_cron() {
    step "Configurando cron..."
    
    (crontab -l 2>/dev/null; echo "* * * * * php /var/www/pterodactyl/artisan schedule:run >> /dev/null 2>&1") | crontab -
    
    success "Cron configurado"
}

# Cria serviço queue
create_queue_service() {
    step "Criando serviço de queue..."
    
    cat > /etc/systemd/system/pteroq.service <<EOF
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service

[Service]
User=www-data
Group=www-data
Restart=always
ExecStart=/usr/bin/php /var/www/pterodactyl/artisan queue:work --queue=high,standard,low --sleep=3 --tries=3
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

    systemctl enable pteroq.service
    systemctl start pteroq.service
    
    success "Serviço queue criado"
}

# Configura NGINX
configure_nginx() {
    step "Configurando NGINX..."
    
    cat > /etc/nginx/sites-available/pterodactyl.conf <<EOF
server {
    listen 80;
    server_name ${PANEL_URL};
    return 301 https://\$server_name\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name ${PANEL_URL};

    root /var/www/pterodactyl/public;
    index index.php;

    access_log /var/log/nginx/pterodactyl.app-access.log;
    error_log  /var/log/nginx/pterodactyl.app-error.log error;

    client_max_body_size 100m;
    client_body_timeout 120s;

    sendfile off;

    # SSL - Configure com Certbot depois
    # ssl_certificate /etc/letsencrypt/live/${PANEL_URL}/fullchain.pem;
    # ssl_certificate_key /etc/letsencrypt/live/${PANEL_URL}/privkey.pem;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param PHP_VALUE "upload_max_filesize = 100M \n post_max_size=100M";
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        fastcgi_param HTTP_PROXY "";
        fastcgi_intercept_errors off;
        fastcgi_buffer_size 16k;
        fastcgi_buffers 4 16k;
        fastcgi_connect_timeout 300;
        fastcgi_send_timeout 300;
        fastcgi_read_timeout 300;
    }

    location ~ /\.ht {
        deny all;
    }
}
EOF

    ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/pterodactyl.conf
    rm -f /etc/nginx/sites-enabled/default
    
    nginx -t
    systemctl restart nginx
    
    success "NGINX configurado"
}

# Configura firewall
configure_firewall() {
    step "Configurando firewall..."
    
    if command -v ufw &> /dev/null; then
        ufw allow 80/tcp
        ufw allow 443/tcp
        ufw allow 22/tcp
        ufw --force enable
        success "Firewall configurado"
    else
        warning "UFW não encontrado, pulando configuração de firewall"
    fi
}

# Mostra informações finais
show_final_info() {
    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                   ║${NC}"
    echo -e "${GREEN}║          INSTALAÇÃO CONCLUÍDA COM SUCESSO!        ║${NC}"
    echo -e "${GREEN}║                                                   ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}📋 INFORMAÇÕES DE ACESSO:${NC}"
    echo ""
    echo -e "   URL: ${YELLOW}http://${PANEL_URL}${NC}"
    echo -e "   Email: ${YELLOW}${ADMIN_EMAIL}${NC}"
    echo -e "   Usuário: ${YELLOW}${ADMIN_USERNAME}${NC}"
    echo ""
    echo -e "${CYAN}⚠️  PRÓXIMOS PASSOS IMPORTANTES:${NC}"
    echo ""
    echo -e "   1. Configure SSL com Certbot:"
    echo -e "      ${YELLOW}apt install certbot python3-certbot-nginx${NC}"
    echo -e "      ${YELLOW}certbot --nginx -d ${PANEL_URL}${NC}"
    echo ""
    echo -e "   2. Acesse o painel e faça login"
    echo ""
    echo -e "   3. Configure Wings (daemon) em outro servidor"
    echo ""
    echo -e "   4. Configure backups automáticos"
    echo ""
    echo -e "${GREEN}✨ Bom uso!${NC}"
    echo ""
}

# Função principal
main() {
    show_banner
    check_root
    detect_os
    collect_info
    update_system
    install_php
    install_composer
    install_mysql
    create_database
    install_nginx
    install_redis
    download_pterodactyl
    install_panel_dependencies
    configure_environment
    run_migrations
    create_admin_user
    set_permissions
    setup_cron
    create_queue_service
    configure_nginx
    configure_firewall
    show_final_info
}

# Executa
main "$@"
