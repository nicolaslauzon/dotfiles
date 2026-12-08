#!/bin/sh

stow .

echo "==============================================Performing updates=============================================="
sudo apt-get update -y && sudo apt-get upgrade -y

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing packages============================================="
xargs -a packages.txt sudo apt-get install -y

echo "Press Enter to continue..."
read dummy
echo "==============================================Installing Neovim dependencies=================================="
# Install ripgrep and fd-find for Telescope
echo "Installing ripgrep and fd-find for Telescope..."
sudo apt-get install -y ripgrep fd-find

echo "Press Enter to continue..."
read dummy
echo "==============================================Installing VimPlug============================================="
# 1. Install vim-plug if missing
PLUG_FILE="$HOME/.vim/autoload/plug.vim"
if [ ! -f "$PLUG_FILE" ]; then
    echo "Installing vim-plug..."
    curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
else
	echo "VimPlug and plugins already installed"
fi

vim +:PlugInstall +qall

echo "Press Enter to continue..."
read dummy


echo "==============================================Installing oh-my-zsh============================================="
if [ ! -d "$HOME/.oh-my-zsh" ]; then
	echo "Cloning oh-my-zsh with plugins"
	sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
	rm $HOME/.zshrc
	mv $HOME/.zshrc.pre-oh-my-zsh $HOME/.zshrc

	# Plugins
	git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
	git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
else
	echo "oh-my-zsh already cloned, assuming its properly installed"
fi

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing Alacritty============================================="
if command -v alacritty > /dev/null 2>&1
then
 	echo "Alacritty already installed"
else
 	echo "Installing rust and Alacritty"
 	curl https://sh.rustup.rs -sSf | sh -s -- -y
    source $HOME/.cargo/env
 	cargo install alacritty

 	# Setting alacritty as default shell: https://gist.github.com/aanari/08ca93d84e57faad275c7f74a23975e6?permalink_comment_id=3822304
 	sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator $(which alacritty) 50
	sudo update-alternatives --config x-terminal-emulator
fi
 
echo "Press Enter to continue..."
read dummy

echo "==============================================Updating fonts============================================="
fc-cache -f -v

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing pyenv============================================="
if [ ! -d "$HOME/.pyenv" ]; then
	echo "Cloning pyenv and pyenv-virtualenv"
	curl -fsSL https://pyenv.run | bash
	git clone https://github.com/pyenv/pyenv-virtualenv.git $(pyenv root)/plugins/pyenv-virtualenv
else
	echo "Pyenv already installed"
fi

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing Node.js via nvm===================================="
if [ ! -d "$HOME/.nvm" ]; then
	echo "Installing NVM..."
	curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash
	export NVM_DIR="$HOME/.nvm"
	[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
	
	echo "Installing Node.js LTS..."
	nvm install --lts
	nvm use --lts
	
	echo "Installing neovim npm package..."
	npm install -g neovim
else
	echo "NVM already installed"
	# Ensure neovim package is installed
	if command -v npm > /dev/null 2>&1; then
		echo "Installing/updating neovim npm package..."
		npm install -g neovim
	fi
fi

echo "Press Enter to continue..."
read dummy

echo "==============================================Updating pynvim============================================="
# Update pynvim to latest version for Neovim Python provider
echo "Updating pynvim..."
python3 -m pip install --user --upgrade --break-system-packages pynvim 2>/dev/null || echo "Note: May need to run 'python3 -m pip install --user --upgrade pynvim' manually"

echo "Press Enter to continue..."
read dummy
 
echo "==============================================Installing lazygit============================================="
if command -v lazygit &> /dev/null; then
	echo "Lazygit is already installed"
else
	LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | \grep -Po '"tag_name": *"v\K[^"]*')
	curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
	tar xf lazygit.tar.gz lazygit
	sudo install lazygit -D -t /usr/local/bin/
	rm lazygit*
fi

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing docker============================================"
if ! command -v docker > /dev/null 2>&1
then
	# Add Docker's official GPG key:
	sudo apt-get update -y
	sudo apt-get install ca-certificates curl -y
	sudo install -m 0755 -d /etc/apt/keyrings
	sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
	sudo chmod a+r /etc/apt/keyrings/docker.asc

	# Add the repository to Apt sources:
	echo \
	  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
	  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
	  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
	sudo apt-get update -y

	sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

	sudo groupadd docker
	sudo usermod -aG docker $USER
	newgrp docker

	sudo systemctl enable docker.service
	sudo systemctl enable containerd.service
else
	echo "Docker is already installed"
fi


echo "==============================================Installing Meslo font==================================="
if ! command -v ls ~/.fonts > /dev/null 2>&1
then
    mkdir -p ~/.fonts
    curl -L https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf --output ~/.fonts/'MesloLGS NF Regular.ttf'
    curl -L https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf --output ~/.fonts/'MesloLGS NF Bold.ttf'
    curl -L https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf --output ~/.fonts/'MesloLGS NF Italic.ttf'
    curl -L https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf --output ~/.fonts/'MesloLGS NF Bold Italic.ttf'
else
	echo "Meslo font is already installed"
fi

echo "==============================================Git config============================================="
git config --global pull.rebase false
git config --global push.autoSetupRemote true
git config --global push.default current

# Submodule sorcery: https://github.com/vaul-ulaval/vaul-wiki/wiki/Utilisation-des-submodules
git config --global diff.submodule log # Après un git diff, affiche aussi les nouveaux commits des submodules
git config --global status.submodulesummary true # Après un git status, affiche un résumé des commits des submodules
git config --global submodule.recurse true # Fais en sorte que toutes les commandes git (sauf clone), auront le flag --recurse-submodules
git config --global push.recurseSubmodules on-demand # S'assure qu'on ne puisse pas pousser des changements sans que les submodules soient eux aussi poussés
git config --global alias.sdiff '!'"git diff && git submodule foreach 'git diff'" # Ajout de la commande 'git sdiff' pour voir un diff de chaque submodule
git config --global alias.supdate '!'"git submodule update --remote --merge" # Ajout de la commande 'git supdate' pour l'update de submodules

echo "Press Enter to continue..."
read dummy

echo "==============================================Installing kitty and uv========================================"
if ! command -v kitty > /dev/null 2>&1; then
	curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin
	ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/
fi
command -v uv > /dev/null 2>&1 || curl -LsSf https://astral.sh/uv/install.sh | sh

echo "Press Enter to continue..."
read dummy

echo "==============================================User services and SSD automount================================"
systemctl --user daemon-reload
systemctl --user enable --now easyeffects-service.service ee-speaker-bypass.service
grep -q '/mnt/ssd' /etc/fstab || cat system/fstab-ssd | sudo tee -a /etc/fstab > /dev/null
sudo mkdir -p /mnt/ssd
sudo cp system/ssd-pin.service /etc/systemd/system/
sudo systemctl daemon-reload

echo "Press Enter to continue..."
read dummy

echo "==============================================Setting default shell============================================"
chsh -s $(which zsh)

echo "=========================================================================================================="
echo "Setup complete! Next steps:"
echo "1. Restart your computer"
echo "2. Open Neovim and run :Mason to install formatters (black, prettier, stylua, clang-format)"
echo "3. Run :checkhealth in Neovim to verify all dependencies"
echo "=========================================================================================================="
