import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {createRequire} from 'node:module';
import {spawnSync} from 'node:child_process';
import {XMLBuilder} from 'fast-xml-parser';
const require=createRequire(import.meta.url);
const {convert,validatePackage}=require('../scripts/convert.cjs');
const builder=new XMLBuilder({ignoreAttributes:false,format:true});
const namespace='http://soap.sforce.com/2006/04/metadata';
const xml=(root,value)=>builder.build({[root]:{'@_xmlns':namespace,...value}});

function fixture(t){
 const parent=fs.mkdtempSync(path.join(os.tmpdir(),'commercial-package-test- with spaces '));
 t.after(()=>{assert.equal(path.dirname(parent),path.resolve(os.tmpdir()));assert.ok(path.basename(parent).startsWith('commercial-package-test-'));fs.rmSync(parent,{recursive:true,force:true});});
 const project=path.join(parent,'project');const packaged=path.join(parent,'fixture');
 const write=(relative,content)=>{const target=path.resolve(parent,relative);assert.ok(target.startsWith(parent+path.sep));fs.mkdirSync(path.dirname(target),{recursive:true});fs.writeFileSync(target,content);};
 const source=(relative,content)=>write('project/force-app/main/default/'+relative,content);
 const output=(relative,content)=>write('fixture/'+relative,content);
 const types=[['ApexClass',['*']],['ApexTrigger',['*']],['Flow',['P10_Start','P10_Workspace','P10_ApplicationHistory']],['CustomField',['Opportunity.ExpectedVersion__c']],['CustomObject',['CommercialReceipt__c']],['PermissionSet',['CommercialAccess']],['CustomPermission',['CommercialSell']],['QuickAction',['Opportunity.CommercialWorkspace']],['CustomTab',['CommercialStart']],['Settings',['Quote']],['Group',['CommercialSupervisors']],['SharingRules',['Opportunity']]];
 const manifest=xml('Package',{types:types.map(([name,members])=>({members,name})),version:'66.0'});
 write('project/manifest/package.xml',manifest);write('project/.forceignore','.local/**\n');output('package.xml',manifest);
 for(const [folder,name,extension,root,body]of [['classes','CommercialService','cls','ApexClass','public class CommercialService {}'],['triggers','CommercialGuard','trigger','ApexTrigger','trigger CommercialGuard on Opportunity (before insert) {}']]){
  const relative=`${folder}/${name}.${extension}`;const descriptor=xml(root,{apiVersion:'66.0',status:'Active'});
  source(relative,body);source(relative+'-meta.xml',descriptor);output(relative,body);output(relative+'-meta.xml',descriptor);
 }
 for(const name of ['P10_Start','P10_Workspace','P10_ApplicationHistory']){const body=xml('Flow',{label:'Espacio comercial',apiVersion:'66.0',status:'Active'});source(`flows/${name}.flow-meta.xml`,body);output(`flows/${name}.flow`,body);}
 const field={fullName:'ExpectedVersion__c',label:'Versión esperada',type:'Number',precision:'18',scale:'0'};
 source('objects/Opportunity/fields/ExpectedVersion__c.field-meta.xml',xml('CustomField',field));output('objects/Opportunity.object',xml('CustomObject',{fields:[field]}));
 const header={label:'Recibo comercial',pluralLabel:'Recibos comerciales',nameField:{label:'Recibo',type:'Text'},deploymentStatus:'Deployed',sharingModel:'Private'};
 const receiptField={fullName:'Response__c',label:'Respuesta',type:'Text',length:'255'};
 source('objects/CommercialReceipt__c/CommercialReceipt__c.object-meta.xml',xml('CustomObject',header));source('objects/CommercialReceipt__c/fields/Response__c.field-meta.xml',xml('CustomField',receiptField));output('objects/CommercialReceipt__c.object',xml('CustomObject',{...header,fields:[receiptField]}));
 for(const [folder,name,extension,root,data]of [
  ['permissionsets','CommercialAccess','permissionset','PermissionSet',{label:'Acceso comercial',objectPermissions:{object:'Opportunity',allowRead:'true',allowEdit:'false'}}],
  ['customPermissions','CommercialSell','customPermission','CustomPermission',{label:'Gestionar presupuestos'}],
  ['quickActions','Opportunity.CommercialWorkspace','quickAction','QuickAction',{label:'Espacio comercial',type:'Flow'}],
  ['tabs','CommercialStart','tab','CustomTab',{label:'Nueva oportunidad',motif:'Custom1: Heart'}],
  ['settings','Quote','settings','QuoteSettings',{enableQuote:'true'}],
  ['groups','CommercialSupervisors','group','Group',{name:'Responsables comerciales'}],
  ['sharingRules','Opportunity','sharingRules','SharingRules',{sharingCriteriaRules:{fullName:'CommercialRead',label:'Consulta comercial',accessLevel:'Read'}}]
 ]){const body=xml(root,data);source(`${folder}/${name}.${extension}-meta.xml`,body);output(`${folder}/${name}.${extension}`,body);}
 const destination=path.join(project,'.local/mdapi');
 const run=args=>{assert.equal(args[0],'project');assert.equal(args[1],'convert');assert.equal(args[args.indexOf('--manifest')+1],path.join(project,'manifest/package.xml'));const target=args[args.indexOf('--output-dir')+1];assert.ok(!path.resolve(target).startsWith(project+path.sep));fs.cpSync(packaged,target,{recursive:true});return {exitCode:0,data:{status:0}};};
 return {project,packaged,parent,destination,write,run};
}
function snapshot(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(entry=>entry.isDirectory()?snapshot(path.join(dir,entry.name)).map(([file,body])=>[entry.name+'/'+file,body]):[[entry.name,fs.readFileSync(path.join(dir,entry.name),'hex')]]);}

test('La conversión externa valida Flows, Apex, objetos y permisos antes de instalar el paquete',t=>{
 const f=fixture(t);const result=convert({projectRoot:f.project,temporaryRoot:f.parent,run:f.run});
 assert.deepEqual(result,{files:17,classes:1,triggers:1,flows:3,objects:2,permissionSets:1,customPermissions:1,customFields:2,listViews:undefined});
 assert.deepEqual(snapshot(f.destination),snapshot(f.packaged));assert.equal(fs.readFileSync(path.join(f.project,'.forceignore'),'utf8'),'.local/**\n');
});

test('Una salida que solo contiene package.xml se rechaza expresamente',t=>{
 const f=fixture(t);const manifestOnly=path.join(f.parent,'manifest-only');fs.mkdirSync(manifestOnly);fs.copyFileSync(path.join(f.packaged,'package.xml'),path.join(manifestOnly,'package.xml'));
 assert.throws(()=>validatePackage(manifestOnly,f.project),/solo contiene el manifiesto/);
});

test('Un intento fallido o incompleto conserva exactamente la última salida válida',t=>{
 const f=fixture(t);convert({projectRoot:f.project,temporaryRoot:f.parent,run:f.run});const before=snapshot(f.destination);
 assert.throws(()=>convert({projectRoot:f.project,temporaryRoot:f.parent,run:()=>({exitCode:1,data:{status:1}})}),/no completó/);
 assert.deepEqual(snapshot(f.destination),before);
 const run=args=>{const target=args[args.indexOf('--output-dir')+1];fs.mkdirSync(target);fs.copyFileSync(path.join(f.packaged,'package.xml'),path.join(target,'package.xml'));return {exitCode:0,data:{status:0}};};
 assert.throws(()=>convert({projectRoot:f.project,temporaryRoot:f.parent,run}),/solo contiene el manifiesto/);assert.deepEqual(snapshot(f.destination),before);
 assert.throws(()=>convert({projectRoot:f.project,temporaryRoot:f.parent,run:f.run,promote:()=>{throw Error('Sustitución interrumpida');}}),/interrumpida/);
 assert.deepEqual(snapshot(f.destination),before);assert.ok(!fs.readdirSync(path.join(f.project,'.local')).some(name=>name.startsWith('mdapi-next-')));
 assert.throws(()=>convert({projectRoot:f.project,temporaryRoot:path.join(f.project,'.local'),run:f.run}),/carpeta temporal externa/);assert.deepEqual(snapshot(f.destination),before);
});

test('Un descriptor Apex ausente, un campo omitido y un permiso alterado impiden validar',t=>{
 const f=fixture(t);const descriptor=path.join(f.packaged,'classes/CommercialService.cls-meta.xml');const saved=fs.readFileSync(descriptor);fs.unlinkSync(descriptor);
 assert.throws(()=>validatePackage(f.packaged,f.project),/contenido convertido/);fs.writeFileSync(descriptor,saved);
 const object=path.join(f.packaged,'objects/Opportunity.object');const savedObject=fs.readFileSync(object);fs.writeFileSync(object,xml('CustomObject',{}));
 assert.throws(()=>validatePackage(f.packaged,f.project),/Componentes de objeto incompletos/);fs.writeFileSync(object,savedObject);
 fs.writeFileSync(object,fs.readFileSync(object,'utf8').replace('</CustomObject>','<sharingModel>ReadWrite</sharingModel></CustomObject>'));
 assert.throws(()=>validatePackage(f.packaged,f.project),/Definición de objeto convertida diferente/);fs.writeFileSync(object,savedObject);
 const permission=path.join(f.packaged,'permissionsets/CommercialAccess.permissionset');fs.writeFileSync(permission,fs.readFileSync(permission,'utf8').replace('<allowEdit>false</allowEdit>','<allowEdit>true</allowEdit>'));
 assert.throws(()=>validatePackage(f.packaged,f.project),/Metadatos convertidos diferentes/);
});

test('El punto de entrada normal usa el conversor validado y las capturas futuras quedan ignoradas',()=>{
 assert.equal(JSON.parse(fs.readFileSync('package.json','utf8')).scripts.convert,'node scripts/convert.cjs');
 assert.match(fs.readFileSync('.forceignore','utf8'),/^\.local\/\*\*/m);
 const result=spawnSync('git',['check-ignore','--stdin'],{input:'.playwright-mcp/future-capture.png\n',encoding:'utf8'});
 assert.equal(result.status,0);assert.equal(result.stdout.trim(),'.playwright-mcp/future-capture.png');
});

test('npm run convert conserva las rutas con espacios al lanzar la CLI sin shell',t=>{
 const f=fixture(t);const projectPackage=JSON.parse(fs.readFileSync('package.json','utf8'));
 f.write('project/package.json',JSON.stringify(projectPackage));
 for(const name of ['convert.cjs','conversion-cli.cjs'])f.write('project/scripts/'+name,fs.readFileSync('scripts/'+name,'utf8'));
 const cliDirectory=path.join(f.parent,'CLI installation with spaces');const temporary=path.join(f.parent,'temporary directory with spaces');
 fs.mkdirSync(cliDirectory);fs.mkdirSync(temporary);
 const receipt=path.join(f.parent,'arguments.json');
 const program=`const fs=require('node:fs');const args=process.argv.slice(2);fs.writeFileSync(process.env.CONVERSION_TEST_RECEIPT,JSON.stringify(args));fs.cpSync(process.env.CONVERSION_TEST_PACKAGE,args[args.indexOf('--output-dir')+1],{recursive:true});console.log(JSON.stringify({status:0}));`;
 if(process.platform==='win32'){
  const packageRoot=path.join(cliDirectory,'node_modules/@salesforce/cli');fs.mkdirSync(path.join(packageRoot,'bin'),{recursive:true});
  fs.writeFileSync(path.join(cliDirectory,'sf.cmd'),'@exit /b 99');
  fs.writeFileSync(path.join(packageRoot,'package.json'),JSON.stringify({name:'@salesforce/cli',bin:{sf:'./bin/run.js'}}));
  fs.writeFileSync(path.join(packageRoot,'bin/run.js'),program);
 }else{const entry=path.join(cliDirectory,'sf');fs.writeFileSync(entry,'#!/usr/bin/env node\n'+program);fs.chmodSync(entry,0o755);}
 const inherited=Object.fromEntries(Object.entries(process.env).filter(([key])=>key.toLowerCase()!=='path'));
 const env={...inherited,PATH:cliDirectory+path.delimiter+process.env.PATH,NODE_PATH:path.resolve('node_modules'),TEMP:temporary,TMP:temporary,TMPDIR:temporary,CONVERSION_TEST_PACKAGE:f.packaged,CONVERSION_TEST_RECEIPT:receipt};
 const npmCli=process.env.npm_execpath||path.join(path.dirname(process.execPath),'node_modules/npm/bin/npm-cli.js');
 const result=spawnSync(process.execPath,[npmCli,'run','convert'],{cwd:f.project,env,shell:false,encoding:'utf8',windowsHide:true});
 assert.equal(result.status,0,result.stdout+result.stderr);assert.match(result.stdout,/Conversión comercial validada/);
 const args=JSON.parse(fs.readFileSync(receipt,'utf8'));
 assert.deepEqual(args.slice(0,4),['project','convert','source','--manifest']);assert.equal(args.length,8);
 assert.equal(args[4],path.join(f.project,'manifest/package.xml'));assert.equal(args[5],'--output-dir');assert.equal(args[7],'--json');
 assert.ok(args[6].startsWith(temporary+path.sep));assert.ok(args[4].includes(' '));assert.ok(args[6].includes(' '));
 assert.deepEqual(snapshot(f.destination),snapshot(f.packaged));
});
