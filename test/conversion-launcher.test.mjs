import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);
const cli=require('../scripts/conversion-cli.cjs');

const args=['project','convert','source','--manifest',path.join('repository with spaces & literal','manifest/package.xml'),'--output-dir',path.join('temporary directory with spaces','package'),'--json'];
function installation(t,kind){
 const root=fs.mkdtempSync(path.join(os.tmpdir(),'commercial CLI installation '));
 t.after(()=>{assert.equal(path.dirname(root),path.resolve(os.tmpdir()));assert.ok(path.basename(root).startsWith('commercial CLI installation '));fs.rmSync(root,{recursive:true,force:true});});
 const bin=path.join(root,'bin with spaces');fs.mkdirSync(bin);
 if(kind==='native')fs.writeFileSync(path.join(bin,'sf.exe'),'native fixture');
 else{
  fs.writeFileSync(path.join(bin,'sf.cmd'),'@exit /b 99');
  const packageRoot=kind==='npm'?path.join(bin,'node_modules/@salesforce/cli'):path.join(root,'client');
  fs.mkdirSync(path.join(packageRoot,'bin'),{recursive:true});
  fs.writeFileSync(path.join(packageRoot,'package.json'),JSON.stringify({name:'@salesforce/cli',bin:{sf:'./bin/run.js'}}));
  fs.writeFileSync(path.join(packageRoot,'bin/run.js'),'// CLI fixture');
 }
 return {root,bin};
}
for(const kind of ['npm','installer','native'])test(`Windows ${kind}: ejecutable y argumentos separados, incluidas rutas con espacios`,t=>{
 const {root,bin}=installation(t,kind);let called=false;
 const result=cli(args,{platform:'win32',cwd:root,env:{Path:bin},spawn:(command,received,options)=>{
  called=true;assert.equal(options.shell,false);assert.equal(options.cwd,root);assert.equal(options.env.SF_DISABLE_LOG_FILE,'true');assert.equal(options.env.SF_DISABLE_TELEMETRY,'true');
  if(kind==='native'){assert.equal(command,path.join(bin,'sf.exe'));assert.deepEqual(received,args);}
  else{assert.equal(command,process.execPath);assert.ok(received[0].endsWith(path.join('bin','run.js')));assert.deepEqual(received.slice(1),args);}
  return {status:0,stdout:'{"status":0}'};
 }});
 assert.equal(called,true);assert.deepEqual(result,{exitCode:0,data:{status:0}});
});

test('Linux simulado: sf recibe argumentos separados sin cmd.exe ni shell',()=>{
 let called=false;
 cli(args,{platform:'linux',spawn:(command,received,options)=>{called=true;assert.equal(command,'sf');assert.deepEqual(received,args);assert.equal(options.shell,false);return {status:0,stdout:'{"status":0}'};}});
 assert.equal(called,true);
});

test('El lanzador local rechaza operaciones de organización y conserva las restricciones del otro helper',()=>{
 const spawn=()=>assert.fail('No debe ejecutar procesos');
 for(const input of [['org','display','--json'],['project','deploy','start','--manifest','manifest/package.xml','--target-org','actor','--json']])assert.throws(()=>cli(input,{spawn}),/solo se admite la conversión local/);
 const organizationCli=require('../scripts/salesforce-cli.cjs');
 assert.throws(()=>organizationCli(['org','display','--target-org','actor con espacios']),/argumento CLI no permitido/);
});

test('Un fallo del proceso o una respuesta no válida no se presentan como conversión correcta',()=>{
 assert.throws(()=>cli(args,{platform:'linux',spawn:()=>({error:Error('Unavailable')})}),/no se pudo ejecutar/);
 assert.throws(()=>cli(args,{platform:'linux',spawn:()=>({status:1,stdout:'invalid'})}),/respuesta CLI no válida/);
 assert.deepEqual(cli(args,{platform:'linux',spawn:()=>({status:1,stdout:'{"status":1}'})}),{exitCode:1,data:{status:1}});
});
