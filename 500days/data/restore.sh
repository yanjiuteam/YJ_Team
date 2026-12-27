#!/bin/sh
# 把 data/ 下的账号与留言写回云端存储
# 用法：./restore.sh <账号库对象ID> <留言库对象ID>
set -e
A="$1"; N="$2"
DIR=$(cd "$(dirname "$0")" && pwd)
echo "写入账号库 $A ..."
curl -s -X PUT "https://api.restful-api.dev/objects/$A" -H 'Content-Type: application/json' \
  --data-binary @"$DIR/accounts.json" | head -c 300; echo
echo "写入留言库 $N ..."
curl -s -X PUT "https://api.restful-api.dev/objects/$N" -H 'Content-Type: application/json' \
  --data-binary @"$DIR/notes.json" | head -c 300; echo
echo "完成。记得把 code/500天庆典.html 里的 CLOUD_URL 和 NOTES_URL 改成对应对象地址。"
