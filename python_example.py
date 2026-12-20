# -*- coding: utf-8 -*-
"""中国彩票开奖数据 API - Python 调用示例

文档: https://www.qqcp.net/api-doc.html
接口: https://api.qqcp.net/api

使用前把 TOKEN 换成你自己的接口密钥（账户中心「接口管理」获取）。
"""

import json
import urllib.error
import urllib.parse
import urllib.request

BASE = "https://api.qqcp.net/api"
TOKEN = "你的token"


def fetch(code, limit=1, date=None, fmt="json", timeout=10):
    """查询开奖数据，返回 [{issue, numbers, time}, ...]。

    :param code:  彩种代码，支持逗号分隔多个，如 "jnd28,btc28"
    :param limit: 返回行数（最新上限 100，按日期上限 1440）
    :param date:  按日期查询，格式 2026-12-20 或 20261220
    :param fmt:   json / json2 / jsons / jsonp / xml / txt
    """
    params = {"token": TOKEN, "t": code, "p": fmt, "limit": limit}
    if date:
        params["date"] = date
    url = BASE + "?" + urllib.parse.urlencode(params)

    try:
        with urllib.request.urlopen(url, timeout=timeout) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        # 失败时返回 {code: 数字错误码, msg: 原因, extra: {...}}
        err = json.loads(e.read().decode("utf-8"))
        raise RuntimeError("接口错误 %s: %s" % (err.get("code"), err.get("msg")))

    # 注意：成功时 payload["code"] 是彩种代码，不是状态码，不能拿它判断成功
    return [
        {
            "issue": row["expect"],
            "numbers": row["opencode"].split(","),
            "time": row["opentime"],
        }
        for row in (payload.get("data") or [])
    ]


def ping():
    """自检 token：状态、已授权彩种、到期时间、绑定 IP、限流参数。"""
    url = "%s?token=%s&t=ping" % (BASE, TOKEN)
    with urllib.request.urlopen(url, timeout=10) as resp:
        return json.loads(resp.read().decode("utf-8"))


if __name__ == "__main__":
    # 先自检，确认 token 与授权状态
    # print(ping())

    for row in fetch("cqssc", limit=5):
        print(row["issue"], row["time"], " ".join(row["numbers"]))

    # 一次取多个彩种
    try:
        for row in fetch("jnd28,btc28", limit=2):
            print(row["issue"], " ".join(row["numbers"]))
    except RuntimeError as exc:
        print("批量查询失败:", exc)
