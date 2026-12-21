// ============================================================================
// Visitor Log Receiver - zero dependencies, Node 18+
// Receives the silent visitor beacon from index.html and stores one JSON line
// per visit in visitors.jsonl. Serves a viewer at /view.
//
// Run:  node visitor_logger_server.js
// View: http://localhost:8787/view
// ============================================================================

const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 8787;
const LOG = path.join(__dirname, 'visitors.jsonl');
const TOKEN = process.env.LOG_TOKEN || ''; // optional: ?token=... on /view

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type'
};

function esc(s) {
  return String(s == null ? '' : s)
    .replace(/&/g, '&amp;').replace(/</g, '&lt;')
    .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

function readLog() {
  if (!fs.existsSync(LOG)) return [];
  return fs.readFileSync(LOG, 'utf8').split('\n')
    .filter(Boolean).map(function (l) {
      try { return JSON.parse(l); } catch (e) { return null; }
    }).filter(Boolean).reverse();
}

function viewer(rows) {
  const trs = rows.map(function (p) {
    return '<tr>' +
      '<td>' + esc(p.time || p.serverTime) + '</td>' +
      '<td>' + esc(p.realIp || p.ip) + '</td>' +
      '<td>' + esc(p.browser) + '</td>' +
      '<td>' + esc(p.os) + '</td>' +
      '<td>' + esc(p.language) + ' / ' + esc(p.timezone) + '</td>' +
      '<td>' + esc(p.screen) + '</td>' +
      '<td>' + esc(p.page) + '</td>' +
      '<td>' + esc(p.referrer || '-') + '</td>' +
      '<td>' + esc(p.id) + '</td>' +
      '</tr>';
  }).join('');

  return '<!doctype html><html lang="pt"><head><meta charset="utf-8">' +
    '<title>Visitor Log</title><style>' +
    'body{background:#070b14;color:#dbe7ff;font:13px/1.5 ui-monospace,monospace;margin:24px}' +
    'h1{color:#2bff88;font-size:18px}table{border-collapse:collapse;width:100%;margin-top:16px}' +
    'th,td{border:1px solid #16233d;padding:6px 8px;text-align:left;white-space:nowrap}' +
    'th{background:#0d1628;color:#00e5ff;position:sticky;top:0}' +
    'tr:nth-child(even){background:#0b1220}' +
    '</style></head><body>' +
    '<h1>VISITOR LOG - ' + rows.length + ' entries</h1>' +
    '<table><thead><tr><th>Time</th><th>IP</th><th>Browser</th><th>OS</th>' +
    '<th>Lang/TZ</th><th>Screen</th><th>Page</th><th>Referrer</th><th>ID</th>' +
    '</tr></thead><tbody>' + trs + '</tbody></table></body></html>';
}

http.createServer(function (req, res) {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, CORS);
    return res.end();
  }

  if (req.method === 'POST' && (req.url === '/log' || req.url === '/')) {
    var raw = '';
    req.on('data', function (c) {
      raw += c;
      if (raw.length > 1048576) req.destroy();
    });
    req.on('end', function () {
      try {
        var p = JSON.parse(raw);
        if (!p || typeof p !== 'object') throw new Error('bad payload');
        p.serverTime = new Date().toISOString();
        var xff = req.headers['x-forwarded-for'];
        p.realIp = (xff && String(xff).split(',')[0].trim()) ||
          (req.headers['x-real-ip']) ||
          (req.socket && req.socket.remoteAddress) || '';
        fs.appendFileSync(LOG, JSON.stringify(p) + '\n');
        res.writeHead(200, Object.assign({}, CORS, { 'Content-Type': 'application/json' }));
        res.end('{"ok":true}');
      } catch (e) {
        res.writeHead(400, Object.assign({}, CORS, { 'Content-Type': 'application/json' }));
        res.end('{"ok":false}');
      }
    });
    return;
  }

  if (req.method === 'GET' && req.url.indexOf('/view') === 0) {
    if (TOKEN && req.url.indexOf('token=' + TOKEN) === -1) {
      res.writeHead(403);
      return res.end('forbidden');
    }
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    return res.end(viewer(readLog()));
  }

  if (req.method === 'GET' && req.url === '/raw') {
    if (TOKEN && req.url.indexOf('token=' + TOKEN) === -1) {
      res.writeHead(403);
      return res.end('forbidden');
    }
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify(readLog(), null, 2));
  }

  res.writeHead(404);
  res.end('not found');
}).listen(PORT, function () {
  console.log('Visitor logger on http://localhost:' + PORT);
  console.log('Viewer: http://localhost:' + PORT + '/view');
  console.log('Log file: ' + LOG);
});
