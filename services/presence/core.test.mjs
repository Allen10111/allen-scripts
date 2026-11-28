import test from 'node:test';
import assert from 'node:assert/strict';
import {validate,update,users,TTL} from './core.mjs';
import worker,{PresenceRoom} from './worker.mjs';
const a={action:'heartbeat',gameId:1,placeId:2,jobId:'server-one',userId:10,session:'a'.repeat(36)};
test('validation rejects malformed and oversized identifiers',()=>{
 assert(validate(a));assert(!validate({...a,userId:0}));assert(!validate({...a,jobId:'../other'}));assert(!validate({...a,session:'short'}));
});
test('heartbeat renews, expires, deduplicates identities and leaves only own session',()=>{
 let rows=update([],a,0);rows=update(rows,a,10);assert.equal(rows.length,1);
 const b={...a,session:'b'.repeat(36)};rows=update(rows,b,20);assert.deepEqual(users(rows),[10]);
 rows=update(rows,{...a,action:'leave'},30);assert.equal(rows.length,1);assert.equal(rows[0].session,b.session);
 rows=update(rows,{...a,action:'leave'},TTL+21);assert.equal(rows.length,0);
});
test('worker scopes rooms to universe, place and exact server',async()=>{
 let key;const env={ROOMS:{getByName(name){key=name;return {fetch:()=>Response.json({users:[]})}}}};
 assert.equal((await worker.fetch(new Request('https://api/v1/presence',{method:'POST',body:JSON.stringify(a)}),env)).status,200);
 assert.equal(key,'1:2:server-one');
 assert.equal((await worker.fetch(new Request('https://api/v1/presence'),env)).status,405);
});
test('room returns IDs without exposing session tokens, then cleans expired users',async()=>{
 const data=new Map();const storage={get:async k=>data.get(k),put:async(k,v)=>data.set(k,v),delete:async k=>data.delete(k),setAlarm:async()=>{}};
 storage.transaction=fn=>fn(storage);
 const room=new PresenceRoom({storage});
 const response=await room.fetch(new Request('https://room/presence',{method:'POST',body:JSON.stringify(a)}));
 assert.deepEqual(await response.json(),{users:[10],ttlSeconds:75});
 data.set('rows',[{session:a.session,userId:10,expires:0}]);await room.alarm();assert(!data.has('rows'));
});
