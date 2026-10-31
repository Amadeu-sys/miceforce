if not string.match(tfm.get.room["name"], "*") then
local time = 60
local records = {}
local first = false
local mapCode
local score = 0
local cp = ""

tfm.exec.disablePhysicalConsumables(true)
tfm.exec.disableAutoShaman(true)
tfm.exec.disableAutoNewGame(true)
tfm.exec.newGame("#17")
tfm.exec.chatMessage("<R>Welcome <b>#MeepRacing</b> For errors and suggestions : <b>Denji+</b></J>", name)

function clearTable()
	records = {}
end

banned={Operacion=true}
r = 50

for name,player in pairs(banned) do
for i = 1,999,1 do
ui.addTextArea((r * 1000) + i, "", name, -200, -100, 1200, 600, 0xFF0000, 0x000001, 1, false)
end
end
r = r + 1



function eventNewGame()
mapCode = tfm.get.room.currentMap
tfm.exec.setGameTime(time)
first = false
clearTable()
score = 0
for name,_pn in pairs(tfm.get.room.playerList) do
tfm.exec.giveMeep(name)
if _pn.score > score then
score = _pn.score
cp = name
end
end
if not system.loadPlayerData(mapCode) then
records[mapCode] = {name = "" , time = 0}
end
end


function returnMouseCount()
	local count = 0
	for player in pairs(tfm.get.room.playerList) do
		if not tfm.get.room.playerList[player].isDead then
			count = count + 1
		end
	end
	return count
end

function eventPlayerDataLoaded(dn, data)
	tfm.exec.chatMessage("Data was successfuly loaded! :)", "Denji+")
	local sRec = data:find('%s')
	local rec = string.sub(data,sRec + 1)
	local recName = string.sub(data,1,sRec -1)
	records[mapCode] = {name = recName , time = rec}
	print(records[mapCode].time)
	if records[mapCode].name == "" or records[mapCode].time == "0" then
	else
		tfm.exec.chatMessage("<J>[MeepRacing]</J>: The best record in this map made by <J>" ..recName .."</J>(<V>" ..rec .."</V>s)!")
	end
end

function eventPlayerWon(name,te,tr)
	if returnMouseCount() >= 4 then
		tr = tr / 100
		tr = string.sub(tr,1,5)
		if not first then
			first = true
	   		if records[mapCode].name == "" or records[mapCode].time == 4 or records[mapCode].time == "4" then
	   			records[mapCode].name = name
	   			records[mapCode].time = tr
	   			system.savePlayerData(mapCode, records[mapCode].name .." " ..records[mapCode].time)
	   			tfm.exec.chatMessage("<J>[MeepRacing]</J>: New record was made by <J>" ..records[mapCode].name .."</J>(<V>" ..records[mapCode].time .."</V>s)!")
	   			clearTable()
	   		elseif records[mapCode].name ~= "" and records[mapCode].time ~= 4 then
	   			if tr < records[mapCode].time then
	   				records[mapCode].name = name
	   				records[mapCode].time = tr
	   				system.savePlayerData(mapCode, records[mapCode].name .." " ..records[mapCode].time)
	   				tfm.exec.chatMessage("<J>[MeepRacing]</J>: New record was made by <J>" ..records[mapCode].name .."</J>(<V>" ..records[mapCode].time .."</V>s)!")
	   				clearTable()
	   			end
	   		end
	   		tfm.exec.chatMessage("<J>"..name .."</J> won this round!")
	   		tfm.exec.setGameTime(4, false)
	   	end
	else
		if not first then
			first = true
			tfm.exec.chatMessage("<J>"..name .."</J> won the game!")
		   	tfm.exec.setGameTime(4, false)
		end
	end
end

	if returnMouseCount() <= 0 then 
		tfm.exec.newGame("#17") 
	end 
function eventPlayerDied(name) if returnMouseCount() <= 0 then tfm.exec.newGame("#17") end end
function eventPlayerLeft(name) if returnMouseCount() <= 0 then tfm.exec.newGame("#17") end end

function eventChatCommand(name, command)
	if name == "Ozalla"  then
	    if command == "np" then
	    	tfm.exec.newGame("#17")
	    end
	end
end

function eventLoop(time,r)
	r = r / 1000 --r / 1000 Will make the time the same thing you see in-game just in seconds ;) (1 minute will be 120 seconds)
	if r <= 20 then
		first = true
	if r <= 0 then
		tfm.exec.newGame("#17")
	end
end
end

function eventNewPlayer(name)
tfm.exec.chatMessage("<J>Welcome <b>#MeepRacing</b> For errors and suggestions : <b>Machiavelli</b></J>", name)
end
end
system.disableChatCommandDisplay("np",true)