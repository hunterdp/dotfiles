# Get the aliases and functions
if [ -f ~/.bashrc ]; then
. ~/.bashrc
fi

# Add user private bin if present
if [ -d "$HOME/.local/bin" ]; then
export PATH="$HOME/.local/bin:$PATH"
fi
