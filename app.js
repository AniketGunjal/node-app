const http = require('node:http');

function createServer() {
  return http.createServer((req, res) => {
    if (req.url === '/health' || req.url === '/healthz') {
      res.writeHead(200, { 'content-type': 'application/json' });
      return res.end(JSON.stringify({ status: 'ok' }));
    }
    if (req.url === '/') {
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
      return res.end('<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Node.js CI/CD Demo</title></head><body><main><h1>Node.js CI/CD Demo</h1><p>Deployed through Jenkins, Docker and Kubernetes.</p><p>Health endpoint: <code>/health</code></p></main></body></html>');
    }
    res.writeHead(404, { 'content-type': 'application/json' });
    res.end(JSON.stringify({ error: 'Not found' }));
  });
}
if (require.main === module) {
  const port = Number(process.env.PORT || 3000);
  createServer().listen(port, '0.0.0.0', () => console.log(`Node app listening on port ${port}`));
}
module.exports = { createServer };
