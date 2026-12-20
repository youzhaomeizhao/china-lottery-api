// 中国彩票开奖数据 API - JavaScript 调用示例
// 文档: https://www.qqcp.net/api-doc.html

const BASE = 'https://www.qqcp.net/api.php';

async function latest(code, token = 'demo') {
  const url = `${BASE}?name=${encodeURIComponent(code)}&format=json&token=${token}`;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const json = await res.json();
  const row = json.data && json.data[0];
  if (!row) return null;
  return {
    expect: row.expect,
    numbers: row.opencode.split(','),
    time: row.opentime,
    timestamp: Number(row.opentimestamp),
  };
}

(async () => {
  for (const code of ['bjpk10', 'ssq', 'jnd28']) {
    try {
      console.log(code, await latest(code));
    } catch (e) {
      console.error(code, e.message);
    }
  }
})();

module.exports = { latest };
