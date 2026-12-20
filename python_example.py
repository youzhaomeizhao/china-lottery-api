# -*- coding: utf-8 -*-
"""中国彩票开奖数据 API - Python 调用示例

文档: https://www.qqcp.net/api-doc.html
"""

import json
import time
import urllib.request

BASE = "https://www.qqcp.net/api.php"


def latest(code, token="demo", timeout=10):
    """查询某一彩种的最新开奖结果。

    :param code: 彩种代码，如 bjpk10 / ssq / jnd28
    :return: dict(expect, numbers, time, timestamp) 或 None
    """
    url = "%s?name=%s&format=json&token=%s" % (BASE, code, token)
    with urllib.request.urlopen(url, timeout=timeout) as resp:
        payload = json.loads(resp.read().decode("utf-8"))
    if not payload.get("data"):
        return None
    row = payload["data"][0]
    return {
        "expect": row["expect"],
        "numbers": row["opencode"].split(","),
        "time": row["opentime"],
        "timestamp": int(row["opentimestamp"]),
    }


def watch(codes, interval=30):
    """轮询多个彩种，仅在期号变化时输出。"""
    seen = {}
    while True:
        for code in codes:
            try:
                data = latest(code)
            except Exception as exc:
                print("[%s] 请求失败: %s" % (code, exc))
                continue
            if not data:
                continue
            if seen.get(code) != data["expect"]:
                seen[code] = data["expect"]
                print("%s 第 %s 期 -> %s (%s)" % (
                    code, data["expect"], " ".join(data["numbers"]), data["time"]))
        time.sleep(interval)


if __name__ == "__main__":
    for c in ("bjpk10", "ssq", "jnd28"):
        print(latest(c))
