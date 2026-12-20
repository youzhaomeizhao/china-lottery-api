// 中国彩票开奖数据 API - JavaScript 调用示例
// 文档: https://www.qqcp.net/api-doc.html
// 接口: https://api.qqcp.net/api
//
// 使用前把 TOKEN 换成你自己的接口密钥（账户中心「接口管理」获取）。

const BASE = 'https://api.qqcp.net/api';
const TOKEN = '你的token';

/**
 * 查询开奖数据
 * @param {string} code  彩种代码，支持逗号分隔多个，如 'jnd28,btc28'
 * @param {object} opts  { limit, date, fmt }
 * @returns {Promise<Array<{issue:string,numbers:string[],time:string}>>}
 */
async function fetchDraws(code, opts = {}) {
  const { limit = 1, date = null, fmt = 'json' } = opts;
  const params = { token: TOKEN, t: code, p: fmt, limit: String(limit) };
  if (date) params.date = date;

  const res = await fetch(`${BASE}?${new URLSearchParams(params)}`);
  const json = await res.json();

  // 失败时返回 HTTP 4xx/429 + { code: 数字错误码, msg, extra }
  if (!res.ok) {
    throw new Error(`接口错误 ${json.code}: ${json.msg}`);
  }

  // 注意：成功时 json.code 是彩种代码，不是状态码，不能写 json.code !== 0
  return (json.data || []).map(row => ({
    issue: row.expect,
    numbers: row.opencode.split(','),
    time: row.opentime,
  }));
}

/** 自检 token：状态、已授权彩种、到期时间、绑定 IP、限流参数 */
async function ping() {
  const res = await fetch(`${BASE}?token=${encodeURIComponent(TOKEN)}&t=ping`);
  return res.json();
}

(async () => {
  // 先自检，确认 token 与授权状态
  // console.log(await ping());

  try {
    const rows = await fetchDraws('cqssc', { limit: 5 });
    rows.forEach(r => console.log(r.issue, r.time, r.numbers.join(' ')));
  } catch (e) {
    console.error(e.message);
  }

  // 一次取多个彩种
  try {
    const multi = await fetchDraws('jnd28,btc28', { limit: 2 });
    multi.forEach(r => console.log(r.issue, r.numbers.join(' ')));
  } catch (e) {
    console.error('批量查询失败:', e.message);
  }
})();

module.exports = { fetchDraws, ping };
