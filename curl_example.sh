#!/usr/bin/env bash
# 中国彩票开奖数据 API - cURL 示例
# 文档: https://www.qqcp.net/api-doc.html
# 接口: https://api.qqcp.net/api
#
# 使用前把 TOKEN 换成你自己的接口密钥（账户中心「接口管理」获取）。

set -uo pipefail

BASE="https://api.qqcp.net/api"
TOKEN="你的token"

echo "=== 自检 token 状态 ==="
curl -s "$BASE?token=$TOKEN&t=ping" | python3 -m json.tool

echo "=== 最新 1 期 ==="
curl -s "$BASE?token=$TOKEN&t=cqssc&limit=1&p=json" | python3 -m json.tool

echo "=== 按日期取某天全部 ==="
curl -s "$BASE?token=$TOKEN&t=cqssc&p=json&date=20261220" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print("code=",d["code"],"rows=",len(d.get("data") or []))'

echo "=== 一次取多个彩种 ==="
curl -s "$BASE?token=$TOKEN&t=jnd28,btc28&limit=2&p=json" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);[print(r["number"],r["data"]) for r in (d.get("data") or [])]'

echo "=== 查看限流响应头 ==="
curl -s -D - -o /dev/null "$BASE?token=$TOKEN&t=cqssc&limit=1&p=json" \
  | grep -iE 'x-ratelimit|x-limit|x-client-ip|retry-after'
