const connect = require('./connect.cjs');
module.exports = async function withActors(work) {
 const admin = await connect(connect.alias('admin'));
 const pin = await connect.verify(admin);
 const original = new Map();
 for (const alias of Object.keys(pin.actors)) original.set(alias,(await connect.verifyActor(admin,alias)).IsActive);
 async function activate(alias) {
  if (!original.has(alias)) throw Error('Comercial: actor fuera de la sesión comprobada');
  for (const other of original.keys()) {
   const u=await connect.verifyActor(admin,other);
   if (other!==alias && u.IsActive) await admin.sobject('User').update({Id:u.Id,IsActive:false});
  }
  const selected=await connect.verifyActor(admin,alias);
  if(!selected.IsActive) await admin.sobject('User').update({Id:selected.Id,IsActive:true});
  return connect(alias);
 }
 try {return await work({admin,activate,actorId:alias=>pin.actors[alias]?.userId});}
 finally {
  const errors=[];
  for(const [alias,active] of original) if(!active) try {const u=await connect.verifyActor(admin,alias);if(u.IsActive)await admin.sobject('User').update({Id:u.Id,IsActive:false});}catch(e){errors.push(e.message);}
  for(const [alias,active] of original) if(active) try {const u=await connect.verifyActor(admin,alias);if(!u.IsActive)await admin.sobject('User').update({Id:u.Id,IsActive:true});}catch(e){errors.push(e.message);}
  if(errors.length)throw Error('Comercial: restauración de actores pendiente: '+errors.join('; '));
 }
};
