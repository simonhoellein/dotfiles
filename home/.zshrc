# Secrets and machine-local environment (not tracked in dotfiles)
[[ -r ~/.config/secrets/env ]] && source ~/.config/secrets/env

# Export for gpg signing
export GPG_TTY=$(tty)

# Paths for Snap
PATH=$PATH:/snap/bin
PATH=$PATH:~/.local/bin
PATH=$PATH:/usr/local/go/bin
PATH=$PATH:~/.cargo/bin

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# GO
export GOPATH=$HOME/go

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Update behavior of omz
zstyle ':omz:update' mode auto      # update automatically without asking

ZSH_THEME="powerlevel10k/powerlevel10k"

# OMZ Options
CASE_SENSITIVE="false"
DISABLE_MAGIC_FUNCTIONS="false"
DISABLE_LS_COLORS="false"
DISABLE_AUTO_TITLE="false"
ENABLE_CORRECTION="false"

# display red dots whilst waiting for completion.
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="false"

# Plugins
plugins=(git zsh-syntax-highlighting zsh-autosuggestions docker docker-compose sudo web-search copyfile dirhistory jsontools kubectl emoji encode64 history ollama)

source $ZSH/oh-my-zsh.sh

# User configuration

# ALIAS-Config
alias ls='eza --group-directories-first --icons' 
alias tf='terraform'
alias tw='timew'
alias rufus='caligula'
alias k='kubectl'
alias archnews='informant'

alias createdockerctrl='docker run -d -p 8822:22 -e OPS_UID=1001 -e SSH_AUTHORIZED_KEYS="$(cat ~/.ssh/id_rsa.pub)" -v ~/git/ish:/mnt/git --name ctrl --hostname ctrl registry.intershop.de/engcloudopsteam/azure/control-machine:latest'
alias godockerctrl="docker container start ctrl; sleep 1;docker cp ~/.bashrc ctrl:/home/ops/.bashrc;docker cp ~/.screenrc ctrl:/home/ops/.screenrc;docker cp ~/.gitconfig ctrl:/home/ops/.gitconfig;docker cp ~/.vault_pass.txt ctrl:/home/ops/.vault_pass.txt;ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -A -p 8822 ops@localhost -t 'cd /mnt/git; bash -l'"

# export LANG=C.UTF-8

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='vim'
fi

# Compilation flags
export ARCHFLAGS="-arch x86_64"


# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

ZLE_RPROMPT_INDENT=0


# --- SMB helpers for hddfiles.net.shoellein.de ---
alias smbls='smbclient -L //hddfiles.net.shoellein.de -A /home/shoellein/.smbcreds'
smbcd() {
  local share="${1:?usage: smbcd <share>}"
  smbclient "//hddfiles.net.shoellein.de/$share" -A /home/shoellein/.smbcreds
}
