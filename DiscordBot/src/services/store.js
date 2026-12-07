import fs from "node:fs";
import path from "node:path";
const dir=process.env.DATA_DIR||"./data";
fs.mkdirSync(dir,{recursive:true});
const file=path.join(dir,"state.json");
let state={warnings:{},tickets:{},updates:[],games:{}};
try{if(fs.existsSync(file))state={...state,...JSON.parse(fs.readFileSync(file,"utf8"))};}catch(e){console.error("State load failed",e);}
export function getState(){return state;}
export function save(){const tmp=file+".tmp";fs.writeFileSync(tmp,JSON.stringify(state,null,2));fs.renameSync(tmp,file);}
export function warn(id,reason,by){state.warnings[id]??=[];state.warnings[id].push({reason,by,at:Date.now()});save();return state.warnings[id].length;}
export function ticket(id,data){state.tickets[id]=data;save();}
export function getTicket(id){return state.tickets[id];}
export function setClosed(id,value){if(!state.tickets[id])return false;state.tickets[id].closed=value;save();return true;}
export function addUpdate(item){state.updates.unshift(item);state.updates=state.updates.slice(0,100);save();}

export function setGame(guildId,config){state.games??={};state.games[guildId]=config;save();}
export function getGame(guildId){return state.games?.[guildId]||null;}
export function getGames(){return state.games||{};}
