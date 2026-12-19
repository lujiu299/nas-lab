#!/bin/bash
# check-nas.sh - NAS 日常巡检
HOST="${1:-192.168.5.18}"
PORT="${2:-5666}"
REPORT="/vol2/lab/w1/scripts/report.txt"
{
echo "===== NAS 巡检报告 ======"
echo "时间:$(date)"
echo
echo "---1.磁盘使用---"
df -h / /vol2
echo
echo "---2.Docker 服务---"
if systemctl is-active --quiet docker; then
echo "状态:运行中"
docker ps --format '{{.Names}} {{.Status}}'
else
echo "状态：未运行（异常！）"
fi
echo
echo "----3.web 服务----"
if curl -s -m 3 -o /dev/null "http://$HOST:$PORT"; then
echo "$HOST:$PORT 正常"
else
echo "$HOST:$PORT 无法访问，退出码 $?"
fi
echo
echo "---4.内存---"
free -h
echo "==== 报告结束==="
} | tee "$REPORT"
