# Simple command aliases portable across Linux / *BSD / Tru64 UNIX
alias df='df -h'
case "$(uname -s)" in
    Linux)
        alias dh='df -h -x tmpfs'
        ;;
    OSF1)
        alias dh='df -h -t noprocfs'
        ;;
    *)
        alias dh='df -h'
        ;;
esac

alias v='vi'
if command -v vim >/dev/null 2>&1; then
    alias vi='vim'
    if command -v sudo >/dev/null 2>&1; then
        alias vis='sudo vim'
    fi
fi

alias lst='ls -tl'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Docker helpers (only when docker is installed; clear any legacy aliases first)
unalias dcu dcd dri 2>/dev/null || true
if command -v docker >/dev/null 2>&1; then
    function dcu { docker compose up "$@"; }
    function dcd { docker compose down "$@"; }
    function dri { docker run -it --entrypoint bash "$@"; }
    # alias for running ollama in a container. Note that the ollama container must already be up
    alias ollama='docker exec -it ollama ollama'
fi

# Aliases for using ipmitool
if command -v ipmitool >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    alias ipmitool='sudo ipmitool'
fi

# Open listening TCP ports (Linux/macOS lsof, Tru64 netstat fallback)
if command -v lsof >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    alias oports='sudo lsof -nP -iTCP -sTCP:LISTEN'
elif [ "$(uname -s)" = "OSF1" ]; then
    alias oports='/usr/sbin/netstat -an | grep LISTEN'
fi

# Aliases for ansible
if command -v ansible-playbook >/dev/null 2>&1; then
    alias ap='ansible-playbook'
fi
