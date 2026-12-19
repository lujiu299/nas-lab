#!/bin/bash
TARGET="$1"
echo "准备处理: $TARGET"
if [ -d $TARGET ]; then
echo "目录存在"
else
echo "目录不存在"
fi
