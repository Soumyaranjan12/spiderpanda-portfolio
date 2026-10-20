#!/usr/bin/env node
import { createServer } from 'node:http';
import { createReadStream, statSync } from 'node:fs';
import { resolve, sep, extname } from 'node:path';

const root = resolve(process.argv[2] ?? '');
const port = Number(process.argv[3] ?? 5179);
if (!process.argv[2] || !Number.isInteger(port) || port < 1 || port > 65535) {
  console.error('Usage: node serve-static.mjs <build-directory> <port>');
  process.exit(2);
}
const mime = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8', '.svg': 'image/svg+xml',
  '.xml': 'application/xml; charset=utf-8', '.txt': 'text/plain; charset=utf-8',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
  '.webp': 'image/webp', '.gif': 'image/gif', '.ico': 'image/x-icon',
  '.woff': 'font/woff', '.woff2': 'font/woff2', '.ttf': 'font/ttf',
  '.wasm': 'application/wasm', '.pdf': 'application/pdf'
};
try {
  if (!statSync(root).isDirectory()) throw new Error('Build path is not a directory');
  if (!statSync(resolve(root, 'index.html')).isFile()) throw new Error('index.html is missing');
} catch (error) {
  console.error('Invalid static build directory ' + root + ': ' + error.message);
  process.exit(1);
}
const server = createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url ?? '/', 'http://localhost').pathname); }
  catch { res.writeHead(400).end('Bad Request'); return; }
  const relative = pathname.replace(/^\/+/, '');
  let file = resolve(root, relative || 'index.html');
  if (file !== root && !file.startsWith(root + sep)) { res.writeHead(403).end('Forbidden'); return; }
  try {
    if (statSync(file).isDirectory()) file = resolve(file, 'index.html');
    if (!statSync(file).isFile()) throw new Error('Not a file');
  } catch { file = resolve(root, 'index.html'); }
  res.writeHead(200, {
    'Content-Type': mime[extname(file).toLowerCase()] ?? 'application/octet-stream',
    'X-Content-Type-Options': 'nosniff',
    'Referrer-Policy': 'strict-origin-when-cross-origin',
    'Cache-Control': extname(file) === '.html' ? 'no-cache' : 'public, max-age=3600'
  });
  if (req.method === 'HEAD') return res.end();
  createReadStream(file).on('error', () => {
    if (!res.headersSent) res.writeHead(500);
    res.end('Internal Server Error');
  }).pipe(res);
});
server.listen(port, '127.0.0.1', () => console.log('Serving ' + root + ' at http://127.0.0.1:' + port));
