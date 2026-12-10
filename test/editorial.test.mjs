import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import {createHash} from 'node:crypto';
import {EventEmitter} from 'node:events';
import {XMLParser} from 'fast-xml-parser';

const read=file=>fs.readFileSync(file,'utf8');
const files=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?files(`${dir}/${e.name}`):[`${dir}/${e.name}`]);
const parser=new XMLParser({ignoreAttributes:false,parseTagValue:false});
const metadata=files('force-app').filter(f=>f.endsWith('.xml')).concat('manifest/package.xml').sort();
const flows={P10_Start:'Nueva oportunidad',P10_Workspace:'Espacio comercial',P10_ApplicationHistory:'Historial de aplicación del presupuesto'};

test('Los Flows muestran su función y conservan la fecha de entrevista',()=>{
 for(const [api,title]of Object.entries(flows)){
  const flow=parser.parse(read(`force-app/main/default/flows/${api}.flow-meta.xml`)).Flow;
  assert.equal(flow.label,title);
  assert.equal(flow.interviewLabel,`${title} {!$Flow.CurrentDateTime}`);
 }
});

test('Etiquetas y enlaces visibles usan nombres comerciales en todos los metadatos',()=>{
 for(const file of metadata){
  const source=read(file);
  for(const [,tag,value]of source.matchAll(/<(label|pluralLabel|relationshipLabel|interviewLabel|fieldText)>(.*?)<\/\1>/gs)){
   // Los enlaces conservan sus rutas API y las pantallas sus referencias a variables.
   const visible=value.replace(/&lt;a href=.*?&gt;/g,'').replace(/\{![^}]+\}/g,'');
   assert.doesNotMatch(visible,/\bP\d+\b|\b(?:Managed|SeedKey|ProductName|ProductCode|Justification|Version|Key|Hash|Read|Save)\b/,`${file}: ${tag}`);
  }
 }
 for(const object of ['Opportunity','Quote'])assert.match(read(`force-app/main/default/objects/${object}/fields/P10_Workspace__c.field-meta.xml`),/Abrir espacio comercial/);
 assert.equal(parser.parse(read('force-app/main/default/tabs/P10_Start.tab-meta.xml')).CustomTab.label,'Nueva oportunidad');
});

function contracts(value){
 if(Array.isArray(value))return value.map(contracts);
 if(value&&typeof value==='object')return Object.fromEntries(Object.entries(value).filter(([key])=>!['label','pluralLabel','relationshipLabel','interviewLabel','fieldText'].includes(key)).map(([key,v])=>[key,contracts(v)]));
 return typeof value==='string'?value.replaceAll('Abrir P10','Abrir espacio comercial'):value;
}
test('APIs, relaciones, permisos efectivos y lógica declarativa conservan el contrato publicado',()=>{
 const records=metadata.map(file=>{
  const parsed=parser.parse(read(file));
  if(parsed.Group)delete parsed.Group.name;
  return [file,contracts(parsed)];
 });
 // Huella de la referencia publicada, excluyendo solo textos de presentación.
 const fingerprint=createHash('sha256').update(JSON.stringify(records)).digest('hex');
 assert.equal(fingerprint,'c4e4b0291c1650d797eb6a8f1ff0454c96db736549fbc255b4e9345c448e3ff2');
});

function catalog(){
 const state={book:{Id:'book',IsActive:true},products:[],entries:[],writes:[],foreignAutomation:false};
 const c={tooling:{query:async()=>({records:state.foreignAutomation?[{Name:'Foreign',DeveloperName:'Foreign'}]:[]})},
  query:async soql=>{
   if(soql.includes('COUNT()'))return {totalSize:soql.includes('FROM Product2')?state.products.length:state.entries.length};
   if(soql.includes('FROM Pricebook2'))return {records:[structuredClone(state.book)]};
   if(soql.includes('FROM Product2'))return {records:state.products.filter(p=>p.P10_SeedKey__c===soql.match(/P10_SeedKey__c='([^']+)'/)[1])};
   if(soql.includes('FROM PricebookEntry'))return {records:state.entries.filter(p=>p.Product2Id===soql.match(/Product2Id='([^']+)'/)[1]&&p.Pricebook2Id===state.book.Id)};
   throw Error('Consulta simulada desconocida: '+soql);
  },
  sobject:object=>({create:async row=>{state.writes.push({object,operation:'create'});const rows=object==='Product2'?state.products:state.entries;const Id=object+'-'+(rows.length+1);rows.push({Id,...structuredClone(row)});return {id:Id,success:true};},update:async row=>{assert.equal(object,'Pricebook2');state.writes.push({object,operation:'update'});Object.assign(state.book,row);return {success:true};}})
 };
 const connect=async alias=>{assert.equal(alias,'technical-test');return c;};connect.alias=role=>{assert.equal(role,'admin');return 'technical-test';};
 const run=async()=>{
  const output=[],errors=[],process={exitCode:0};
  await vm.runInNewContext(read('scripts/seed.cjs'),{require:name=>{assert.equal(name,'./connect.cjs');return connect;},console:{log:text=>output.push(JSON.parse(text)),error:text=>errors.push(text)},process});
  return {output,errors,exitCode:process.exitCode};
 };
 return {state,run};
}

test('La carga nueva genera seis productos comerciales con las claves y precios existentes',async()=>{
 const {state,run}=catalog();const result=await run();
 assert.equal(result.exitCode,0);assert.deepEqual(result.output,[{products:6,entries:6,createdProducts:6,createdEntries:6}]);
 assert.deepEqual(state.products.map(p=>p.ProductCode),['P10-A','P10-B','P10-C','P10-D','P10-E','P10-T']);
 assert.deepEqual(state.entries.map(p=>p.UnitPrice),[100,50,19.99,19.99,19.99,0.05]);
 assert.equal(state.products[0].Name,'Asesoría comercial');
 for(const product of state.products){assert.equal(product.P10_SeedKey__c,product.ProductCode);assert.doesNotMatch(product.Name,/P10|Precisión|Empate/);assert.match(product.Description,/fictici[oa]/);assert.ok(product.Description.length>55);}
});

test('Repetir la carga reconoce los mismos IDs y conserva todos los valores mantenidos',async()=>{
 const {state,run}=catalog();await run();
 Object.assign(state.products[0],{Name:'Asesoría personalizada',Description:'Descripción mantenida',IsActive:false,ProductCode:'P10-A-MANTENIDO'});
 Object.assign(state.entries[0],{UnitPrice:127,IsActive:false});
 const before=structuredClone(state);state.writes=[];
 const result=await run();assert.equal(result.exitCode,0);
 assert.deepEqual(result.output,[{products:6,entries:6,createdProducts:0,createdEntries:0}]);
 assert.deepEqual(state.products,before.products);assert.deepEqual(state.entries,before.entries);assert.deepEqual(state.writes,[]);
});

test('Una entrada ausente se completa sin modificar el producto existente',async()=>{
 const {state,run}=catalog();await run();state.entries.pop();state.products[5].Description='Descripción mantenida de la muestra';state.writes=[];
 const before=structuredClone(state.products);const result=await run();
 assert.equal(result.exitCode,0);assert.deepEqual(result.output,[{products:6,entries:6,createdProducts:0,createdEntries:1}]);
 assert.deepEqual(state.products,before);assert.equal(state.entries[5].Product2Id,state.products[5].Id);assert.equal(state.entries[5].UnitPrice,0.05);
});

test('Lista inactiva sembrada y automatización ajena se rechazan antes de escribir',async()=>{
 const {state,run}=catalog();await run();state.book.IsActive=false;state.writes=[];
 assert.match((await run()).errors.join(' '),/lista existente inactiva/);assert.deepEqual(state.writes,[]);
 state.foreignAutomation=true;assert.match((await run()).errors.join(' '),/Automatización ajena/);assert.deepEqual(state.writes,[]);
});

test('Una lista estándar vacía puede activarse y una clave duplicada se rechaza',async()=>{
 const {state,run}=catalog();state.book.IsActive=false;assert.equal((await run()).exitCode,0);assert.equal(state.book.IsActive,true);
 state.products.push({...state.products[0],Id:'duplicate'});state.writes=[];
 const result=await run();assert.equal(result.exitCode,1);assert.match(result.errors[0],/clave de producto duplicada/);assert.deepEqual(state.writes,[]);
});

test('La sesión de demostración genera mensajes funcionales y restaura la actividad',async()=>{
 const output=[],activated=[];const input={close(){},async *[Symbol.asyncIterator](){yield 'unknown';yield 'commercial';yield 'close';}};
 const process=new EventEmitter();process.stdin={isTTY:false};process.stdout={};
 const connect={alias:role=>`p10-${role}`};let restored=false;
 const withActors=async callback=>{try{await callback({activate:async alias=>activated.push(alias)});}finally{restored=true;}};
 await vm.runInNewContext(read('scripts/demo-session.cjs'),{require:name=>({'node:readline':{createInterface:()=>input},'./connect.cjs':connect,'./actor-session.cjs':withActors})[name],console:{log:text=>output.push(text),error:assert.fail},process});
 assert.deepEqual(activated,['p10-commercial']);assert.equal(restored,true);
 assert.match(output[0],/^Comercial: sesión de demostración/);assert.ok(output.some(t=>t.includes('función no admitida')));assert.match(output.at(-1),/actividad inicial restaurada/);
 assert.ok(output.every(t=>!t.includes('P10:')&&!t.includes('http')));
});

test('Nombres y mensajes generados no añaden numeración privada',()=>{
 const source=read('force-app/main/default/classes/P10_CommercialService.cls');
 assert.match(source,/new Opportunity\(Name=i\.name,CloseDate=/);assert.doesNotMatch(source,/name\.startsWith/);
 for(const file of [...files('scripts').filter(f=>f.endsWith('.cjs')),...files('force-app').filter(f=>/\.(cls|trigger)$/.test(f))]){
  assert.doesNotMatch(read(file),/P10:|P10 |\bE[1-9]\b|\bentrega\s+\d+\b/,file);
 }
});

function anchors(source){
 const counts=new Map();return [...source.matchAll(/^#{1,6}\s+(.+)$/gm)].map(([,text])=>{
  const slug=text.toLowerCase().replace(/[`*]/g,'').replace(/[^\p{L}\p{N}\s_-]/gu,'').replace(/\s/g,'-');
  const count=counts.get(slug)||0;counts.set(slug,count+1);return slug+(count?`-${count}`:'');
 });
}
test('Los enlaces y anclas locales resuelven tras el cambio de nombres de las guías',()=>{
 for(const file of ['README.md','AGENTS.md',...files('docs').filter(f=>f.endsWith('.md'))]){
  const source=read(file);assert.doesNotMatch(source,/C:\\Users\\|delivery-\d+\.md|\bP0[0-9]\b|\bentrega\s+\d+\b/i,file);
  for(const [,target]of source.matchAll(/\[[^\]]+\]\(([^)]+)\)/g)){
   if(/^[a-z]+:/i.test(target))continue;
   const [relative,anchor]=target.split('#');const resolved=relative?path.resolve(path.dirname(file),decodeURIComponent(relative)):file;
   assert.ok(fs.existsSync(resolved),`${file}: ${target}`);
   if(anchor)assert.ok(anchors(read(resolved)).includes(decodeURIComponent(anchor)),`${file}: ${target}`);
  }
 }
});

test('La matriz conserva nueve criterios con fecha y procedencia históricas',()=>{
 const source=read('docs/evidence/acceptance-v1.md');const rows=source.split('\n').filter(line=>/^\| [1-9]\. /.test(line));
 assert.equal(rows.length,9);for(const row of rows){assert.match(row,/p10-validation · 4\/12\/2026/);assert.match(row,/Aprobado/);}
 assert.match(source,/\.local\/validation\/delivery-4/);
 for(const file of ['README.md','docs/STATUS.md']){assert.match(read(file),/21279c9/);assert.match(read(file),/10 de diciembre de 2026/);}
});
