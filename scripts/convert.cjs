const fs=require('node:fs');
const os=require('node:os');
const path=require('node:path');
const assert=require('node:assert/strict');
const {randomUUID}=require('node:crypto');
const {XMLParser,XMLValidator}=require('fast-xml-parser');

const parser=new XMLParser({ignoreAttributes:false,parseTagValue:false});
const list=value=>value==null?[]:Array.isArray(value)?value:[value];
function xml(file){
 const text=fs.readFileSync(file,'utf8');
 assert.equal(XMLValidator.validate(text),true,'XML de metadatos no válido');
 assert.ok(text.includes('http://soap.sforce.com/2006/04/metadata'),'Espacio de nombres Salesforce ausente');
 return parser.parse(text);
}
function canonical(value){
 if(Array.isArray(value))return value.map(canonical);
 if(value&&typeof value==='object')return Object.fromEntries(Object.keys(value).filter(key=>key!=='@_xmlns').sort().map(key=>[key,canonical(value[key])]));
 return value;
}
function contained(root,target){
 const relative=path.relative(path.resolve(root),path.resolve(target));
 assert.ok(relative&&!relative.startsWith('..')&&!path.isAbsolute(relative),'Ruta de conversión fuera del directorio previsto');
 return target;
}
function files(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(entry=>entry.isDirectory()?files(path.join(dir,entry.name)):[path.join(dir,entry.name)]);}

function expectedPackage(projectRoot){
 const source=path.join(projectRoot,'force-app/main/default');
 const manifest=xml(path.join(projectRoot,'manifest/package.xml')).Package;
 const expected=new Map();const objects=new Map();const counts={};const allowedManifest=new Map();
 for(const type of list(manifest.types))allowedManifest.set(type.name,new Set(list(type.members)));
 function component(relative,sourceFile,root){
  assert.ok(fs.existsSync(sourceFile),'Componente del manifiesto sin fuente: '+relative);
  expected.set(relative,{sourceFile,root});
 }
 function object(name){if(!objects.has(name))objects.set(name,{fields:new Map(),listViews:new Map()});return objects.get(name);}
 const simple={Flow:['flows','flow','Flow'],PermissionSet:['permissionsets','permissionset','PermissionSet'],CustomPermission:['customPermissions','customPermission','CustomPermission'],QuickAction:['quickActions','quickAction','QuickAction'],CustomTab:['tabs','tab','CustomTab'],Settings:['settings','settings','Settings'],Group:['groups','group','Group'],SharingRules:['sharingRules','sharingRules','SharingRules']};
 for(const type of list(manifest.types)){
  const members=list(type.members);counts[type.name]=members.length;
  if(type.name==='ApexClass'||type.name==='ApexTrigger'){
   const folder=type.name==='ApexClass'?'classes':'triggers';const extension=type.name==='ApexClass'?'cls':'trigger';
   const names=members.includes('*')?fs.readdirSync(path.join(source,folder)).filter(f=>f.endsWith('.'+extension)).map(f=>f.slice(0,-extension.length-1)):members;
   assert.ok(names.length,'El manifiesto no resuelve componentes Apex');counts[type.name]=names.length;
   for(const name of names)allowedManifest.get(type.name).add(name);
   for(const name of names){const relative=`${folder}/${name}.${extension}`;component(relative,path.join(source,relative));component(relative+'-meta.xml',path.join(source,relative+'-meta.xml'),type.name);}
  }else if(type.name==='CustomField'||type.name==='ListView'){
   const folder=type.name==='CustomField'?'fields':'listViews';const extension=type.name==='CustomField'?'field':'listView';
   for(const member of members){const [parent,name]=member.split('.');object(parent)[folder].set(name,path.join(source,`objects/${parent}/${folder}/${name}.${extension}-meta.xml`));}
  }else if(type.name==='CustomObject'){
   for(const name of members){const definition=object(name);definition.sourceFile=path.join(source,`objects/${name}/${name}.object-meta.xml`);
    for(const [folder,extension]of [['fields','field'],['listViews','listView']]){const dir=path.join(source,`objects/${name}/${folder}`);if(fs.existsSync(dir))for(const file of fs.readdirSync(dir).filter(f=>f.endsWith(`.${extension}-meta.xml`)))definition[folder].set(file.split('.')[0],path.join(dir,file));}
   }
  }else{
   assert.ok(simple[type.name],'Tipo de manifiesto sin validación: '+type.name);
   const [folder,extension,root]=simple[type.name];
   for(const name of members){assert.notEqual(name,'*','El tipo requiere miembros explícitos');const sourceFile=path.join(source,`${folder}/${name}.${extension}-meta.xml`);component(`${folder}/${name}.${extension}`,sourceFile,root==='Settings'?name+'Settings':root);
    if(type.name==='SharingRules')for(const [key,nestedType]of [['sharingCriteriaRules','SharingCriteriaRule'],['sharingOwnerRules','SharingOwnerRule']])for(const rule of list(xml(sourceFile).SharingRules[key])){if(!allowedManifest.has(nestedType))allowedManifest.set(nestedType,new Set());allowedManifest.get(nestedType).add(name+'.'+rule.fullName);}
   }
  }
 }
 let customFields=0;
 for(const [name,definition]of objects){expected.set(`objects/${name}.object`,{object:definition,root:'CustomObject'});for(const field of definition.fields.keys()){allowedManifest.get('CustomField').add(name+'.'+field);customFields++;}}
 return {manifest,expected,counts,allowedManifest,objects:objects.size,customFields};
}

function validatePackage(packageRoot,projectRoot=path.resolve(__dirname,'..')){
 const {manifest,expected,counts,allowedManifest,objects,customFields}=expectedPackage(projectRoot);
 const actual=files(packageRoot).map(file=>path.relative(packageRoot,file).split(path.sep).join('/')).sort();
 assert.ok(actual.some(file=>file!=='package.xml'),'La conversión solo contiene el manifiesto; faltan los componentes');
 assert.deepEqual(actual,[...expected.keys(),'package.xml'].sort(),'El contenido convertido no coincide con el manifiesto');
 const generatedManifest=xml(path.join(packageRoot,'package.xml')).Package;
 assert.equal(generatedManifest.version,manifest.version,'Versión del manifiesto convertida diferente');
 const generatedTypes=new Map();
 for(const type of list(generatedManifest.types)){
  assert.ok(!generatedTypes.has(type.name)&&allowedManifest.has(type.name),'Tipo convertido ajeno al manifiesto');
  const members=list(type.members);assert.equal(new Set(members).size,members.length,'Miembro duplicado en el manifiesto convertido');
  for(const member of members)assert.ok(allowedManifest.get(type.name).has(member),'Miembro convertido ajeno al manifiesto: '+type.name+'.'+member);
  generatedTypes.set(type.name,new Set(members));
 }
 for(const type of list(manifest.types)){
  const generated=generatedTypes.get(type.name);assert.ok(generated,'Tipo del manifiesto ausente: '+type.name);
  for(const member of list(type.members))if(member!=='*')assert.ok(generated.has(member),'Miembro del manifiesto ausente: '+type.name+'.'+member);
 }
 for(const [relative,definition]of expected){
  const file=path.join(packageRoot,relative);assert.ok(fs.statSync(file).size>0,'Componente convertido vacío: '+relative);
  if(!definition.root){assert.equal(fs.readFileSync(file,'utf8').replace(/\r\n/g,'\n'),fs.readFileSync(definition.sourceFile,'utf8').replace(/\r\n/g,'\n'),'Fuente Apex convertida diferente: '+relative);continue;}
  const data=xml(file)[definition.root];assert.ok(data,'Descriptor de componente incorrecto: '+relative);
  if(!definition.object){assert.deepEqual(canonical(data),canonical(xml(definition.sourceFile)[definition.root]),'Metadatos convertidos diferentes: '+relative);continue;}
  const object=definition.object;
  const header={...data};delete header.fields;delete header.listViews;
  assert.deepEqual(canonical(header),object.sourceFile?canonical(xml(object.sourceFile).CustomObject):{},'Definición de objeto convertida diferente: '+relative);
  for(const [folder,root]of [['fields','CustomField'],['listViews','ListView']]){
   const children=list(data[folder]);assert.equal(children.length,object[folder].size,'Componentes de objeto incompletos: '+relative);
   for(const [name,sourceFile]of object[folder]){const child=children.find(row=>row.fullName===name);assert.ok(child,'Falta componente de objeto: '+name);assert.deepEqual(canonical(child),canonical(xml(sourceFile)[root]),'Componente de objeto convertido diferente: '+name);}
  }
 }
 return {files:actual.length,classes:counts.ApexClass,triggers:counts.ApexTrigger,flows:counts.Flow,objects,permissionSets:counts.PermissionSet,customPermissions:counts.CustomPermission,customFields,listViews:counts.ListView};
}

function convert({projectRoot=path.resolve(__dirname,'..'),run=args=>require('./conversion-cli.cjs')(args,{cwd:projectRoot}),temporaryRoot=os.tmpdir(),promote=fs.renameSync}={}){
 const workspace=path.resolve(projectRoot);const local=path.join(workspace,'.local');const destination=contained(workspace,path.join(local,'mdapi'));
 const temporaryParent=path.resolve(temporaryRoot);
 assert.ok(temporaryParent!==workspace&&!temporaryParent.startsWith(workspace+path.sep),'La conversión requiere una carpeta temporal externa');
 const temporary=fs.mkdtempSync(path.join(temporaryParent,'commercial-conversion-'));contained(temporaryParent,temporary);
 const candidate=path.join(temporary,'package');const stage=contained(local,path.join(local,'mdapi-next-'+randomUUID()));const previous=contained(local,path.join(local,'mdapi-previous-'+randomUUID()));let movedPrevious=false;
 try{
  const result=run(['project','convert','source','--manifest',path.join(workspace,'manifest/package.xml'),'--output-dir',candidate,'--json']);
  assert.ok(result.exitCode===0&&result.data?.status===0,'Salesforce CLI no completó la conversión');
  const summary=validatePackage(candidate,workspace);
  fs.mkdirSync(local,{recursive:true});fs.cpSync(candidate,stage,{recursive:true});validatePackage(stage,workspace);
  if(fs.existsSync(destination)){fs.renameSync(destination,previous);movedPrevious=true;}
  try{promote(stage,destination);}catch(error){if(movedPrevious)fs.renameSync(previous,destination);throw error;}
  return summary;
 }finally{
  fs.rmSync(contained(temporaryRoot,temporary),{recursive:true,force:true});
  if(fs.existsSync(stage))fs.rmSync(contained(local,stage),{recursive:true,force:true});
 }
}
module.exports={convert,validatePackage};
if(require.main===module){
 process.env.SF_DISABLE_LOG_FILE='true';
 try{const summary=convert();console.log('Conversión comercial validada en .local/mdapi: '+JSON.stringify(summary));}
 catch(error){console.error('Conversión comercial rechazada: '+error.message);process.exitCode=1;}
}
