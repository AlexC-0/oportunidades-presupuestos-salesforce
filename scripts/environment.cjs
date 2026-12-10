const path=require('node:path');
function select(name=process.env.P10_ENV||'development'){
 if(!['development','validation'].includes(name))throw Error('Comercial: entorno no admitido; use development o validation');
 const validation=name==='validation';const prefix=validation?'p10-validation':'p10';
 const aliases=Object.freeze({admin:validation?prefix:'p10-dev',commercial:prefix+'-commercial',supervisor:prefix+'-supervisor',catalog:prefix+'-catalog'});
 const root=path.resolve(__dirname,validation?'../.local/validation':'../.local');
 return Object.freeze({name,aliases,root,configPath:path.join(root,'environment.json')});
}
function validate(pin,selection=select()){
 for(const field of ['orgId','adminUserId','devHubOrgId','scratchInfoId'])if(!/^[a-zA-Z0-9]{15,18}$/.test(pin[field]||''))throw Error('Comercial: vinculación privada incompleta: '+field);
 const expected=Object.entries(selection.aliases).filter(([role])=>role!=='admin').map(([,alias])=>alias).sort();
 if(pin.schema!==1||pin.adminAlias!==selection.aliases.admin||Object.keys(pin.actors||{}).sort().join('|')!==expected.join('|'))throw Error('Comercial: vinculación de otro entorno o conjunto de actores');
 for(const alias of expected)if(!/^005[a-zA-Z0-9]{12,15}$/.test(pin.actors[alias]?.userId||''))throw Error('Comercial: actor incompleto');
 const ids=expected.map(alias=>pin.actors[alias].userId.slice(0,15));if(new Set(ids).size!==3||ids.includes(pin.adminUserId.slice(0,15)))throw Error('Comercial: identidades funcionales y técnica no separadas');
 return pin;
}
module.exports={select,validate};