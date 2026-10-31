
tfm.exec.disableAutoNewGame(true)
tfm.exec.disableAutoShaman(true)
tfm.exec.disableAutoTimeLeft(true)
tfm.exec.disableAfkDeath(true)
image_list={}
shop_empt={}

tfm.exec.newGame("@801")
tfm.exec.setGameTime(7777)
for i,drag in ipairs({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61}) do

    x='<p> <img height="40" width="40" src="http://cdn.miceforce.com/image/foto_character_'..drag..'" /><br><br><br><br>!character '..drag
    table.insert(shop_empt,x)
end
SHOP_TEXT=table.concat(shop_empt,'')
function Contains(set, key)
    return set[key] ~= nil
end
lcls={}
function eventNewGame()

    for k,v in pairs(tfm.get.room.playerList) do
        eventNewPlayer(k)
        end
end

function eventNewPlayer(name)
-- The first join callback can run before the asynchronous map load finishes.
if tfm.get.room.xmlMapInfo.mapCode ~= 801 then return end
if lcls[name] == nil then
        lcls[name]={}
        end
 system.sendBots(name)
for k,v in pairs(image_list) do
id=tfm.exec.addImage("foto_character_"..v["P"],"%"..k,25,25,name)
lcls[name][k]=id
--system.addCharacter(k,v["P"],name)
end

    if (tfm.get.room.playerList[name].isDead) then tfm.exec.respawnPlayer(name) end
end

function eventPlayerDied ( playerName)
 tfm.exec.respawnPlayer(playerName)
end

function eventChatCommand(name,command)
local arg={}

for argument in command:gmatch("[^%s]+") do
table.insert(arg,argument)
end
if arg[1]=="character" then
if tonumber(arg[2])then
    if Contains(image_list,name) then

    for k,v in pairs(tfm.get.room.playerList) do

        if  lcls[k] ~= nil  and  lcls[k][name] ~= nil then

        tfm.exec.removeImage(1)
        tfm.exec.removeImage(tonumber(lcls[k][name]),k)
        end
    end
        end
---tfm.exec.removeImage(1)
        dd=tfm.exec.addImage("foto_character_".. tostring(math.floor(tonumber(arg[2]))),"%"..name,-25,-40)
           for k,v in pairs(tfm.get.room.playerList) do
            if lcls[k] == nil then
                   lcls[k]={}
                   end
    lcls[k][name]=dd
           end

    image_list[name]={id=dd,P=tonumber(arg[2])} ---{id=system.addCharacter(name,tonumber(arg[2])),P=tonumber(arg[2])}
else
tfm.exec.chatMessage("<R>[#] [Error]<Bl> Wrong number.",name)

end
elseif arg[1]=="characters" then
     ui.addLog(SHOP_TEXT,name)


elseif arg[1]=="remove" then
if image_list[name] ~= nil  then
        tfm.exec.removeImage(image_list[name]["id"])
     image_list[name]=nil

     end
end
end

system.disableChatCommandDisplay("remove")
system.disableChatCommandDisplay("character")
system.disableChatCommandDisplay("characters")

