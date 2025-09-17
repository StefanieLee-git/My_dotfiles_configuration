#!/bin/bash

# dotfiles安装脚本
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$DOTFILES_DIR/backups/$(date +%Y%m%d_%H%M%S)"

echo "开始安装点文件..."
echo "点文件目录: $DOTFILES_DIR"
echo "备份目录: $BACKUP_DIR"

# 创建备份目录
mkdir -p "$BACKUP_DIR"

# 创建符号链接函数
link_file() {
    local src="$1"
    local dst="$2"
    
    # 如果目标文件已存在，创建备份
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        echo "备份已存在的文件: $dst"
        mkdir -p "$(dirname "$BACKUP_DIR/$dst")"
        mv "$dst" "$BACKUP_DIR/$dst"
    fi
    
    # 创建目标目录（如果不存在）
    mkdir -p "$(dirname "$dst")"
    
    # 创建符号链接
    echo "创建链接: $dst → $src"
    ln -sf "$src" "$dst"
}

# 安装bash配置
link_file "$DOTFILES_DIR/configs/bash/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/configs/bash/.bash_profile" "$HOME/.bash_profile"

# 安装git配置
link_file "$DOTFILES_DIR/configs/git/.gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES_DIR/configs/git/.gitignore_global" "$HOME/.gitignore_global"

# 安装vim配置
link_file "$DOTFILES_DIR/configs/vim/.vimrc" "$HOME/.vimrc"
if [ -d "$DOTFILES_DIR/configs/vim/vimdir" ]; then
    link_file "$DOTFILES_DIR/configs/vim/vimdir" "$HOME/.vim"
fi

# 安装tmux配置
link_file "$DOTFILES_DIR/configs/tmux/.tmux.conf" "$HOME/.tmux.conf"

# 安装SSH配置（确保.ssh目录存在）
mkdir -p "$HOME/.ssh"
if [ -f "$DOTFILES_DIR/configs/ssh/config" ]; then
    link_file "$DOTFILES_DIR/configs/ssh/config" "$HOME/.ssh/config"
    chmod 600 "$HOME/.ssh/config"
fi

# 设置权限
chmod 700 "$HOME/.ssh" 2>/dev/null || true

echo "安装完成!"
echo "备份文件保存在: $BACKUP_DIR"
