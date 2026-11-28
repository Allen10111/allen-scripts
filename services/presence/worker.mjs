import {validate, update, users} from './core.mjs';
const json=(body,status=200)=>Response.json(body,{status,headers:{'Cache-Control':'no-store'}});
export default {
  async fetch(request, env) {
    const url=new URL(request.url);
    if(url.pathname==='/health' && request.method==='GET') return json({ok:true});
    if(url.pathname!=='/v1/presence') return json({error:'Not found'},404);
    if(request.method!=='POST') return json({error:'POST required'},405);
    if(Number(request.headers.get('content-length')||0)>2048) return json({error:'Too large'},413);
    let value;
    try {const body=await request.text();if(body.length>2048)return json({error:'Too large'},413);value=JSON.parse(body)}
    catch{return json({error:'Invalid JSON'},400)}
    if(!validate(value))return json({error:'Invalid presence'},400);
    const room=env.ROOMS.getByName(`${value.gameId}:${value.placeId}:${value.jobId}`);
    return room.fetch(new Request('https://room/presence',{method:'POST',body:JSON.stringify(value)}));
  }
};
export class PresenceRoom {
  constructor(ctx){this.ctx=ctx}
  async fetch(request){
    const input=await request.json();
    if(!validate(input))return json({error:'Invalid presence'},400);
    try {
      const result=await this.ctx.storage.transaction(async storage=>{
        const rows=update(await storage.get('rows')||[],input,Date.now());
        await storage.put('rows',rows);
        return users(rows);
      });
      await this.ctx.storage.setAlarm(Date.now()+80000);
      return json({users:result,ttlSeconds:75});
    }catch{return json({error:'Presence temporarily unavailable'},503)}
  }
  async alarm(){
    await this.ctx.storage.transaction(async storage=>{
      const rows=(await storage.get('rows')||[]).filter(row=>row.expires>Date.now());
      if(rows.length)await storage.put('rows',rows);else await storage.delete('rows');
    });
  }
}
