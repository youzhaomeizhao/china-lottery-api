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

echo "=== 最新 1 期（p=json）==="
curl -s "$BASE?token=$TOKEN&t=cqssc&limit=1&p=json" | python3 -m json.tool

echo "=== 取 5 期并只打印关键字段 ==="
# 注意：成功时 code 字段是彩种代码，不是状态码；要判断 data 是否存在
curl -s "$BASE?token=$TOKEN&t=cqssc&limit=5&p=json" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);rows=d.get("data") or [];print("rows=",len(rows));[print(r["expect"],r["opencode"],r["opentime"]) for r in rows]'

echo "=== 按日期取某天全部 ==="
curl -s "$BASE?token=$TOKEN&t=cqssc&p=json&date=20261220" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print("当天条数=",len(d.get("data") or []))'

echo "=== 一次取多个彩种 ==="
curl -s "$BASE?token=$TOKEN&t=jnd28,btc28&limit=2&p=json" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);[print(r["expect"],r["opencode"]) for r in (d.get("data") or [])]'

echo "=== p=json2（号码按位拆分）==="
curl -s "$BASE?token=$TOKEN&t=cqssc&limit=1&p=json2" | python3 -m json.tool

echo "=== p=txt（期号|号码|时间）==="
curl -s "$BASE?token=$TOKEN&t=cqssc&limit=3&p=txt"

echo "=== 查看限流响应头 ==="
curl -s -D - -o /dev/null "$BASE?token=$TOKEN&t=cqssc&limit=1&p=json" \
  | grep -iE 'x-ratelimit|x-limit|x-client-ip|retry-after'

echo "=== 错误返回样例（错误 token）==="
curl -s -o /dev/null -w "HTTP %{http_code}\n" "$BASE?token=invalid_token_demo&t=cqssc&p=json"
curl -s "$BASE?token=invalid_token_demo&t=cqssc&p=json"
