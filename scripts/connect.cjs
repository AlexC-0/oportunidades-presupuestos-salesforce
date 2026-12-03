const {spawnSync}=require('node:child_process');
module.exports=async function connect(alias){
 if(!/^p10-[a-z-]+$/.test(alias))throw Error('Destino P10 explícito requerido');
 const result=spawnSync('cmd.exe',['/d','/s','/c','sf.cmd org display --target-org '+alias+' --verbose --json'],{encoding:'utf8',windowsHide:true,env:{...process.env,SF_DISABLE_TELEMETRY:'true'}});
 const auth=JSON.parse(result.stdout);if(auth.status!==0)throw Error('Autenticación P10 no disponible');
 const secretResult=spawnSync('cmd.exe',['/d','/s','/c','sf.cmd org auth show-access-token --target-org '+alias+' --json'],{encoding:'utf8',windowsHide:true,env:{...process.env,SF_DISABLE_TELEMETRY:'true'}});
 const secret=JSON.parse(secretResult.stdout);if(secret.status!==0)throw Error('Sesión P10 no disponible');
 const {Connection}=require('@jsforce/jsforce-node');
 const conn=new Connection({instanceUrl:auth.result.instanceUrl,accessToken:secret.result.accessToken,version:'66.0'});
 const identity=await conn.soap.getUserInfo();
 if(!identity.organizationName.startsWith('P10 '))throw Error('Organización no identificada como P10');
 return conn;
};
