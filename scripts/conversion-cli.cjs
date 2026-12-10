const fs=require('node:fs');
const path=require('node:path');
const {spawnSync}=require('node:child_process');

function resolveLauncher({platform=process.platform,env=process.env,node=process.execPath}={}){
 if(platform!=='win32')return {command:'sf',prefix:[]};
 const searchPath=Object.entries(env).find(([key])=>key.toLowerCase()==='path')?.[1]||'';
 for(const directory of searchPath.split(';').filter(Boolean).map(value=>value.replace(/^"|"$/g,''))){
  const native=path.join(directory,'sf.exe');
  if(fs.existsSync(native))return {command:native,prefix:[]};
  if(!fs.existsSync(path.join(directory,'sf.cmd')))continue;
  // Las instalaciones npm y del instalador Windows publican la entrada en package.json.
  for(const packageRoot of [path.join(directory,'node_modules/@salesforce/cli'),path.resolve(directory,'../client')]){
   const packageFile=path.join(packageRoot,'package.json');
   if(!fs.existsSync(packageFile))continue;
   const metadata=JSON.parse(fs.readFileSync(packageFile,'utf8'));
   if(metadata.name!=='@salesforce/cli'||typeof metadata.bin?.sf!=='string')continue;
   const entry=path.resolve(packageRoot,metadata.bin.sf);
   const relative=path.relative(packageRoot,entry);
   if(relative.startsWith('..')||path.isAbsolute(relative)||!fs.existsSync(entry))continue;
   const bundledNode=[path.join(directory,'node.exe'),path.join(packageRoot,'bin/node.exe')].find(file=>fs.existsSync(file));
   return {command:bundledNode||node,prefix:[entry]};
  }
  throw Error('Conversión comercial: no se pudo resolver la entrada de la CLI instalada en Windows');
 }
 throw Error('Conversión comercial: Salesforce CLI no está disponible en PATH');
}

function conversionCli(args,{cwd=path.resolve(__dirname,'..'),platform=process.platform,env=process.env,spawn=spawnSync}={}){
 const fixed={0:'project',1:'convert',2:'source',3:'--manifest',5:'--output-dir',7:'--json'};
 if(!Array.isArray(args)||args.length!==8||args.some(value=>typeof value!=='string'||!value||value.includes('\0'))||Object.entries(fixed).some(([index,value])=>args[index]!==value))throw Error('Conversión comercial: solo se admite la conversión local del manifiesto');
 const launcher=resolveLauncher({platform,env});
 const result=spawn(launcher.command,[...launcher.prefix,...args],{cwd,encoding:'utf8',shell:false,windowsHide:true,maxBuffer:16*1024*1024,env:{...env,SF_DISABLE_LOG_FILE:'true',SF_DISABLE_TELEMETRY:'true'}});
 if(result.error)throw Error('Conversión comercial: no se pudo ejecutar Salesforce CLI');
 let data;try{data=JSON.parse(result.stdout);}catch{throw Error('Conversión comercial: respuesta CLI no válida');}
 return {exitCode:result.status,data};
}
module.exports=conversionCli;
module.exports.resolveLauncher=resolveLauncher;
