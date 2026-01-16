#!/bin/bash

# Script de Instalação Automática do Pterodactyl Panel
# Versão: 1.0
# Compatível com Ubuntu 20.04/22.04

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Funções de logging
log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCESSO]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[AVISO]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1"
}

# Verifica se é root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Esse script precisa ser executado como root!"
        exit 1
    fi
}

# Detecta sistema operacional
detect_os() {
    if ! command -v lsb_release &> /dev/null; then
        error "lsb_release não encontrado. Instale com: apt install lsb-release"
        exit 1
    fi
    
    OS=$(lsb_release -si)
    VERSION=$(lsb_release -sr)
    
    if [[ "$OS" != "Ubuntu" ]] || [[ ! "$VERSION" =~ ^(20\.04|22\.04)$ ]]; then
        error "Sistema não suportado! Use Ubuntu 20.04 ou 22.04"
        exit 1
    fi
    
    log "Sistema detectado: $OS $VERSION"
}

# Atualiza sistema
update_system() {
    log "Atualizando sistema..."
    apt update && apt upgrade -y
    success "Sistema atualizado!"
}

# Instala dependências básicas
install_dependencies() {
    log "Instalando dependências..."
    apt install -y \
        curl \
        wget \
        git \
        unzip \
        software-properties-common \
        ca-certificates \
        gnupg \
        lsb-release
    
    success "Dependências instaladas!"
}

# Configura firewall básico
configure_firewall() {
    log "Configurando firewall..."
    
    # Instala UFW se não estiver presente
    if ! command -v ufw &> /dev/null; then
        apt install -y ufw
    fi
    
    # Habilita UFW
    ufw --force enable
    
    # Regras básicas
    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw allow 8080/tcp  # Porta do painel
    ufw allow 2022/tcp  # Porta do daemon
    
    success "Firewall configurado!"
}

# Instala Docker e Docker Compose
install_docker() {
    log "Instalando Docker..."
    
    # Remove versões antigas
    apt remove -y docker docker-engine docker.io containerd runc || true
    
    # Adiciona chave GPG oficial
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    
    # Adiciona repositório
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Instala Docker Engine
    apt update
    apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    
    # Inicia e habilita Docker
    systemctl start docker
    systemctl enable docker
    
    success "Docker instalado e configurado!"
}

# Baixa e configura Pterodactyl
setup_pterodactyl() {
    log "Baixando Pterodactyl..."
    
    # Cria diretório de instalação
    INSTALL_DIR="/var/www/pterodactyl"
    mkdir -p $INSTALL_DIR
    
    # Baixa o instalador oficial
    cd /tmp
    curl -Lo pterodactyl-installer.sh https://pterodactyl-installer.se
    chmod +x pterodactyl-installer.sh
    
    log "Iniciando instalador do Pterodactyl..."
    log "Siga as instruções no terminal!"
    
    # Executa o instalador oficial
    bash pterodactyl-installer.sh
    
    success "Pterodactyl instalado com sucesso!"
}

# Configurações pós-instalação
post_install() {
    log "Aplicando configurações finais..."
    
    # Permissões corretas
    chown -R www-data:www-data /var/www/pterodactyl/*
    
    # Reinicia serviços
    systemctl restart nginx
    systemctl restart php8.1-fpm
    
    success "Configurações finais aplicadas!"
}

# Mostra informações de acesso
show_access_info() {
    echo ""
    echo "==========================================="
    echo "   PTERODACTYL INSTALADO COM SUCESSO!"
    echo "==========================================="
    echo ""
    log "ACESSE O PAINEL EM:"
    echo "URL: https://$(hostname -I | awk '{print $1}')"
    echo ""
    log "CREDENCIAIS ADMIN:"
    echo "Usuário: admin@example.com"  
    echo "Senha: (definida durante a instalação)"
    echo ""
    log "DAEMON (WINGS):"
    echo "Porta: 8080"
    echo "Token: (gerado automaticamente)"
    echo ""
    warning "IMPORTANTE:"
    echo "- Configure SSL imediatamente"
    echo "- Mude a senha admin"
    echo "- Configure backup automático"
    echo ""
    success "Instalação concluída! 🚀"
}

# Função principal
main() {
    echo "==========================================="
    echo "   SCRIPT DE INSTALAÇÃO DO PTERODACTYL"
    echo "==========================================="
    echo ""
    
    check_root
    detect_os
    update_system
    install_dependencies
    configure_firewall
    install_docker
    setup_pterodactyl
    post_install
    show_access_info
}

# Executa script
main "$@"
