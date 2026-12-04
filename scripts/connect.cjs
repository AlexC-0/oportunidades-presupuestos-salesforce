const fs = require('node:fs');
const path = require('node:path');
const { Org, AuthInfo, StateAggregator } = require('@salesforce/core');
const pins = new WeakMap();
const configPath = path.join(__dirname, '../.local/environment.json');
function readPin() {
  const pin = JSON.parse(fs.readFileSync(configPath, 'utf8').replace(/^\uFEFF/, ''));
  for (const key of ['orgId','adminUserId','devHubOrgId','scratchInfoId']) {
    if (!/^[a-zA-Z0-9]{15,18}$/.test(pin[key] || '')) throw Error('Vinculación privada P10 incompleta: ' + key);
  }
  for(const alias of ['p10-commercial','p10-supervisor','p10-catalog']){if(!/^005[a-zA-Z0-9]{12,15}$/.test(pin.actors?.[alias]?.userId||''))throw Error('P10: vinculación de actor incompleta');}
  const actorIds=Object.values(pin.actors).map(a=>a.userId.slice(0,15));if(new Set(actorIds).size!==actorIds.length || actorIds.includes(pin.adminUserId.slice(0,15)))throw Error('P10: identidades funcionales y técnicas no separadas');
  if (pin.schema !== 1 || pin.adminAlias !== 'p10-dev') throw Error('Configuración privada P10 no admitida');
  return pin;
}
function equalId(actual, expected, label) {
  if (!actual || !expected || actual.slice(0,15) !== expected.slice(0,15)) throw Error('P10: discrepancia de ' + label);
}
function registration(row, pin) {
  if (!row || row.Status !== 'Active') throw Error('P10: registro scratch no activo');
  equalId(row.Id, pin.scratchInfoId, 'registro del Dev Hub');
  equalId(row.ScratchOrg, pin.orgId, 'organización registrada');
  if (Date.parse(row.ExpirationDate + 'T23:59:59Z') < Date.now()) throw Error('P10: organización caducada');
}
async function provenance(root, admin, pin) {
  const current = readPin();
  for (const key of ['orgId','adminUserId','devHubOrgId','scratchInfoId']) equalId(current[key], pin[key], 'configuración cambiada');
  if(Object.keys(current.actors).sort().join('|')!==Object.keys(pin.actors).sort().join('|'))throw Error('P10: vinculación de actores cambiada');
  for(const alias of Object.keys(pin.actors))equalId(current.actors[alias].userId,pin.actors[alias].userId,'actor configurado');
  const identity = await admin.soap.getUserInfo();
  equalId(identity.organizationId, pin.orgId, 'organización viva');
  equalId(identity.userId, pin.adminUserId, 'cuenta técnica');
  const hub = await root.getDevHubOrg();
  if (!hub) throw Error('P10: Dev Hub de procedencia no disponible');
  const hc = hub.getConnection('66.0');
  const hi = await hc.soap.getUserInfo();
  equalId(hi.organizationId, pin.devHubOrgId, 'Dev Hub vivo');
  const r = await hc.query("SELECT Id,ScratchOrg,Status,ExpirationDate FROM ScratchOrgInfo WHERE Id='" + pin.scratchInfoId + "'");
  if (r.totalSize !== 1) throw Error('P10: procedencia scratch no comprobada');
  registration(r.records[0], pin);
  return identity;
}
async function verifyActor(admin, alias) {
  const binding = pins.get(admin);
  if (!binding || binding.alias !== binding.pin.adminAlias) throw Error('P10: conexión técnica verificada necesaria');
  await provenance(binding.root, admin, binding.pin);
  const actor = binding.pin.actors[alias];
  if (!actor) throw Error('P10: actor sin vinculación privada: ' + alias);
  const state = await StateAggregator.getInstance();
  const username = state.aliases.getValue(alias);
  if (!username) throw Error('P10: alias del actor no disponible: ' + alias);
  const auth = await AuthInfo.create({username});
  const fields = auth.getFields();
  equalId(fields.orgId, binding.pin.orgId, 'entorno del actor');
  equalId(fields.userId, actor.userId, 'identidad del actor');
  const u = await admin.query("SELECT Id,Username,LastName,IsActive FROM User WHERE Id='" + actor.userId + "'");
  if (u.totalSize !== 1 || u.records[0].Username !== username) throw Error('P10: actor no pertenece al destino comprobado');
  return u.records[0];
}
async function verify(conn) {
  const b = pins.get(conn);
  if (!b) throw Error('P10: conexión no verificada');
  await provenance(b.root, b.admin, b.pin);
  const identity = await conn.soap.getUserInfo();
  equalId(identity.organizationId, b.pin.orgId, 'entorno de sesión');
  equalId(identity.userId, b.userId, 'identidad de sesión');
  return b.pin;
}
async function connect(alias) {
  const pin = readPin();
  const expectedUser = alias === pin.adminAlias ? pin.adminUserId : pin.actors[alias]?.userId;
  if (!expectedUser) throw Error('P10: alias sin vinculación privada');
  const root = await Org.create({aliasOrUsername:pin.adminAlias});
  const admin = root.getConnection('66.0');
  await provenance(root, admin, pin);
  const org = alias === pin.adminAlias ? root : await Org.create({aliasOrUsername:alias});
  const conn = alias === pin.adminAlias ? admin : org.getConnection('66.0');
  const identity = await conn.soap.getUserInfo();
  equalId(identity.organizationId, pin.orgId, 'organización del actor');
  equalId(identity.userId, expectedUser, 'actor autenticado');
  const binding = {pin,root,admin,alias,userId:expectedUser};
  pins.set(conn,binding);
  if (admin !== conn && !pins.has(admin)) pins.set(admin,{pin,root,admin,alias:pin.adminAlias,userId:pin.adminUserId});
  // Las mutaciones REST y sObject vuelven a verificar la procedencia; SOAP de lectura queda fuera.
  const originalRequest = conn.request.bind(conn);
  conn.request = async function(request, ...args) {
    const method = typeof request === 'object' ? (request.method || 'GET').toUpperCase() : 'GET';
    const url = typeof request === 'object' ? request.url || '' : request;
    if (['POST','PATCH','PUT','DELETE'].includes(method) && !url.includes('/services/Soap/')) {
      await verify(conn);
      if (/\/sobjects\/User(?:\/|$)/i.test(url)) {
        if (alias !== pin.adminAlias || method !== 'PATCH') throw Error('P10: alta o modificación de actor no admitida');
        const userId = url.split('/').pop();
        const entry = Object.entries(pin.actors).find(([,a]) => a.userId.slice(0,15) === userId.slice(0,15));
        if (!entry) throw Error('P10: identidad ajena a la vinculación privada');
        await verifyActor(conn, entry[0]);
        const body = typeof request.body === 'string' ? JSON.parse(request.body) : request.body;
        if (Object.keys(body).some(k => !['IsActive','attributes'].includes(k))) throw Error('P10: solo se permite alternar actividad del actor comprobado');
      }
    }
    return originalRequest(request,...args);
  };
  const setPassword = conn.soap.setPassword?.bind(conn.soap);
  if (setPassword) conn.soap.setPassword = async (id,password) => {
    if (alias !== pin.adminAlias) throw Error('P10: cuenta técnica necesaria');
    const entry = Object.entries(pin.actors).find(([,a]) => a.userId.slice(0,15) === id.slice(0,15));
    if (!entry) throw Error('P10: identidad de seguridad ajena');
    await verifyActor(conn,entry[0]);
    return setPassword(id,password);
  };
  return conn;
}
connect.verify = verify;
connect.verifyActor = verifyActor;
connect.readPin = readPin;
connect.equalId = equalId;
connect.registration = registration;
module.exports = connect;
