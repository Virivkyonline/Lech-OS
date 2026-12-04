#!/usr/bin/env bash
# User part (no sudo): install cl, claude-slucka, ~/.tmux.conf and the systemd user service, enable it.
# The sudo part (tmux, linger, no sleep) is tools/server/08-bez-monitora.sh.
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)
install -d "$HOME/bin" "$HOME/.config/systemd/user"
install -m 0755 "$D/cl" "$HOME/bin/cl"
install -m 0755 "$D/claude-slucka" "$HOME/bin/claude-slucka"
install -m 0755 "$D/claude-rc-slucka" "$HOME/bin/claude-rc-slucka"
install -m 0755 "$D/claude-rc-start" "$HOME/bin/claude-rc-start"
install -d "$HOME/.config/lech"
install -m 0644 "$D/rc-projekty" "$HOME/.config/lech/rc-projekty"
install -m 0644 "$D/../tmux/tmux.conf" "$HOME/.tmux.conf"
install -m 0644 "$D/claude-tmux.service" "$HOME/.config/systemd/user/claude-tmux.service"
install -m 0644 "$D/claude-rc.service" "$HOME/.config/systemd/user/claude-rc.service"
systemctl --user daemon-reload
systemctl --user enable claude-tmux.service claude-rc.service
echo "INSTALOVANE (spustenie: systemctl --user start claude-tmux, pripojenie: cl)"
