#!/bin/bash
DIR="/vol2/lab/w1"
FILE="$DIR/notes.txt"
echo "目录: $DIR"
echo "文件: $FILE"
if [ -f "$FILE" ]; then
echo "文件存在"
else
echo "文件不存在"
fi
