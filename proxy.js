const http=require('http'),fs=require('fs'),net=require('net');
const port=parseInt(process.env.PORT||'8080',10);
const fixed=process.env.DSH_WEB_TOKEN||'';
function actual(){try{const s=fs.readFileSync('/app/dsh.log','utf8');const m=[...s.matchAll(/[?&]token=([A-Za-z0-9_-]+)/g)];return m.length?m[m.length-1][1]:''}catch{return ''}}
function rewrite(u){try{const url=new URL(u,'http://x');if(fixed&&url.searchParams.get('token')===fixed){const a=actual();if(a)url.searchParams.set('token',a)}return url.pathname+url.search}catch{return u}}
function safePath(u){try{const url=new URL(u,'http://x');if(url.searchParams.has('token'))url.searchParams.set('token','REDACTED');return url.pathname+url.search}catch{return u}}
function cleanHeaders(h){const headers={...h};delete headers['sec-fetch-site'];return headers}
const server=http.createServer((req,res)=>{
  const headers=cleanHeaders(req.headers);
  const p=http.request({host:'127.0.0.1',port:3080,path:rewrite(req.url),method:req.method,headers},r=>{
    console.log(req.method,safePath(req.url),r.statusCode);
    res.writeHead(r.statusCode,r.headers);r.pipe(res);
  });
  p.on('error',e=>{console.log(req.method,safePath(req.url),'proxy-error',e.code||e.message);if(!res.headersSent)res.writeHead(502);res.end('starting')});
  req.pipe(p);
});
server.on('upgrade',(req,socket,head)=>{
  console.log(req.method,safePath(req.url),'upgrade');
  const headers=cleanHeaders(req.headers);
  const lines=[`${req.method} ${rewrite(req.url)} HTTP/1.1`,...Object.entries(headers).map(([k,v])=>`${k}: ${v}`),'',''].join('\r\n');
  const up=net.connect(3080,'127.0.0.1',()=>{up.write(lines);if(head&&head.length)up.write(head);socket.pipe(up);up.pipe(socket)});
  up.on('error',()=>socket.destroy());socket.on('error',()=>up.destroy());
});
server.listen(port,'0.0.0.0',()=>console.log('proxy listening',port));
