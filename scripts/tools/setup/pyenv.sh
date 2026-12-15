#!/usr/bin/env zsh
set -e

# Clone pyenv
if [ ! -d ~/.pyenv ]; then
  git clone https://github.com/yyuu/pyenv.git ~/.pyenv
fi

# Force loading for now
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"
eval "$(pyenv init -)"

# Update pyenv
cd $(pyenv root)
git pull

# Install python
pyenv install --skip-existing 3.11
pyenv global 3.11

# Install packages
uv pip install --system -U \
  pip \
  pudb \
  neovim \
  python-lsp-server \
  rich-tables \
  huggingface_hub

if [[ $OSTYPE == darwin* ]]; then
  uv pip install --system pyobjc-framework-Quartz
fi
