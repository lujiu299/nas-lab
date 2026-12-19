#!/bin/bash
DIR="/vol2/lab/w1"
if [ -d "$DIR" ]; then
echo "目录存在：$DIR"
else
echo "目录不存在：$DIR"
fi
