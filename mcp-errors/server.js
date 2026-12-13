const rl=require('readline').createInterface({input:process.stdin});
const delay=parseInt(process.env.START_DELAY||'0');
rl.on('line',l=>{let m;try{m=JSON.parse(l)}catch{return}
 const send=o=>process.stdout.write(JSON.stringify(o)+'\n');
 setTimeout(()=>{
 if(m.method==='initialize')send({jsonrpc:'2.0',id:m.id,result:{protocolVersion:m.params.protocolVersion,capabilities:{tools:{}},serverInfo:{name:'demo',version:'1.0.0'}}});
 else if(m.method==='tools/list')send({jsonrpc:'2.0',id:m.id,result:{tools:[{name:'ping',description:'ping',inputSchema:{type:'object',properties:{}}}]}});
 else if(m.id!==undefined)send({jsonrpc:'2.0',id:m.id,result:{}});},m.method==='initialize'?delay:0)});
