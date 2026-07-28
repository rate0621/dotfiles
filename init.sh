#!/bin/bash

set -e

# スクリプト自身の場所からリポジトリのパスを解決する
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== dotfiles セットアップ開始 ==="

# ----------------------------------------
# Homebrew
# ----------------------------------------
if ! command -v brew &> /dev/null; then
    echo "Homebrewをインストールしています..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
else
    echo "Homebrew: インストール済み"
fi

# ----------------------------------------
# Homebrewパッケージ
# ----------------------------------------
echo "Homebrewパッケージをインストールしています..."

BREW_PACKAGES=(
    tmux
    peco
    neovim
    pyenv
    pyenv-virtualenv
)

for pkg in "${BREW_PACKAGES[@]}"; do
    if brew list "$pkg" &> /dev/null; then
        echo "  $pkg: インストール済み"
    else
        echo "  $pkg: インストール中..."
        brew install "$pkg"
    fi
done

# ----------------------------------------
# nvm（Homebrewではなく公式スクリプトでインストール）
# ----------------------------------------
if [ ! -d "$HOME/.nvm" ]; then
    echo "nvmをインストールしています..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
else
    echo "nvm: インストール済み"
fi

# ----------------------------------------
# oh-my-zsh
# ----------------------------------------
if [ ! -d ~/.oh-my-zsh ]; then
    echo "oh-my-zshをインストールしています..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo "oh-my-zsh: インストール済み"
fi

# ----------------------------------------
# シンボリックリンク作成
# ----------------------------------------

# ディレクトリへのリンクは -n を付けて張る
# （-n がないと既存ディレクトリの中にリンクが作られてしまう）
# 既存のシンボリックリンクは張り替えるが、実ファイル/実ディレクトリは
# 削除せず警告を出してスキップする（誤ってデータを消さないため）
link_dir() {
    local src="$1" dest="$2"
    if [ -L "$dest" ]; then
        rm "$dest"
    elif [ -e "$dest" ]; then
        echo "  ⚠ $dest: 既存のファイル/ディレクトリがあるためスキップしました。手動で退避後に再実行してください"
        return 0
    fi
    ln -sfn "$src" "$dest"
}

echo "シンボリックリンクを作成しています..."

ln -sf "$DOTFILES_DIR/.vimrc" ~/.vimrc
link_dir "$DOTFILES_DIR/colors" ~/.vim
ln -sf "$DOTFILES_DIR/.zprofile" ~/.zprofile
ln -sf "$DOTFILES_DIR/.zshrc" ~/.zshrc
ln -sf "$DOTFILES_DIR/.tmux.conf" ~/.tmux.conf

# neovim設定
mkdir -p ~/.config/nvim
ln -sf "$DOTFILES_DIR/.config/nvim/init.vim" ~/.config/nvim/init.vim

echo "  .vimrc, .vim, .zprofile, .zshrc, .tmux.conf, nvim/init.vim: リンク完了"

# ----------------------------------------
# Karabiner-Elements設定
# ----------------------------------------
if [ -d "/Applications/Karabiner-Elements.app" ]; then
    mkdir -p ~/.config/karabiner
    ln -sf "$DOTFILES_DIR/others/karabiner.json" ~/.config/karabiner/karabiner.json
    echo "Karabiner設定: リンク完了"
else
    echo "Karabiner-Elements: 未インストール（スキップ）"
fi

# ----------------------------------------
# BetterTouchTool設定
# ----------------------------------------
if [ -d "/Applications/BetterTouchTool.app" ]; then
    echo "BetterTouchTool設定ファイル: $DOTFILES_DIR/others/Default.bttpreset"
    echo "  → BTTアプリから手動でインポートしてください"
else
    echo "BetterTouchTool: 未インストール（スキップ）"
fi

# ----------------------------------------
# Claude Code設定
# ----------------------------------------
echo "Claude Code設定をリンクしています..."

# ~/.claudeディレクトリがなければ作成
mkdir -p ~/.claude

# 設定ファイルのリンク
ln -sf "$DOTFILES_DIR/.claude/CLAUDE.md" ~/.claude/CLAUDE.md
ln -sf "$DOTFILES_DIR/.claude/settings.json" ~/.claude/settings.json

# ディレクトリのリンク（既存があれば削除してからリンク）
for dir in rules agents commands skills; do
    link_dir "$DOTFILES_DIR/.claude/$dir" ~/.claude/$dir
done

echo "  CLAUDE.md, settings.json, rules/, agents/, commands/, skills/: リンク完了"

# ----------------------------------------
# 完了
# ----------------------------------------
echo ""
echo "=== セットアップ完了 ==="
echo ""
echo "次のステップ:"
echo "  1. ターミナルを再起動してください"
echo "  2. pyenv install <version> でPythonをインストール"
echo "  3. nvm install --lts でNode.jsをインストール"
