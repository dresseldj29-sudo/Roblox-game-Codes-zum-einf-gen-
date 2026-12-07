import {SlashCommandBuilder,PermissionFlagsBits,ChannelType,EmbedBuilder,ActionRowBuilder,ButtonBuilder,ButtonStyle} from "discord.js";
import {warn,getTicket,setClosed,ticket,getState,addUpdate,setGame,getGame} from "./services/store.js";
import {robloxUser,gameStatus} from "./services/roblox.js";
const C=0x78b9e8;
const E=(title,description)=>new EmbedBuilder().setColor(C).setTitle(title).setDescription(description).setTimestamp();
const ROLE_NAMES=["👑 Owner","🔧 Administrator","🛡️ Moderator","🎧 Supporter","⭐ VIP","💎 Premium","👨‍👩‍👧 Spieler","🤖 Bots"];
const GROUPS=[
["📢 INFORMATIONEN",["willkommen","regeln","ankündigungen","spiel-updates","server-status"],false],
["👨‍👩‍👧‍👦 COMMUNITY",["chat","bilder-und-videos","fragen-und-antworten","ideen-und-vorschläge"],false],
["🏡 ROBLOX-SPIEL",["spiel-news","bug-meldungen","spieler-suche","familien-und-jobs"],false],
["🎫 SUPPORT",["tickets","spiel-probleme","account-hilfe"],false],
["👑 TEAM",["team-chat","moderation","bot-logs","update-logs"],true],
["🔊 SPRACHKANÄLE",["Lobby","Familien-Runde","Team-Besprechung"],false]
];
export const commands=[
new SlashCommandBuilder().setName("setup-server").setDescription("Erstellt fehlende Rollen und Kanäle ohne bestehende zu verändern").setDefaultMemberPermissions(PermissionFlagsBits.ManageGuild),
new SlashCommandBuilder().setName("verifizieren").setDescription("Gibt dir die Spielerrolle"),
new SlashCommandBuilder().setName("ticket").setDescription("Erstellt ein privates Support-Ticket").addStringOption(o=>o.setName("thema").setDescription("Dein Anliegen").setRequired(true).setMaxLength(400)),
new SlashCommandBuilder().setName("ticket-schliessen").setDescription("Schließt das Ticket"),
new SlashCommandBuilder().setName("ticket-oeffnen").setDescription("Öffnet ein Ticket erneut"),
new SlashCommandBuilder().setName("warn").setDescription("Warnt ein Mitglied").addUserOption(o=>o.setName("mitglied").setDescription("Mitglied").setRequired(true)).addStringOption(o=>o.setName("grund").setDescription("Grund").setRequired(true)).setDefaultMemberPermissions(PermissionFlagsBits.ModerateMembers),
new SlashCommandBuilder().setName("timeout").setDescription("Setzt ein Mitglied auf Timeout").addUserOption(o=>o.setName("mitglied").setDescription("Mitglied").setRequired(true)).addIntegerOption(o=>o.setName("minuten").setDescription("Minuten").setRequired(true).setMinValue(1).setMaxValue(40320)).addStringOption(o=>o.setName("grund").setDescription("Grund")).setDefaultMemberPermissions(PermissionFlagsBits.ModerateMembers),
new SlashCommandBuilder().setName("kick").setDescription("Kickt ein Mitglied").addUserOption(o=>o.setName("mitglied").setDescription("Mitglied").setRequired(true)).addStringOption(o=>o.setName("grund").setDescription("Grund")).setDefaultMemberPermissions(PermissionFlagsBits.KickMembers),
new SlashCommandBuilder().setName("ban").setDescription("Bannt ein Mitglied").addUserOption(o=>o.setName("mitglied").setDescription("Mitglied").setRequired(true)).addStringOption(o=>o.setName("grund").setDescription("Grund")).setDefaultMemberPermissions(PermissionFlagsBits.BanMembers),
new SlashCommandBuilder().setName("vorschlag").setDescription("Reicht einen Vorschlag ein").addStringOption(o=>o.setName("text").setDescription("Vorschlag").setRequired(true).setMaxLength(1500)),
new SlashCommandBuilder().setName("bug").setDescription("Meldet einen Spielfehler").addStringOption(o=>o.setName("beschreibung").setDescription("Fehlerbeschreibung").setRequired(true).setMaxLength(1500)),
new SlashCommandBuilder().setName("ankuendigung").setDescription("Veröffentlicht eine Ankündigung").addStringOption(o=>o.setName("titel").setDescription("Titel").setRequired(true)).addStringOption(o=>o.setName("text").setDescription("Text").setRequired(true)).setDefaultMemberPermissions(PermissionFlagsBits.ManageGuild),
new SlashCommandBuilder().setName("update").setDescription("Veröffentlicht ein Spielupdate").addStringOption(o=>o.setName("version").setDescription("Version").setRequired(true)).addStringOption(o=>o.setName("aenderungen").setDescription("Änderungen").setRequired(true)).setDefaultMemberPermissions(PermissionFlagsBits.ManageGuild),
new SlashCommandBuilder().setName("roblox-user").setDescription("Zeigt ein öffentliches Roblox-Profil").addStringOption(o=>o.setName("name").setDescription("Roblox-Name").setRequired(true)),
new SlashCommandBuilder().setName("spielstatus").setDescription("Zeigt Spielname und Spielerzahl"),
new SlashCommandBuilder().setName("statistik").setDescription("Zeigt Discord-Statistiken"),
new SlashCommandBuilder().setName("warnungen").setDescription("Zeigt gespeicherte Warnungen").addUserOption(o=>o.setName("mitglied").setDescription("Mitglied").setRequired(true)).setDefaultMemberPermissions(PermissionFlagsBits.ModerateMembers),
new SlashCommandBuilder().setName("game").setDescription("Verbindet und verwaltet dein Roblox-Spiel").setDefaultMemberPermissions(PermissionFlagsBits.ManageGuild).addSubcommand(s=>s.setName("erstellen").setDescription("Registriert dein Roblox-Spiel für Live-Statusupdates").addStringOption(o=>o.setName("universe-id").setDescription("Universe-ID aus dem Roblox Creator Dashboard").setRequired(true)).addChannelOption(o=>o.setName("kanal").setDescription("Kanal für die Live-Spielkarte").addChannelTypes(ChannelType.GuildText))).addSubcommand(s=>s.setName("status").setDescription("Zeigt die gespeicherte Spielverbindung"))
new SlashCommandBuilder().setName("game-erstellen").setDescription("Verbindet dein Roblox-Spiel und zeigt Live-Statusupdates").setDefaultMemberPermissions(PermissionFlagsBits.ManageGuild).addStringOption(o=>o.setName("universe-id").setDescription("Universe-ID aus dem Roblox Creator Dashboard").setRequired(true)).addChannelOption(o=>o.setName("kanal").setDescription("Kanal für die Live-Spielkarte").addChannelTypes(ChannelType.GuildText)),
].map(x=>x.toJSON());
async function log(guild,text){const ch=process.env.LOG_CHANNEL_ID?await guild.channels.fetch(process.env.LOG_CHANNEL_ID).catch(()=>null):guild.channels.cache.find(c=>c.name==="bot-logs");if(ch?.isTextBased())await ch.send({embeds:[E("📋 Team-Protokoll",text)]}).catch(()=>{});}
async function ensureRole(guild,name){let r=guild.roles.cache.find(x=>x.name===name);if(!r)r=await guild.roles.create({name,reason:"Family Roleplay setup"});return r;}
async function ensureChannel(guild,name,type,parent,overwrites){let c=guild.channels.cache.find(x=>x.name===name&&x.type===type);if(!c)c=await guild.channels.create({name,type,parent:parent?.id,permissionOverwrites:overwrites||[],reason:"Family Roleplay setup"});return c;}
export async function executeCommand(i){
const g=i.guild,m=i.member,n=i.commandName;
if(!g)return i.reply({content:"Nur auf einem Server verfügbar.",ephemeral:true});
if(n==="game-erstellen"){
await i.deferReply({ephemeral:true});
const universeId=i.options.getString("universe-id").trim();
if(!/^\\d{5,20}$/.test(universeId))return i.editReply("Bitte gib eine gültige Roblox Universe-ID (nur Ziffern) an.");
const channel=i.options.getChannel("kanal")||g.channels.cache.find(c=>c.name==="server-status"&&c.isTextBased());
if(!channel?.isTextBased())return i.editReply("Bitte wähle einen Textkanal oder erstelle zuerst #server-status.");
let data;try{data=await gameStatus(universeId);}catch(e){return i.editReply("Roblox konnte die Universe-ID nicht prüfen: "+e.message);}
if(!data)return i.editReply("Zu dieser Universe-ID wurde kein öffentliches Roblox-Spiel gefunden. Prüfe die ID und die Veröffentlichungseinstellungen.");
const card=await channel.send({embeds:[E("🎮 "+data.name,"🔄 Live-Spielstatus wird geladen…\\nUniverse-ID: "+universeId)]});
setGame(g.id,{universeId,channelId:channel.id,messageId:card.id,gameName:data.name,createdBy:i.user.id,createdAt:Date.now()});
return i.editReply("Dein Roblox-Spiel **"+data.name+"** wurde verbunden. Die Live-Karte wird ab jetzt automatisch ungefähr jede Minute aktualisiert in "+channel+".");
}
if(n==="game"){
const sub=i.options.getSubcommand();
if(sub==="erstellen"){
await i.deferReply({ephemeral:true});
const universeId=i.options.getString("universe-id").trim();
if(!/^\d{5,20}$/.test(universeId))return i.editReply("Bitte gib eine gültige Roblox Universe-ID (nur Ziffern) an.");
const channel=i.options.getChannel("kanal")||g.channels.cache.find(c=>c.name==="server-status"&&c.isTextBased());
if(!channel?.isTextBased())return i.editReply("Bitte wähle einen Textkanal oder erstelle zuerst #server-status.");
let data;try{data=await gameStatus(universeId);}catch(e){return i.editReply("Roblox konnte die Universe-ID nicht prüfen: "+e.message);}
if(!data)return i.editReply("Zu dieser Universe-ID wurde kein öffentliches Roblox-Spiel gefunden. Prüfe die ID und die Veröffentlichungseinstellungen.");
const card=await channel.send({embeds:[E("🎮 "+data.name,"🔄 Live-Spielstatus wird geladen…\\nUniverse-ID: "+universeId)]});
setGame(g.id,{universeId,channelId:channel.id,messageId:card.id,gameName:data.name,createdBy:i.user.id,createdAt:Date.now()});
return i.editReply("Dein Roblox-Spiel **"+data.name+"** wurde verbunden. Die Live-Karte wird ab jetzt automatisch ungefähr jede Minute aktualisiert in "+channel+".");
}
const config=getGame(g.id);if(!config)return i.reply({content:"Noch kein Spiel verbunden. Nutze /game erstellen.",ephemeral:true});
try{const data=await gameStatus(config.universeId);if(!data)return i.reply({content:"Roblox-Spiel momentan nicht auffindbar.",ephemeral:true});return i.reply({embeds:[E("🎮 "+data.name,"**Aktive Spieler:** "+(data.playing??"unbekannt")+"\\n**Besuche:** "+(data.visits??"unbekannt")+"\\n**Universe-ID:** "+config.universeId+"\\n**Live-Kanal:** <#"+config.channelId+">")]});}
catch(e){return i.reply({content:"Statusabfrage fehlgeschlagen: "+e.message,ephemeral:true});}
}
if(n==="setup-server"){
await i.deferReply({ephemeral:true});const made=[];
for(const name of ROLE_NAMES){if(!g.roles.cache.some(r=>r.name===name)){await ensureRole(g,name);made.push("Rolle "+name);}}
for(const [cat,names,privateCat] of GROUPS){
const category=await ensureChannel(g,cat,ChannelType.GuildCategory,null,[]);
for(const name of names){
const voice=cat==="🔊 SPRACHKANÄLE";let perms=[];
if(privateCat){perms=[{id:g.roles.everyone.id,deny:[PermissionFlagsBits.ViewChannel]}];for(const role of g.roles.cache.filter(r=>["👑 Owner","🔧 Administrator","🛡️ Moderator","🎧 Supporter"].includes(r.name)).values())perms.push({id:role.id,allow:[PermissionFlagsBits.ViewChannel,PermissionFlagsBits.SendMessages,PermissionFlagsBits.ReadMessageHistory]});}
const before=g.channels.cache.find(c=>c.name===name&&c.type===(voice?ChannelType.GuildVoice:ChannelType.GuildText));
await ensureChannel(g,name,voice?ChannelType.GuildVoice:ChannelType.GuildText,category,perms);if(!before)made.push("Kanal "+name);
}}
await i.editReply("Setup abgeschlossen. Neu erstellt: "+(made.join(", ")||"nichts; alles vorhanden")+". Bestehende Kanäle/Rollen wurden nicht verändert.");await log(g,"Serverstruktur geprüft von "+i.user.tag);return;
}
if(n==="verifizieren"){const r=await ensureRole(g,process.env.VERIFIED_ROLE_NAME||"👨‍👩‍👧 Spieler");await m.roles.add(r);return i.reply({content:"Du bist verifiziert! Willkommen bei Family Roleplay 🏡",ephemeral:true});}
if(n==="ticket"){
await i.deferReply({ephemeral:true});const category=g.channels.cache.find(c=>c.name==="🎫 SUPPORT"&&c.type===ChannelType.GuildCategory);
const staff=g.roles.cache.filter(r=>["👑 Owner","🔧 Administrator","🛡️ Moderator","🎧 Supporter"].includes(r.name));
const overwrites=[{id:g.roles.everyone.id,deny:[PermissionFlagsBits.ViewChannel]},{id:i.user.id,allow:[PermissionFlagsBits.ViewChannel,PermissionFlagsBits.SendMessages,PermissionFlagsBits.ReadMessageHistory,PermissionFlagsBits.AttachFiles]},...Array.from(staff.values(),r=>({id:r.id,allow:[PermissionFlagsBits.ViewChannel,PermissionFlagsBits.SendMessages,PermissionFlagsBits.ReadMessageHistory]}))];
const ch=await g.channels.create({name:"ticket-"+i.user.username.toLowerCase().replace(/[^a-z0-9-]/g,"").slice(0,70),type:ChannelType.GuildText,parent:category?.id,permissionOverwrites:overwrites});
ticket(ch.id,{owner:i.user.id,closed:false,createdAt:Date.now()});
await ch.send({content:"<@"+i.user.id+">",embeds:[E("🎫 Support-Ticket","**Thema:** "+i.options.getString("thema")+"\nBitte beschreibe dein Problem. Das Team meldet sich.")],components:[new ActionRowBuilder().addComponents(new ButtonBuilder().setCustomId("ticket:close").setLabel("Ticket schließen").setStyle(ButtonStyle.Danger))]});
return i.editReply("Ticket erstellt: "+ch);
}
if(n==="ticket-schliessen"||n==="ticket-oeffnen"){
const t=getTicket(i.channelId);if(!t)return i.reply({content:"Kein Ticket erkannt.",ephemeral:true});
if(t.owner!==i.user.id&&!m.permissions.has(PermissionFlagsBits.ManageChannels))return i.reply({content:"Keine Berechtigung.",ephemeral:true});
const closed=n==="ticket-schliessen";setClosed(i.channelId,closed);await i.channel.permissionOverwrites.edit(t.owner,{SendMessages:!closed});await log(g,"Ticket "+(closed?"geschlossen":"wieder geöffnet")+" von "+i.user.tag);return i.reply({embeds:[E(closed?"🔒 Ticket geschlossen":"🔓 Ticket geöffnet",closed?"Ticket wurde geschlossen.":"Der Ersteller kann wieder schreiben.")]});
}
if(["warn","timeout","kick","ban"].includes(n)){
const target=await g.members.fetch(i.options.getUser("mitglied").id).catch(()=>null);if(!target)return i.reply({content:"Mitglied nicht gefunden.",ephemeral:true});
if(target.id===i.user.id||target.id===g.ownerId||target.roles.highest.position>=m.roles.highest.position)return i.reply({content:"Diese Moderationsaktion ist nicht erlaubt.",ephemeral:true});
const reason=i.options.getString("grund")||"Kein Grund angegeben";
if(n==="warn"){const count=warn(target.id,reason,i.user.id);await log(g,"Warnung für "+target.user.tag+": "+reason);return i.reply({embeds:[E("⚠️ Verwarnung",target.user.tag+" wurde verwarnt. Warnungen: "+count+"\nGrund: "+reason)]});}
if(n==="timeout")await target.timeout(i.options.getInteger("minuten")*60000,reason);
if(n==="kick")await target.kick(reason);
if(n==="ban")await target.ban({reason});
await log(g,n+" für "+target.user.tag+" von "+i.user.tag+": "+reason);return i.reply({embeds:[E("🛡️ Moderation",n+" erfolgreich für "+target.user.tag+". Grund: "+reason)]});
}
if(n==="vorschlag"||n==="bug"){
const channel=g.channels.cache.find(c=>c.name===(n==="bug"?"bug-meldungen":"ideen-und-vorschläge"));const dest=channel?.isTextBased()?channel:i.channel;
const msg=await dest.send({embeds:[E(n==="bug"?"🐞 Bug-Meldung":"💡 Community-Vorschlag",i.options.getString(n==="bug"?"beschreibung":"text")).setFooter({text:"Von "+i.user.tag})]});
if(n==="vorschlag"){await msg.react("👍");await msg.react("👎");}await log(g,n+" von "+i.user.tag);return i.reply({content:"Danke! Veröffentlicht: "+msg.url,ephemeral:true});
}
if(n==="ankuendigung"||n==="update"){
if(!m.permissions.has(PermissionFlagsBits.ManageGuild))return i.reply({content:"Keine Berechtigung.",ephemeral:true});
const channel=g.channels.cache.find(c=>c.name===(n==="update"?"spiel-updates":"ankündigungen"));if(!channel?.isTextBased())return i.reply({content:"Zielkanal fehlt. Nutze /setup-server.",ephemeral:true});
const version=i.options.getString("version");const title=n==="update"?"🚀 Update "+version:i.options.getString("titel");const body=i.options.getString(n==="update"?"aenderungen":"text");
const msg=await channel.send({embeds:[E(title,body)]});if(n==="update")addUpdate({version,body,at:Date.now(),url:msg.url});await log(g,"Veröffentlicht: "+title);return i.reply({content:"Veröffentlicht: "+msg.url,ephemeral:true});
}
if(n==="roblox-user"){await i.deferReply();try{const u=await robloxUser(i.options.getString("name"));if(!u)return i.editReply("Roblox-Benutzer nicht gefunden.");return i.editReply({embeds:[E("🎮 Roblox-Profil","**Name:** "+u.name+"\n**Anzeigename:** "+u.displayName+"\n**User-ID:** "+u.id+"\n[Profil öffnen](https://www.roblox.com/users/"+u.id+"/profile)")]});}catch(e){return i.editReply("Roblox-Abfrage fehlgeschlagen: "+e.message);}}
if(n==="spielstatus"){await i.deferReply();try{const game=await gameStatus();if(!game)return i.editReply("Spiel nicht gefunden.");return i.editReply({embeds:[E("🏡 Roblox-Spielstatus","**Spiel:** "+game.name+"\n**Aktive Spieler:** "+(game.playing??"unbekannt")+"\n**Besuche:** "+(game.visits??"unbekannt")+"\n**Universe-ID:** "+game.id)]});}catch(e){return i.editReply("Spielstatus nicht verfügbar: "+e.message);}}
if(n==="statistik")return i.reply({embeds:[E("📊 Serverstatistik","Mitglieder: "+g.memberCount+"\nTextkanäle: "+g.channels.cache.filter(c=>c.type===ChannelType.GuildText).size+"\nSprachkanäle: "+g.channels.cache.filter(c=>c.type===ChannelType.GuildVoice).size+"\nGespeicherte Updates: "+getState().updates.length)]});
if(n==="warnungen"){const u=i.options.getUser("mitglied");const list=getState().warnings[u.id]||[];return i.reply({embeds:[E("⚠️ Warnungen für "+u.tag,list.length?list.map((w,k)=>(k+1)+". "+w.reason).join("\n"):"Keine Warnungen gespeichert.")],ephemeral:true});}
}
export async function handleButton(i){if(i.customId!=="ticket:close")return;const t=getTicket(i.channelId);if(!t)return i.reply({content:"Ticket nicht gefunden.",ephemeral:true});if(t.owner!==i.user.id&&!i.memberPermissions?.has(PermissionFlagsBits.ManageChannels))return i.reply({content:"Keine Berechtigung.",ephemeral:true});setClosed(i.channelId,true);await i.channel.permissionOverwrites.edit(t.owner,{SendMessages:false});return i.reply({embeds:[E("🔒 Ticket geschlossen","Mit /ticket-oeffnen kann das Team es erneut öffnen.")]});}
export async function handleJoin(member){const channel=process.env.WELCOME_CHANNEL_ID?await member.guild.channels.fetch(process.env.WELCOME_CHANNEL_ID).catch(()=>null):member.guild.channels.cache.find(c=>c.name==="willkommen");if(channel?.isTextBased())await channel.send({embeds:[E("🏡 Willkommen bei Family Roleplay!", "Schön, dass du da bist, "+member+"! Lies zuerst #regeln und nutze danach /verifizieren.")]});}
