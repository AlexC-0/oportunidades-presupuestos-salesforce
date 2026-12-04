import test from 'node:test';
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);const connect=require('../scripts/connect.cjs');
const org='O'.repeat(15);const hubRecord='R'.repeat(15);const future=new Date(Date.now()+86400000*20).toISOString().slice(0,10);
const pin={orgId:org,scratchInfoId:hubRecord};const valid={Id:hubRecord,ScratchOrg:org,Status:'Active',ExpirationDate:future};
test('La identidad se compara por ID, aceptando sus formas de 15 y 18 caracteres',()=>{connect.equalId(org+'ABC',org,'organización');assert.throws(()=>connect.equalId('X'.repeat(15),org,'organización'),/discrepancia/);});
test('La procedencia debe corresponder al registro y organización previamente vinculados',()=>{connect.registration(valid,pin);assert.throws(()=>connect.registration({...valid,ScratchOrg:'X'.repeat(15)},pin),/discrepancia/);assert.throws(()=>connect.registration({...valid,Id:'X'.repeat(15)},pin),/discrepancia/);});
test('Un registro inactivo o caducado impide continuar',()=>{assert.throws(()=>connect.registration({...valid,Status:'Deleted'},pin),/no activo/);assert.throws(()=>connect.registration({...valid,ExpirationDate:'2000-01-01'},pin),/caducada/);});
