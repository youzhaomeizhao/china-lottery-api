#!/usr/bin/env bash
# 中国彩票开奖数据 API - cURL 示例
# 文档: https://www.qqcp.net/api-doc.html

set -euo pipefail

BASE="https://www.qqcp.net/api.php"
TOKEN="demo"

# 单个彩种
curl -s "$BASE?name=bjpk10&format=json&token=$TOKEN" | python3 -m json.tool

# 批量查询多个彩种
for code in ssq fc3d dlt jnd28; do
  echo "--- $code ---"
  curl -s "$BASE?name=$code&format=json&token=$TOKEN" \
    | python3 -c 'import sys,json;d=json.load(sys.stdin);r=d["data"][0] if d.get("data") else None;print(d["code"], r["expect"] if r else "无数据", r["opencode"] if r else "")'
  sleep 0.3
done
