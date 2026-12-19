#!/bin/bash
HOST="${1:-192.168.5.18}"
PORT="${2:-5666}"
echo "正在测试：$HOST:$PORT"

if curl -s -m 3 -o /dev/null "http://$HOST:$PORT"; then
    echo "$HOST:$PORT 服务正常"
else
    echo "$HOST:$PORT 无法访问，退出码 $?"
fi
