import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {XMLParser,XMLValidator} from 'fast-xml-parser';
const parser=new XMLParser({ignoreAttributes:false,parseTagValue:false});
function files(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?files(path.join(dir,e.name)):[path.join(dir,e.name)]);}
const xml=files('force-app').filter(f=>f.endsWith('.xml')).concat('manifest/package.xml');
test('Los metadatos son XML válido y conservan el espacio de nombres Salesforce',()=>{for(const f of xml){const text=fs.readFileSync(f,'utf8');assert.equal(XMLValidator.validate(text),true,f);assert.ok(text.includes('http://soap.sforce.com/2006/04/metadata'),f);}});
test('El manifiesto incluye cada campo propio y cada componente desplegable',()=>{const pkg=parser.parse(fs.readFileSync('manifest/package.xml','utf8')).Package;const types=Object.fromEntries(pkg.types.map(t=>[t.name,Array.isArray(t.members)?t.members:[t.members]]));for(const f of xml.filter(p=>p.endsWith('.field-meta.xml'))){const parts=f.split(path.sep);const object=parts[parts.indexOf('objects')+1];const name=path.basename(f).replace('.field-meta.xml','');assert.ok(types.CustomObject.includes(object)||types.CustomField.includes(object+'.'+name),f);}for(const f of xml.filter(p=>p.includes(path.sep+'permissionsets'+path.sep)))assert.ok(types.PermissionSet.includes(path.basename(f).replace('.permissionset-meta.xml','')),f);});
test('Las conexiones y evidencias privadas están excluidas de Git y del despliegue',()=>{assert.match(fs.readFileSync('.gitignore','utf8'),/^\.local\//m);assert.match(fs.readFileSync('.gitignore','utf8'),/^\.sf\//m);assert.match(fs.readFileSync('.forceignore','utf8'),/^\.local\/\*\*/m);const p=JSON.parse(fs.readFileSync('sfdx-project.json','utf8'));assert.deepEqual(p.packageDirectories,[{path:'force-app',default:true}]);});
test('La documentación mínima hace explícitos alcance, instalación y estado',()=>{for(const name of ['README.md','AGENTS.md','docs/PROJECT_BRIEF.md','docs/STATUS.md','docs/DECISIONS.md','docs/INSTALLATION.md','docs/DEMO.md','docs/evidence/delivery-1.md','docs/evidence/delivery-2.md','docs/evidence/delivery-3.md'])assert.ok(fs.readFileSync(name,'utf8').trim().length>120,name);});
