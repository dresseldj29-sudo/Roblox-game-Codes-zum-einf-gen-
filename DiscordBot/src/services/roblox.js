export async function robloxUser(username){
 const r=await fetch("https://users.roblox.com/v1/usernames/users",{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({usernames:[username],excludeBannedUsers:true})});
 if(!r.ok)throw new Error("Roblox API HTTP "+r.status);
 const u=(await r.json()).data?.[0];if(!u)return null;
 const d=await fetch("https://users.roblox.com/v1/users/"+u.id);if(!d.ok)throw new Error("Roblox profile HTTP "+d.status);return d.json();
}
export async function gameStatus(universeId=process.env.ROBLOX_UNIVERSE_ID){
 if(!universeId)throw new Error("Universe-ID fehlt. Nutze /game erstellen.");
 const r=await fetch("https://games.roblox.com/v1/games?universeIds="+encodeURIComponent(universeId));
 if(!r.ok)throw new Error("Roblox Games API HTTP "+r.status);
 return (await r.json()).data?.[0]||null;
}
