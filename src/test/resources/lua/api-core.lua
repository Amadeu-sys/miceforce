-- Manual smoke test: paste into /lua in a test room.
-- Tests only the first compatibility block; it does not certify all modules.
local panel = 69001
local popup = 69002
local picker = 69003

local function show(message, player)
    ui.addTextArea(panel,
        "<b>API Lua: prueba del bloque base</b><br>" .. message ..
        "<br><a href='event:popup'>Popup</a> | " ..
        "<a href='event:color'>Color</a> | " ..
        "<a href='event:close'>Cerrar y detener</a>",
        player, 15, 35, 420, 95, nil, nil, 0.85, true)
end

function eventNewPlayer(name)
    system.bindKeyboard(name, 32, true, true)
    system.bindMouse(name, true)
    show("Pulsa espacio o haz clic en el mapa.", name)
end

function eventKeyboard(name, key, down, x, y)
    if key == 32 and down then
        show("Tecla: " .. key .. " | Coordenadas: " .. x .. ", " .. y, name)
    end
end

function eventMouse(name, x, y)
    show("Mouse: " .. x .. ", " .. y, name)
end

function eventTextAreaCallback(id, name, callback)
    if id ~= panel then return end
    if callback == "popup" then
        ui.addPopup(popup, 2, "Escribe algo para comprobar eventPopupAnswer:", name, 180, 130, 350, true)
    elseif callback == "color" then
        ui.showColorPicker(picker, name, 0x20C0A0, "Prueba de color")
    elseif callback == "close" then
        for player in pairs(tfm.get.room.playerList) do
            system.bindKeyboard(player, 32, true, false)
            system.bindMouse(player, false)
        end
        ui.removeTextArea(panel)
        system.exit()
    end
end

function eventPopupAnswer(id, name, answer)
    if id == popup then show("Popup: " .. answer, name) end
end

function eventColorPicked(id, name, color)
    if id == picker then show("Selector: " .. id .. " | Color: " .. color, name) end
end

assert(tfm.enum.particle.star == 29 and tfm.enum.ground.ice == 1)
for name in pairs(tfm.get.room.playerList) do eventNewPlayer(name) end
system.newTimer(function(id)
    print("Timer OK", id, tfm.get.room.currentMap, tfm.get.room.maxPlayers)
end, 1000, false)
