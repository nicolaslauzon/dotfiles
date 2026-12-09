if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

startup_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-startup"

source_cached() {
  local name=$1 stamps=$2
  shift 2
  local cache=$startup_cache_dir/$name.zsh stale=0 stamp
  [[ -s $cache ]] || stale=1
  for stamp in ${=stamps}; do [[ $stamp -nt $cache ]] && stale=1; done
  if (( stale )); then
    mkdir -p $startup_cache_dir
    "$@" >| $cache.$$ && mv -f $cache.$$ $cache
  fi
  source $cache
}

ros_env_delta() {
  env -i HOME=$HOME PATH=/usr/local/bin:/usr/bin:/bin zsh -fc '
    typeset -A before
    for kv in ${(f)"$(env)"}; do before[${kv%%=*}]=${kv#*=}; done
    source /opt/ros/jazzy/setup.zsh
    for kv in ${(f)"$(env)"}; do
      k=${kv%%=*} v=${kv#*=} old=${before[$k]}
      [[ $k == (_|PWD|OLDPWD|SHLVL) || $v == $old ]] && continue
      if [[ -n $old && $v == *:$old ]]; then
        print -r -- "export $k=${(q)${v%:$old}}\${$k:+:\$$k}"
      elif [[ $v == /* ]]; then
        print -r -- "export $k=${(q)v}\${$k:+:\$$k}"
      else
        print -r -- "export $k=${(q)v}"
      fi
    done'
}

nvm_default_env() {
  zsh -fc '
    source $NVM_DIR/nvm.sh --no-use
    local version=$(nvm_version default)
    local root=$NVM_DIR/versions/node/$version
    print -r -- "export PATH=${(q)root}/bin:\$PATH NVM_BIN=${(q)root}/bin NVM_INC=${(q)root}/include/node"'
}
# User config
alias cbt='colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release -DCMAKE_EXPORT_COMPILE_COMMANDS=1 --cmake-force-configure --symlink-install --parallel-workers $(nproc)'
alias cbs='colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release -DCMAKE_EXPORT_COMPILE_COMMANDS=1 --cmake-force-configure --symlink-install --packages-select --parallel-workers $(nproc)'
alias foxgluvv='ros2 launch foxglove_bridge foxglove_bridge_launch.xml'

export CXX=clang++
export CC=clang
export TERM=xterm-256color

navigathor() {
    local dir=$(find "$HOME/vaul" "$HOME/norlab" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | fzf)
    [[ -n "$dir" ]] && cd "$dir"
}
bindkey -s '^f' 'navigathor\n'

alias vim="nvim"
alias z="zoxide"
alias lzg="lazygit"
alias vaul_nas="sudo mount -t cifs //192.168.1.1/vaul-nas /mnt/nas -o gid=$GID,uid=$UID,vers=1.0,credentials=$HOME/.config/nas-credentials/vaul-nas"
alias bigfoot='sudo mount -t cifs "//nas-bigfoot.norlab.ulaval.ca/Deployments" "/mnt/bigfoot" -o credentials=$HOME/.config/nas-credentials/bigfoot,iocharset=utf8,file_mode=0777,dir_mode=0777,nounix'
alias guy='sudo mount -t cifs "//132.203.92.69:50900/home" "/mnt/nas" -o credentials=$HOME/.config/nas-credentials/guy,iocharset=utf8,file_mode=0777,dir_mode=0777,nounix'
lab() { ~/.screenlayout/lab.sh && autorandr --save lab --force >/dev/null 2>&1 && autorandr --load lab >/dev/null 2>&1; }
alias default='autorandr --load default >/dev/null 2>&1'
alias home='~/.screenlayout/home.sh'


# powerlevel10k

ZSH_THEME="powerlevel10k/powerlevel10k"
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# oh-my-zsh
fpath+=(/home/nicolas-lauzon/.local/share/zsh/site-functions)
export ZSH="$HOME/.oh-my-zsh"
plugins=(git zsh-autosuggestions)
source $ZSH/oh-my-zsh.sh

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
source_cached pyenv "$PYENV_ROOT/libexec/pyenv-init" pyenv init - --no-rehash zsh


# ROS 2: loaded on first use of a ROS command, or by typing "ros", so other terminals keep a clean PYTHONPATH
ros() {
  unfunction ros2 colcon rviz2 rqt gz 2>/dev/null
  [[ :$AMENT_PREFIX_PATH: == *:/opt/ros/jazzy:* ]] || source_cached ros-jazzy-env /opt/ros/jazzy/share/ament_index/resource_index/packages ros_env_delta
  source_cached argcomplete-ros2 /opt/ros/jazzy/bin/ros2 register-python-argcomplete ros2
  source_cached argcomplete-colcon /usr/bin/colcon register-python-argcomplete colcon
}
for _ros_cmd in ros2 colcon rviz2 rqt gz; do
  eval "$_ros_cmd() { ros; $_ros_cmd \"\$@\" }"
done
unset _ros_cmd

alias configurathor="env XDG_CURRENT_DESKTOP=GNOME gnome-control-center"
alias white="set-theme light"
alias light="set-theme light"
alias dark="set-theme dark"
 
if [ -z "$SSH_AUTH_SOCK" ]; then
   # Check for a currently running instance of the agent
   RUNNING_AGENT="`ps -ax | grep 'ssh-agent -s' | grep -v grep | wc -l | tr -d '[:space:]'`"
   if [ "$RUNNING_AGENT" = "0" ]; then
        # Launch a new instance of the agent
        ssh-agent -s &> $HOME/.ssh/ssh-agent
   fi
   eval `cat $HOME/.ssh/ssh-agent` > /dev/null
   ssh-add $HOME/.ssh/id_ed25519 2> /dev/null
fi


export NVM_DIR="$HOME/.nvm"
source_cached nvm-default "$NVM_DIR/alias/default $NVM_DIR/alias/lts $NVM_DIR/versions/node" nvm_default_env
nvm() {
  unfunction nvm
  source "$NVM_DIR/nvm.sh" --no-use
  nvm "$@"
}
source "$NVM_DIR/bash_completion"

. "$HOME/.cargo/env"

export PATH="$HOME/.deno/bin:$PATH"
export ROS_DOMAIN_ID=9



export CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=1

# pnpm
export PNPM_HOME="/home/nicolas-lauzon/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# opencode
export PATH=/home/nicolas-lauzon/.opencode/bin:$PATH

alias c=claude
