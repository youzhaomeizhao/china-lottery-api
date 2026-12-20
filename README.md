# 中国彩票开奖数据 API 示例

[qqcp.net](https://www.qqcp.net/) 彩票开奖数据接口的调用示例与说明。统一 HTTP 入口，覆盖 300+ 彩种，JSON 返回，开奖后秒级同步。

完整文档：**https://www.qqcp.net/api-doc.html**

## 接口

```
GET https://www.qqcp.net/api.php
```

| 参数 | 必填 | 类型 | 说明 |
| --- | --- | --- | --- |
| `name` | 是 | string | 彩种代码，如 `bjpk10`、`ssq`、`jnd28` |
| `format` | 否 | string | `json`（默认）或 `jsonp` |
| `token` | 否 | string | 调用方标识，用于统计来源，可填任意非空字符串 |

## 返回结构

```json
{
  "rows": 1,
  "code": "bj28",
  "data": [
    {
      "expect": "1426462",
      "opencode": "3,4,3",
      "opentime": "2026-12-20 18:00:00",
      "opentimestamp": "1797760800"
    }
  ]
}
```

| 字段 | 说明 |
| --- | --- |
| `rows` | 本次返回条数，通常为 1 |
| `code` | 与请求 `name` 一致 |
| `data[].expect` | 期号 |
| `data[].opencode` | 开奖号码，逗号分隔 |
| `data[].opentime` | 开奖时间，北京时间 |
| `data[].opentimestamp` | Unix 时间戳（秒） |

## 调用示例

- Python：[`examples/python_example.py`](examples/python_example.py)
- JavaScript：[`examples/javascript_example.js`](examples/javascript_example.js)
- cURL：[`examples/curl_example.sh`](examples/curl_example.sh)

## 常用彩种代码

| 代码 | 彩种 | 代码 | 彩种 |
| --- | --- | --- | --- |
| `ssq` | 福彩双色球 | `bjpk10` | 北京赛车 PK10 |
| `fc3d` | 福彩3D | `xyft` | 幸运飞艇 |
| `qlc` | 福彩七乐彩 | `cqssc` | 重庆时时彩 |
| `dlt` | 体彩大乐透 | `jsks` | 江苏快三 |
| `pls` | 体彩排列三 | `hgks` | 韩国快三 |
| `plw` | 体彩排列五 | `bjkeno` | 北京快乐8 |
| `qxc` | 体彩七星彩 | `hk6` | 香港六合彩 |
| `jnd28` | 加拿大28 | `azxy28` | 澳洲幸运28 |

完整彩种列表与参数说明见 [接口文档](https://www.qqcp.net/api-doc.html)。

## 使用建议

- 开奖数据在开奖后不会变更，建议本地缓存最近一期，通过对比 `expect` 期号判断是否有新数据，而不是高频轮询。
- 批量拉取多个彩种时控制并发（建议不超过 5 并发，间隔 200ms）。
- 部分彩种有停盘时段（如部分快三 16:30 后停开），此时返回空数组属正常，请做好兜底。

## 数据来源与免责

数据来源于各彩种官方开奖公告及公开数据源，本仓库仅做统一聚合与格式标准化，不改变原始开奖结果。官方彩票数据以官方公告为准。接口供学习、研究与数据展示使用。

## License

MIT
