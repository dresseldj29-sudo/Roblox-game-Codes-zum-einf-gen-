import "dotenv/config";
import {Client,GatewayIntentBits,Events,REST,Routes,EmbedBuilder} from "discord.js";
import {commands,executeCommand,handleButton,handleJoin} from "./commands.js";
import express from "express";
const required=["DISCORD_TOKEN","CLIENT_ID","GUILD_ID"];
for(const k of required)if(!process.env[k])throw new Error("Missing environment variable "+k);
const client=new Client({intents:[GatewayIntentBits.Guilds,GatewayIntentBits.GuildMembers]});
const rest=new REST({version:"10"}).setToken(process.env.DISCORD_TOKEN);
const app=express();app.get("/health",(req,res)=>res.json({ok:client.isReady(),bot:client.user?.tag||null}));
app.get("/api/updates",async(req,res)=>{res.json([]);});
app.listen(Number(process.env.PORT||8080),"0.0.0.0");
client.once(Events.ClientReady,async c=>{
 console.log("Logged in as "+c.user.tag);
 try{await rest.put(Routes.applicationGuildCommands(process.env.CLIENT_ID,process.env.GUILD_ID),{body:commands});console.log("Slash commands registered");}
 catch(e){console.error("Command registration failed",e);}
});
client.on(Events.InteractionCreate,async i=>{
 try{
  if(i.isChatInputCommand())await executeCommand(i);
  else if(i.isButton())await handleButton(i);
 }catch(e){console.error("Interaction failed",e);const msg={content:"Der Befehl konnte nicht ausgeführt werden. Das Team wurde über den Fehler informiert.",ephemeral:true};if(i.deferred||i.replied)await i.followUp(msg).catch(()=>{});else await i.reply(msg).catch(()=>{});}
});
client.on(Events.GuildMemberAdd,member=>handleJoin(member).catch(console.error));
client.login(process.env.DISCORD_TOKEN);
