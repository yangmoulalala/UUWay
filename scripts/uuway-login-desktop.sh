#!/usr/bin/env bash
# Open UU's login window from a desktop launcher without a terminal window.
#
# Same flow as uuway-login.sh, but runs detached: progress goes to a log file
# instead of the terminal, and a desktop notification reports the result.
set -Eeuo pipefail

root="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/uurb"
log="$state_dir/uuway-login.log"
bridge=uu-native-bridge.service
pattern='login-support[\\/]bootstrap\.exe'
stopped=0

mkdir -p "$state_dir"
exec >>"$log" 2>&1

notify() {
    command -v notify-send >/dev/null 2>&1 || return 0
    notify-send --app-name="UU远程" --icon=024B_GameViewer.0 "$@" >/dev/null 2>&1 || true
}

echo "===== $(date '+%F %T') 启动 UU 登录窗口"

restore_bridge() {
    (( stopped )) || return 0
    if pgrep -f "$pattern" >/dev/null 2>&1; then
        echo "UU 仍在运行；完全退出 UU 后再执行：systemctl --user start $bridge"
        notify "UU 仍在运行" "完全退出 UU 后 UUWay 桥接会自动恢复；否则执行：systemctl --user start $bridge"
        return 0
    fi
    echo "重新启动 UUWay 桥接服务…"
    systemctl --user start "$bridge" 2>/dev/null || true
}
trap restore_bridge EXIT

if systemctl --user is-active --quiet "$bridge"; then
    echo "停止 UUWay 桥接服务（正在进行的远程会话会断开）…"
    notify "正在打开 UU 登录窗口" "已暂停 UUWay 桥接服务，退出 UU 后会自动恢复"
    systemctl --user stop "$bridge"
    stopped=1
fi

/usr/bin/python3 "$root/scripts/uuway_cli.py" open

# open_uu launches the bootstrap detached; wait for it to appear, then for the
# user to log in and fully quit UU.
for _ in $(seq 1 60); do
    if pgrep -f "$pattern" >/dev/null 2>&1; then break; fi
    sleep 0.5
done
while pgrep -f "$pattern" >/dev/null 2>&1; do
    sleep 2
done
