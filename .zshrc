# fpath+=$HOME/.zsh/pure
autoload -U promptinit; promptinit
setopt AUTO_NAME_DIRS
# prompt pure
prompt_newline='%666v'
PROMPT=" $PROMPT"
# [ ! -d ~/.fzf-tab/ ] && git clone https://github.com/Aloxaf/fzf-tab ~/.fzf-tab
# source ~/.fzf-tab/fzf-tab.plugin.zsh
# zstyle ':fzf-tab:*' accept-line enter

if [[ "$OSTYPE" == darwin* ]]; then
  export PATH=$PATH:/opt/homebrew/opt/coreutils/libexec/gnubin
  export PATH=/usr/local/share/python:$PATH
  source /opt/homebrew/bin/virtualenvwrapper_lazy.sh
  export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
  export JAVA_HOME=/opt/homebrew/opt/openjdk@11/libexec/openjdk.jdk/Contents/Home
else
    # load custom dir colors (ignore 777 permissions for NTFS mounts)
    eval "$(dircolors ~/.dircolors)"
    export SUDO_ASKPASS=/usr/bin/ksshaskpass
    export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
fi
# case insensitive file matching
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# ZLE hooks for prompt's vi mode status
function zle-line-init zle-keymap-select {
  # Change the cursor style depending on keymap mode.
  case $KEYMAP {
    vicmd)
      printf '\e[0 q' # Box.
      ;;

    viins|main)
      printf '\e[6 q' # Vertical bar.
      ;;
    }
}
zle -N zle-line-init
zle -N zle-keymap-select

export ZSH=$HOME/.oh-my-zsh
export EDITOR=nvim
export VISUAL=nvim
export VAULT_ADDR="https://vault.secmet.co:8200"
export MANPAGER="nvim +Man!"
export GOPATH=$HOME/.go
export GOROOT=/usr/local/go
export KUBE_EDITOR=nvim
export FZF_DEFAULT_COMMAND='rg --files'
export ANDROID_SDK_ROOT='/opt/android-sdk'
export ANDROID_HOME='/opt/android-sdk'
export CHROME_EXECUTABLE=chromium
export PDM_IGNORE_SAVED_PYTHON=1
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$ANDROID_SDK_ROOT/platform-tools/
export PATH=$PATH:$ANDROID_SDK_ROOT/tools/bin/
export PATH=$PATH:$ANDROID_ROOT/emulator
export PATH=$PATH:$ANDROID_SDK_ROOT/tools/
export ANSIBLE_HASHI_VAULT_TOKEN_PATH=$HOME

# Python
export PYTHONWARNINGS="ignore:Unverified HTTPS request"
export WORKON_HOME=~/.virtualenvs

[ -f "/usr/bin/virtualenvwrapper_lazy.sh" ] && source /usr/bin/virtualenvwrapper_lazy.sh
[ -f "/usr/share/virtualenvwrapper/virtualenvwrapper_lazy.sh" ] && source /usr/share/virtualenvwrapper/virtualenvwrapper_lazy.sh
if [ -f "$HOME/.local/bin/virtualenvwrapper_lazy.sh" ]; then
  export VIRTUALENVWRAPPER_SCRIPT="$HOME/.local/bin/virtualenvwrapper.sh"
  source ~/.local/bin/virtualenvwrapper_lazy.sh
fi

export PYTHONBREAKPOINT="pudb.set_trace"
# Set TERM based on if in ssh connection
if [ -n "$SSH_CLIENT" ] || [ -n "$SSH_TTY" ]; then
  export TERM=xterm-256color
elif [ -n "$KITTY_WINDOW_ID" ]; then
  export TERM=xterm-kitty
fi
export JIRA_API_TOKEN=$(<~/git/codepaste/JiraToken)
export JIRA_API_USER=joshua.cold@securitymetrics.com
# export BW_CLIENTSECRET=$(cat ~/git/codepaste/BitwardenClientSecret)
export CR_PAT=$(<~/git/codepaste/GitHubContainerRegistryToken)
export BITBUCKET_TOKEN=$(<~/git/codepaste/BitBucketPat)

# let `time` command output in simple seconds
export TIMEFORMAT=%R

# Path updates
export PATH=$PATH:/bin/
export PATH=$PATH:$HOME/.local/share/bob/nvim-bin
export PATH=$PATH:$HOME/.emacs.d/bin
export PATH=$PATH:$HOME/apps/node_modules/bin
export PATH=$PATH:$HOME/.gem/ruby/3.0.0/bin
export PATH=$PATH:$HOME/apps/bin
export PATH=$PATH:$HOME.cargo/bin
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
export PATH=$PATH:./node_modules/.bin
export PATH=$PATH:/opt/flutter/bin
export PATH=$PATH:/opt/android-sdk/tools/bin
export PATH=$PATH:$HOME/.config/usr-scripts
export PATH=$PATH:$GOPATH/bin
export PATH=$GOROOT/bin:$PATH
export PATH=$PATH:$HOME/.local/bin
export PATH=$PATH:$HOME/.local/share/nvim/mason/bin
export PATH=$DOTNET_ROOT:$DOTNET_ROOT/tools:$PATH

[ -f " ~/.nix-profile/etc/profile.d/hm-session-vars.sh" ] && souce ~/.nix-profile/etc/profile.d/hm-session-vars.sh

# Source a command's output from a cache, regenerating it when missing or older than $2.
# Each subshell costs ~0.15s at startup on this Mac; `rm -rf ~/.cache/zsh` forces a refresh.
_zcache() {
  local f="$HOME/.cache/zsh/$1.zsh" dep=$2; shift 2
  if [[ ! -s $f || ( -n $dep && $dep -nt $f ) ]]; then
    mkdir -p "${f:h}" && "$@" >| "$f"
  fi
  source "$f"
}

# load custom dir colors (ignore 777 permissions for NTFS mounts)
_zcache dircolors ~/.dircolors dircolors ~/.dircolors

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
setopt BANG_HIST                 # Treat the '!' character specially during expansion.
setopt INC_APPEND_HISTORY        # Write to the history file immediately, not when the shell exits.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first when trimming history.
setopt HIST_IGNORE_DUPS          # Don't record an entry that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS      # Delete old recorded entry if new entry is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not display a line previously found.
setopt HIST_IGNORE_SPACE         # Don't record an entry starting with a space.
setopt HIST_SAVE_NO_DUPS         # Don't write duplicate entries in the history file.
setopt HIST_REDUCE_BLANKS        # Remove superfluous blanks before recording entry.
setopt HIST_VERIFY               # Don't execute immediately upon history expansion.

KEYTIMEOUT=1
bindkey -v

# load completions
autoload -Uz compinit
autoload -Uz bashcompinit
# Full compinit (with its security audit) only when the dump is missing or over a day old.
() {
  setopt local_options extended_glob
  local dump=${ZDOTDIR:-$HOME}/.zcompdump
  local -a stale=($dump(N.mh+24))
  if [[ ! -s $dump || ${#stale} -gt 0 ]]; then
    compinit
  else
    compinit -C
  fi
}
bashcompinit


alias genpass="openssl rand -base64 32"
alias ls="ls --color=auto"
alias sudo="sudo "
alias vim="nvim"
alias zshrc="nvim $HOME/.zshrc && source $HOME/.zshrc"
alias make="/usr/bin/make -j 8"
alias markdown-preview="grip -b "
alias vssh="ssh -o GlobalKnownHostsFile=/dev/null -o UserKnownHostsFile=/dev/null"
alias kdel="kubectl delete -f"
alias kcre="kubectl apply -f"
alias e="emacsclient"
alias k="kubectl"
alias kc="kconf"
alias kn="k_switch_namespace"
alias kp="kubectl get pods"
alias kw="kubectl get pods -w"
alias cat="bat -p --pager=never"
alias ssh="TERM=xterm-256color ssh"
alias ag="./ur || ansible-galaxy install -r ansible-requirements.yml -f"
alias ansible-update-hostsfile="sudo ansible-playbook  playbooks/hostsfile.yml"
alias mk="mkvirtualenv"
alias wk="workon"
alias dk="deactivate"
alias flow="./flow"
alias home-manager-upgrade="nix-channel --update && home-manager switch"
alias q='pi -p'
function p81dns {
    sudo resolvectl dns p81 10.29.10.2 ||
    sudo systemd-resolve --interface=p81 --set-dns 10.29.10.2 --set-dns 10.29.10.3 --set-domain secmet.co
}
alias vault_login="vault login -no-print -address ${VAULT_ADDR} -method oidc role=admin"
alias java_switch_version="sudo update-alternatives --config java"
alias less="less -R"
alias clipboard="xclip -selection clipboard"

function work(){
  ssh -t -Y joshua@joshua-work "$@"
}

# cd into first dir
alias cdf="cd "$(ls -d */|head -n 1)""
# bind to allow deletion after exiting normal mode vi
bindkey "^?" backward-delete-char
# Updates editor information when the keymap changes.

function diff_remote_files(){
  remote_file=""
  hosts=("${(@f)$(cat /etc/hosts | fzf -m | awk '{print $2}')}")
  file_prompt="Remote file?: "
  echo -n "${file_prompt}"
  echo
  vared remote_file
  vim_c_cmd=""
  remote_file_procs=""
  for host in "${hosts[@]}"; do
    remote_file_procs+="<(ssh ${host} \"sudo cat ${remote_file}\") "
    vim_c_cmd+="file ${host}-${remote_file} | wincmd l | "
  done

  eval "vimdiff ${remote_file_procs} -c '${vim_c_cmd}' -c 'colorscheme elflord' -c TOhtml"
}

function _notify(){
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "$1"
  elif command -v terminal-notifier >/dev/null 2>&1; then
    terminal-notifier -message "$1"
  else
    osascript -e "display notification \"$1\""
  fi
}

function toggle_lights(){
  # BSD sed needs an explicit backup suffix for -i; GNU sed does not accept one as a separate arg.
  if [[ "$OSTYPE" == darwin* ]]; then
    local -a sed_i=(sed -i '')
  else
    local -a sed_i=(sed -i)
  fi

  if [ -n "$CURRENT_KITTY_THEME" ]; then
    kitty +kitten themes --reload-in=all Kanagawa_dragon
    (
      {
        sleep 1
        "${sed_i[@]}" 's/^background.*/background #0a0c0f/g' $HOME/.config/kitty/current-theme.conf
      } &
    )
    export CURRENT_KITTY_THEME=
    _notify "Set theme to dark"
  else
    kitty +kitten themes --reload-in=all Kanagawa_light
    export CURRENT_KITTY_THEME=ON
    _notify "Set theme to light"
  fi
}

function git_merge(){
  branches=($( git for-each-ref --format="%(refname:short)" refs/heads/ | fzf -m))
  for branch in "${branches[@]}"; do
    git merge "$branch"
  done
}

function kubectl() {
    if ! type __start_kubectl >/dev/null 2>&1; then
        source <(command kubectl completion zsh)
    fi

    command kubectl "$@"
}

function aws() {
  complete -C $(command -v aws_completer) aws
  command aws "$@"
}

function helm() {
    if ! type __start_helm >/dev/null 2>&1; then
        source <(command helm completion zsh)
    fi

    command helm "$@"
}
function pacman-update-mirrors(){
  sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
  sudo reflector --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist
}

function cdg(){ cd $(git rev-parse --show-toplevel) }

function ascii(){
  file=$(ls /usr/share/figlet/fonts |
    fzf --preview "figlet -f {} ${1:-Moo}" )
  clear
  figlet -f $file ${*:-Moo}
}

git_hard_reset(){
  answer=""
  command=( "git" "reset" "--hard" "origin/$(git rev-parse --abbrev-ref HEAD)" )
  echo -n "Executing '${command}' are you sure? [y/N]"
  echo
  vared answer
  if [ "$answer" = "y" ]; then
    git fetch origin
    "${command[@]}"
  fi
}

function yu(){
  yadm status
  yadm pull
  yadm add -u
  yadm commit -m "update dotfiles from $(hostname)"
  yadm push
}

function searchGitHistory(){
  INITIAL_QUERY=""
  RG_PREFIX="git grep --column --color=always --threads 4"
  GIT_COMMITS=$(git rev-list --all | tr '\n' ' ')
  result=$(FZF_DEFAULT_COMMAND="$RG_PREFIX '$INITIAL_QUERY'" \
    fzf --bind "change:reload:$RG_PREFIX '{q}' ${GIT_COMMITS} | tr -s ' ' || true" \
    --preview 'echo {} | cut -d ":" -f 1 | xargs -I% git log -n 1 %; echo;echo; echo {} | cut -d ":" -f 4- | sed "s/^ *//g" ' \
    --preview-window up,20,border-horizontal \
    --ansi --disabled --query "$INITIAL_QUERY" )
  result=$(echo "$result" | cut -d ":" -f 4- | sed "s/^ *//g")
  echo "$result"
  echo "$result" | xclip -selection c
}

function grep-all(){
  grep --color=always -z $1 $2
}

function notes(){
  command cat $(readlink -f $(find ~/git/codepaste -not -path '*/\.*' -type f | \
    fzf --preview "cat {}" ))
}

function klog(){
  deployment=("$(k get deployments.apps -o custom-columns=:metadata.name | sed '/^$/d' | fzf)")
  if [ -n "$deployment" ];then
    kubectl logs deployments/${deployment} -f
  fi
}

function ssha(){
  eval "$(ssh-agent)"
  keys=("${(@f)$( grep -lR "PRIVATE" ~/.ssh | sort -u | fzf -m )}")
  for k in "${keys[@]}"; do
    ssh-add "$k"
  done
  if [ -f "ansible.cfg" ]; then
    if [ -n "$VIRTUAL_ENV" ]; then
      deactivate
    fi
    workon ansible
  fi
}

function kconf(){
  found_config=$(readlink -f $(ls ~/.kube/*.y*ml | fzf))
  export KUBECONFIG=$found_config
  zle reset-prompt
}

function ksample(){
  if [ -z "$KUBECONFIG" ]; then
    export KUBECONFIG=~/.kube/devops.yml
  fi
  crd=$(kubectl get crd --no-headers | awk '{print $1}' | fzf)
  if [ -z $crd ]; then
    return
  fi
  cty generate -c <(kubectl get crd "$crd" -o yaml) -s | vim -c 'set filetype=yaml' -
}

function k_switch_namespace(){
  namespace=$(k get ns --no-headers | awk '{print $1}' | fzf)
  if [ -n "${namespace}" ]; then
    kubectl config set-context --current --namespace="${namespace}"
    zle reset-prompt
  fi
}

function git_clean_up_dangling_branches(){
  git branch --merged | grep -Pv "^(\*|\+|master)" | xargs git branch -D || true
}

function git_clean_up_non_remote_branches(){
  git branch --format "%(refname:short) %(upstream)" | \
    awk '{if (!$2) print $1;}' | \
    grep -Pv "^(\*|\+|master)" | \
    rev | cut -d '/' -f1 | rev | \
    xargs git branch -D || true
}

function vgit(){
 found_path=$(readlink -f $(find ~/git \
   -not -path '*/\.*' \
   -not -path '*/\node_modules*' \
   -not -path '*/\target*' \
   -not -path '*/\build*' \
   -not -path '*/\bin*' \
   -not -path '*/\root*' \
   -type f  -prune | fzf -m))
    [ ! -z $found_path ] && nvim $(echo "$found_path" | tr "\n" " ")
}

typeset -g CGIT_FRECENCY_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/cgit_frecency"

# Record/bump a visit. Format per line: rank|last_epoch|path
# NOTE: local var is named repo_path, not path -- `path` is zsh's special
# array tied to $PATH, and shadowing it breaks command lookup in this scope.
function _cgit_frecency_touch(){
  local repo_path="$1"
  local now=$EPOCHSECONDS
  [[ -n "$now" ]] || now=$(date +%s)
  mkdir -p "${CGIT_FRECENCY_FILE:h}" 2>/dev/null
  [[ -f "$CGIT_FRECENCY_FILE" ]] || : > "$CGIT_FRECENCY_FILE"
  awk -v path="$repo_path" -v now="$now" -F'|' '
    BEGIN { OFS="|"; found=0 }
    $3 == path { print $1+1, now, path; found=1; next }
    NF == 3    { print }
    END        { if (!found) print 1, now, path }
  ' "$CGIT_FRECENCY_FILE" | sort -t'|' -k1,1 -rn | head -n 500 > "${CGIT_FRECENCY_FILE}.tmp" \
    && mv "${CGIT_FRECENCY_FILE}.tmp" "$CGIT_FRECENCY_FILE"
}

# Print known paths ranked by frecency (rank decayed by recency), highest first.
function _cgit_frecency_sorted(){
  [[ -f "$CGIT_FRECENCY_FILE" ]] || return 0
  local now=$EPOCHSECONDS
  [[ -n "$now" ]] || now=$(date +%s)
  awk -v now="$now" -F'|' '
    NF == 3 {
      rank = $1; t = $2; path = $3
      dx = now - t
      if      (dx < 3600)   score = rank * 4
      else if (dx < 86400)  score = rank * 2
      else if (dx < 604800) score = rank / 2
      else                  score = rank / 4
      print score "|" path
    }
  ' "$CGIT_FRECENCY_FILE" | sort -t'|' -k1,1 -rn | cut -d'|' -f2-
}

function cgit(){
  local cmd=${FZF_ALT_C_COMMAND:-"fd --search-path $HOME/git --glob '*.git' --no-ignore-vcs --hidden --prune --exec dirname {}"}
  setopt localoptions pipefail no_aliases 2> /dev/null

  # fzf runs the source itself so it kills fd on exit; piping into fzf made $(...) wait for the full scan.
  # fzf only uses FZF_DEFAULT_COMMAND when stdin is a tty, and ZLE widgets don't provide one, hence </dev/tty.
  local dir="$(
    CGIT_RECENT="$(_cgit_frecency_sorted)" \
    FZF_DEFAULT_COMMAND="{ [ -n \"\$CGIT_RECENT\" ] && printf '%s\n' \"\$CGIT_RECENT\"; $cmd; } | awk '!seen[\$0]++'" \
    FZF_DEFAULT_OPTS="--height ${FZF_TMUX_HEIGHT:-40%} --preview='cd {}; git symbolic-ref -q --short HEAD || git describe --tags --exact-match' --reverse --preview-window up,1,border-horizontal $FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS" $(__fzfcmd) +m < /dev/tty
  )"
  if [[ -z "$dir" ]]; then
    zle redisplay
    return 0
  fi
  [[ -d "$dir" ]] && _cgit_frecency_touch "$dir"
  zle push-line # Clear buffer. Auto-restored on next prompt.
  BUFFER="cd ${(q)dir}"

  zle accept-line
  local ret=$?
  unset dir # ensure this doesn't end up appearing in prompt expansion
  zle reset-prompt
  return $ret
}

function git_branch(){
  local selected_line branch worktree
  # git branch prefixes each line with two marker columns ("* " current, "+ " other worktree).
  selected_line="$(git branch -a -q | fzf  -0 --bind 'ctrl-b:reload(git fetch origin; git branch -a -q)' | cut -c3- | awk '{print $1}')"

  if [ ! -z "$selected_line" ];then
    branch="${selected_line#remotes/origin/}"
    worktree="$(git worktree list --porcelain | awk -v ref="branch refs/heads/$branch" '/^worktree /{p=substr($0,10)} $0==ref{print p}')"
    if [ -n "$worktree" ]; then
      cd "$worktree"
    else
      git checkout -q "${selected_line#remotes/}"
      git switch "$branch"
    fi
    git pull
  fi
  zle push-line
  zle accept-line
  zle reset-prompt
  return 0
}

function _new_jira_issue(){
  cd ~/git/github/devops-scripts/jira/
  [ -f ".venv/bin/activate" ] && source .venv/bin/activate
# source .venv/bin/activate  # commented out by conda initialize
  vim tickets.yaml
}

function new_jira_branch(){
  local chdir=$(new_jira_branch.sh)
  if [ -n "$chdir" ]; then
    cd "$chdir" || exit 1
  fi
}

function prometheus_unhealthy_targets(){
  if [ "$1" = "-j" ];then
    prom_ip="$(dig +short $(echo "$2" | cut -d '/' -f3 | cut -d ':' -f1 ))"
    [ -z "$prom_ip" ] && prom_ip=$2
    curl -k -s "$2/api/v1/targets" | jq --arg status "${3:-down}"  --arg prom_ip "${prom_ip}" -r '.data.activeTargets[] | select(.health == $status) | [$prom_ip, "=>", .labels.instance, .labels.job] | @tsv'
  elif [ "$1" = "-u" ];then
    prom_ip="$(dig +short $(echo "$2" | cut -d '/' -f3 | cut -d ':' -f1 ))"
    [ -z "$prom_ip" ] && prom_ip=$2
    curl -k -s "$2/api/v1/targets" | jq --arg status "${3:-down}"  --arg prom_ip "${prom_ip}" -r '.data.activeTargets[] | select(.health == $status) | [$prom_ip, "=>", .scrapeUrl] | @tsv'
  else
    prom_ip="$(dig +short $(echo "$1" | cut -d '/' -f3 | cut -d ':' -f1 ))"
    [ -z "$prom_ip" ] && prom_ip=$1
    curl -k -s "$1/api/v1/targets" | jq --arg status "${2:-down}" --arg prom_ip "${prom_ip}" -r '.data.activeTargets[] | select(.health == $status) | [$prom_ip, "=>", .labels.instance] | @tsv'
  fi
}

function prometheus_firing_alerts(){
  curl -s "$1/api/v1/alerts" | jq -r '.data.alerts[] | select(.state == "firing") | .labels | [.hostname, .instance] | @tsv'
}


function hosts(){
  cat /etc/hosts | fzf -m
}
# Best freaking function to select multiple ssh hosts
# and start a kitty term with ssh to each
function fast_ssh(){
  hosts=("${(@f)$(cat /etc/hosts | fzf -m | awk '{print $2}')}")
  pos=$(( ${#hosts[*]} ))
  last=${hosts[$pos]}

  for host in "${hosts[@]}"; do
    command=()
    if nmcli c show | grep p81 > /dev/null; then
      command=("work")
    fi

    command+=(ssh "$host")
    # add to history
    print -s "${command[@]}"
    if [[ $host == $last ]]; then
      tput reset
      TERM=xterm-256color ${command[*]} </dev/tty
      zle redisplay
    else
      kitty --detach zsh -c "TERM=xterm-256color ${command[*]}"
    fi
  done
}

function fast_ssh_broadcast(){
  hosts=("${(@f)$(cat /etc/hosts | fzf -m | awk '{print $2}')}")
  pos=$(( ${#hosts[*]} ))
  last=${hosts[$pos]}

  kitty @ goto-layout grid
  for host in "${hosts[@]}"; do
    command=()
    if nmcli c show | grep p81 > /dev/null; then
      command=("work" ${command[@]})
    fi
    command+=(ssh "$host")
    window_id=$(kitty @ new-window --title)
    kitty @ send-text  -m "id:$window_id" ${command[@]}
  done
  kitty @ focus-window -m id:1
  if [[ ${#hosts[@]} = 2 ]]; then
    kitty @ resize-window -m id:1 -i -50
  fi
  kitty +kitten broadcast --hide-input-toggle="Ctrl+Enter"

}

function _nvm_setup() {
  if [ -z "$NVM_DIR" ]; then
    if [ -d "/usr/share/nvm" ]; then
      export NVM_DIR="$HOME/.nvm"
      _nvm_source="/usr/share/nvm/nvm.sh"
      _nvm_completion="/usr/share/nvm/bash_completion"
      _nvm_exec="/usr/share/nvm/install-nvm-exec"
    elif [ -d "$HOME/.nvm" ]; then
      export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${XDG_CONFIG_HOME}/nvm")"
      _nvm_source="$NVM_DIR/nvm.sh"
    elif [ -n "${XDG_CONFIG_HOME-}" ] && [ -d "$XDG_CONFIG_HOME/nvm" ]; then
      export NVM_DIR="$XDG_CONFIG_HOME/nvm"
      _nvm_source="$NVM_DIR/nvm.sh"
    fi
  else
    _nvm_source="$NVM_DIR/nvm.sh"
  fi

  if [ -s "${_nvm_source:-}" ]; then
    \. "$_nvm_source"
    [ -s "${_nvm_completion:-}" ] && \. "$_nvm_completion"
    [ -s "${_nvm_exec:-}" ] && \. "$_nvm_exec"
  fi

  unset _nvm_source _nvm_completion _nvm_exec
}

function nvm() {
  unset -f nvm
  _nvm_setup
  if typeset -f nvm >/dev/null; then
    nvm "$@"
  else
    echo "nvm is not installed" >&2
    return 127
  fi
}

if [ -z "$NVM_DIR" ]; then
  if [ -d "/usr/share/nvm" ]; then
    export NVM_DIR="$HOME/.nvm"
  elif [ -d "$HOME/.nvm" ]; then
    export NVM_DIR="$HOME/.nvm"
  elif [ -n "${XDG_CONFIG_HOME-}" ] && [ -d "$XDG_CONFIG_HOME/nvm" ]; then
    export NVM_DIR="$XDG_CONFIG_HOME/nvm"
  fi
fi

if [ -n "$NVM_DIR" ] && [ -f "$NVM_DIR/alias/default" ]; then
  _nvm_default="$(cat "$NVM_DIR/alias/default")"
  if [ -f "$NVM_DIR/alias/$_nvm_default" ]; then
    _nvm_default="$(cat "$NVM_DIR/alias/$_nvm_default")"
  fi
  if [ -d "$NVM_DIR/versions/node/$_nvm_default/bin" ]; then
    export PATH="$NVM_DIR/versions/node/$_nvm_default/bin:$PATH"
  fi
  unset _nvm_default
fi

function _nvm_lazy_load() {
  if [ -n "${_NVM_LAZY_LOADING-}" ]; then
    return 0
  fi
  if [ -n "${NVM_DIR-}" ] && command -v node >/dev/null 2>&1; then
    case "$(command -v node)" in
      "$NVM_DIR"/*) return 0 ;;
    esac
  fi
  _NVM_LAZY_LOADING=1
  _nvm_setup
  nvm use --silent default >/dev/null 2>&1 || nvm use --silent node >/dev/null 2>&1
  unset _NVM_LAZY_LOADING
}

function node() {
  if [ -n "${_NVM_LAZY_LOADING-}" ]; then
    command node "$@"
    return
  fi
  _nvm_lazy_load
  command node "$@"
}

function npm() {
  if [ -n "${_NVM_LAZY_LOADING-}" ]; then
    command npm "$@"
    return
  fi
  _nvm_lazy_load
  command npm "$@"
}

function npx() {
  if [ -n "${_NVM_LAZY_LOADING-}" ]; then
    command npx "$@"
    return
  fi
  _nvm_lazy_load
  command npx "$@"
}

function pi() {
  if [ -n "${_NVM_LAZY_LOADING-}" ]; then
    command pi "$@"
    return
  fi
  _nvm_lazy_load
  command pi "$@"
}


function geb() {
    git grep -E -n $1 | while IFS=: read i j k; do git blame -L $j,$j $i | cat; done
}

function sk(){
  screenkey -p fixed -g $(slop -n -f '%g') --opacity 0.2 -s small --compr-cnt 10 &
}

function totp(){
  code=$(oathtool -b --totp $(cat ~/git/codepaste/JumpcloudSSO))
  notify-send "$code"
  echo "$code" | xclip -selection clipboard
}

#reverse menu on shift-tab
bindkey '^[[Z' reverse-menu-complete

# enable calling of commands for completion
zstyle ':completion::complete:*:*:targets' call-command true

# . ~/.bash_completion


# user bindings
autoload edit-command-line; zle -N edit-command-line
bindkey -M vicmd 'V' edit-command-line

setopt noflowcontrol

zle -N fast_ssh
bindkey '^x' fast_ssh

zle -N fast_ssh_broadcast
bindkey '^z' fast_ssh_broadcast

bindkey -s '^j' 'new_jira_branch^M'

zle -N _new_jira_issue
bindkey '^u' _new_jira_issue

zle -N toggle_lights
bindkey '^t' toggle_lights

zle -N totp
bindkey '^y' totp

zle -N cgit
bindkey '^S' cgit

zle -N vgit
bindkey '^f' vgit

zle -N cgit
bindkey '^a' cgit

zle -N git_branch
bindkey '^b' git_branch

zle -N kconf
bindkey '^k' kconf

zle -N klog
bindkey '^l' klog

zle -N k_switch_namespace
bindkey '^n' k_switch_namespace

zstyle ':completion:*' menu select

# allow copy and pasting to xclip in vi-mode
function x11-clip-wrap-widgets() {
    # NB: Assume we are the first wrapper and that we only wrap native widgets
    # See zsh-autosuggestions.zsh for a more generic and more robust wrapper
    local copy_or_paste=$1
    shift

    for widget in $@; do
        # Ugh, zsh doesn't have closures
        if [[ $copy_or_paste == "copy" ]]; then
            eval "
            function _x11-clip-wrapped-$widget() {
                zle .$widget
                xclip -in -selection clipboard <<<\$CUTBUFFER
            }
            "
        else
            eval "
            function _x11-clip-wrapped-$widget() {
                CUTBUFFER=\$(xclip -out -selection clipboard)
                zle .$widget
            }
            "
        fi

        zle -N $widget _x11-clip-wrapped-$widget
    done
}


local copy_widgets=(
    vi-yank vi-yank-eol vi-delete vi-backward-kill-word vi-change-whole-line
)
local paste_widgets=(
    vi-put-{before,after}
)

# NB: can atm. only wrap native widgets
x11-clip-wrap-widgets copy $copy_widgets
x11-clip-wrap-widgets paste  $paste_widgets
# END vi-mode xclip copying and pasting
#
zmodload zsh/terminfo

function set_completion_indicator {
  echoti sc # save_cursor
  echoti cup $((LINES - 1)) $((COLUMNS - $#1)) # cursor_position
  echoti setaf $2 # set_foreground (color)
  printf %s $1
  echoti sgr 0 # exit_attribute_mode
  echoti rc # restore_cursor
  #sleep 1
}

completion_indicator_text='(completing)'
completion_indicator_color=3
function display_completion_indicator {
  compprefuncs+=(display_completion_indicator)
  set_completion_indicator $completion_indicator_text $completion_indicator_color
}

function hide_completion_indicator {
  comppostfuncs+=(hide_completion_indicator)
  # The completion code erases the indicator, so there's nothing to do.
}

compprefuncs+=(display_completion_indicator)
comppostfuncs+=(hide_completion_indicator)

source ~/.bash_completion

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /usr/bin/vault vault

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
if [ -f "$HOME/.nix-profile/share/fzf/key-bindings.zsh" ]; then
  source "$HOME/.nix-profile/share/fzf/key-bindings.zsh"
fi
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
_zcache starship /opt/homebrew/bin/starship starship init zsh --print-full-init

# Load flow bash completion

[ -f /etc/bash_completion.d/flow-completion ] && source /etc/bash_completion.d/flow-completion

# Auto connect to work computer over ssh if on the vpn
# if [[ "$(uname)" == "Darwin" ]]; then
#   if ifconfig -a | grep 10.200; then
#     work
#   fi
# # TODO account for non-macos
# fi
#
eval "$RUN"

# opencode
export PATH=/home/joshua/.opencode/bin:$PATH

# bun completions
[ -s "/home/joshua/.bun/_bun" ] && source "/home/joshua/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# pnpm
export PNPM_HOME="/home/joshua/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end


# Added by Antigravity CLI installer
export PATH="/home/joshua/.local/bin:$PATH"
