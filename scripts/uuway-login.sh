#!/usr/bin/env bash
# Open UU's login window from a desktop launcher.
#
# The bridge keeps its own UU running inside an isolated display and UU is
# single-instance per Wine prefix, so a direct GameViewer.exe launch only hands
# off and exits. Stop the bridge, let `uuway open` stage and start the bootstrap
# login, then bring the bridge back once UU has been fully quit.
set -Eeuo pipefail

root="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/uurb"
bridge=uu-native-bridge.service
pattern='login-support[\\/]bootstrap\.exe'
stopped=0

restore_bridge() {
    (( stopped )) || return 0
    if pgrep -f "$pattern" >/dev/null 2>&1; then
        echo "UU 仍在运行；完全退出 UU 后再执行：systemctl --user start $bridge"
        return 0
    fi
    echo "重新启动 UUWay 桥接服务…"
    systemctl --user start "$bridge" 2>/dev/null || true
}
trap restore_bridge EXIT

if systemctl --user is-active --quiet "$bridge"; then
    echo "停止 UUWay 桥接服务（正在进行的远程会话会断开）…"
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
