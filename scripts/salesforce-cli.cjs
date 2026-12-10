const {spawnSync}=require('node:child_process');const path=require('node:path');
module.exports=function cli(args){
 if(args.some(value=>typeof value!=='string'||value.length===0||/[^a-zA-Z0-9_@.+:/=\\-]/.test(value)))throw Error('Comercial: argumento CLI no permitido');
 const result=spawnSync('cmd.exe',['/d','/s','/c','sf.cmd '+args.join(' ')],{cwd:path.resolve(__dirname,'..'),encoding:'utf8',windowsHide:true,maxBuffer:16*1024*1024,env:{...process.env,SF_DISABLE_TELEMETRY:'true'}});
 if(result.error)throw Error('Comercial: no se pudo ejecutar Salesforce CLI');let parsed;try{parsed=JSON.parse(result.stdout);}catch{throw Error('Comercial: respuesta CLI no válida');}
 return {exitCode:result.status,data:parsed};
};