# 中国彩票开奖数据 API 示例

[qqcp.net](https://www.qqcp.net/) 彩票开奖数据接口的调用示例与说明。统一 HTTP 入口，六种返回格式，可一次查询多个彩种。

完整文档：**https://www.qqcp.net/api-doc.html**

## 接口

```
GET https://api.qqcp.net/api
```

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `token` | 是 | 接口密钥，账户中心「接口管理」获取 |
| `t` | 是 | 彩种代码，逗号分隔可查多个，如 `jnd28,btc28`；填 `ping` 为自检 |
| `p` | 是 | `json`（默认）/ `json2` / `jsons` / `jsonp` / `xml` / `txt` |
| `limit` | 否 | 行数。查最新默认 5、上限 100；带 `date` 默认当天全部、上限 1440 |
| `date` | 否 | 按日期查，`2026-12-20` 或 `20261220` |

参数名不区分大小写。

## 返回结构（p=json）

```json
{
  "rows": 1,
  "code": "cqssc",
  "message": "接口说明文字",
  "data": [
    {
      "expect": "2026340",
      "opencode": "1,5,8",
      "opentime": "2026-12-20 20:15:00"
    }
  ]
}
```

| 字段 | 说明 |
| --- | --- |
| `rows` | 本次返回条数 |
| `code` | **彩种代码**（成功时），不是状态码 |
| `message` | 说明文字 |
| `data[].expect` | 开奖期号 |
| `data[].opencode` | 开奖号码，逗号分隔 |
| `data[].opentime` | 开奖时间 |

> **判断成功不要写 `if (json.code !== 0)`** — 成功时 `code` 是彩种代码字符串。看 HTTP 状态码是否为 200，或判断 `data` 是否为数组。只有失败时 `code` 才是数字错误码。

### 其他格式

| p | 结构 |
| --- | --- |
| `json2` | `[{"dataNum":"2026340","a":"01","b":"05","c":"08"}]`，号码按位拆成字母键 |
| `jsons` | `{"errorCode":0,"message":"...","result":{"businessCode":0,"data":[{"preDrawIssue","preDrawCode","preDrawTime"}]}}` |
| `jsonp` | `jsonpReturn({...})`，回调名固定 |
| `xml` | `<xml row="1" code="cqssc"><row expect="" opencode="" opentime=""/></xml>` |
| `txt` | 每行 `期号|号码|开奖时间` |

失败时返回 HTTP 状态码 + `{"code":数字错误码,"msg":"原因","data":null,"extra":{...}}`。

## 调用示例

- Python：[`python_example.py`](python_example.py)
- JavaScript：[`javascript_example.js`](javascript_example.js)
- cURL：[`curl_example.sh`](curl_example.sh)

三个示例都需要先把 `TOKEN` 换成你自己的 token。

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

彩种需在 token 下单独开通，未开通调用会返回 `1003`。

## 错误码

| HTTP | code | 含义 | 处理 |
| --- | --- | --- | --- |
| 400 | 1000 | 参数错误 | `token` 与 `t` 必填 |
| 401 | 1001 | token 无效 | 复制正确 token，注意别带空格 |
| 403 | 1002 | 账号禁用 | 联系客服 |
| 403 | 1003 | 彩种未授权 | 看 `extra.missing` |
| 403 | 1004 | 授权过期 | 续费后约 10 秒生效 |
| 403 | 1005 | IP 不在白名单 | 用 `extra.bind_url` 一键绑定 |
| 403 | 1006 | IP 白名单到期 | 续费或重新绑定 |
| 404 | 1008 | 彩种不存在 | 核对代码拼写 |
| 429 | 1007 | 请求过快 | 按 `Retry-After` 退避 |
| 410 | 1010 | 旧接口下线 | 改用 `/api` |

请按 `code` 判断，不要用 `msg` 文案做匹配。

## 限流

按 token + 彩种 + 调用 IP 独立计算，令牌桶每秒补 5 次、突发 10 次。超出返回 429 与 `Retry-After`。每个 token 每个彩种默认允许 3 个 IP。

响应头：`X-RateLimit-Limit`、`X-RateLimit-Remaining`、`X-RateLimit-Reset`、`X-Client-IP`、`X-Limit-Max`、`X-Limit-Applied`。

## 自检

不确定 token 状态时直接查：

```
https://api.qqcp.net/api?token=你的token&t=ping
```

返回 `{code:0, msg:"ok", data:{status, token, uid, client_ip, server_time, authorized, ips, latest, rate_limit}}`。

注意 ping 用 `msg` 字段，正常查询用 `message`，两者不通用。

## 使用建议

- 开奖后数据不再变更，建议本地缓存最近一期，比对 `expect` 期号判断是否有新数据，而不是高频轮询。
- 批量拉多个彩种用 `t=a,b,c` 一次取完，比逐个请求更省配额。
- 部分彩种有停盘时段，此时 `data` 为空属正常，做好兜底。
- 生产环境固定出口 IP，避免白名单频繁变动。

## 数据来源与免责

数据来源于各彩种官方开奖公告及公开数据源，本仓库仅做统一聚合与格式标准化，不改变原始开奖结果。官方彩票数据以官方公告为准。接口需付费开通，本仓库仅为调用示例。

## License

MIT
