-- Gifts: altar de nubes. El mapa queda integrado para evitar mapas ausentes.
local MAP = [=[<C><P L="800" H="400" F="0"/><Z><S><S T="12" X="400" Y="390" L="800" H="30" P="0,0,0.3,0,0,0,0,0" o="29384F"/><S T="12" X="400" Y="373" L="800" H="6" P="0,0,0.3,0,0,0,0,0" o="D9BA71"/><S T="12" X="400" Y="350" L="150" H="40" P="0,0,0.3,0,0,0,0,0" o="596B87"/><S T="12" X="400" Y="319" L="120" H="22" P="0,0,0.3,0,0,0,0,0" o="71839E"/><S T="12" X="400" Y="270" L="84" H="80" P="0,0,0.3,0,0,0,0,0" o="566780"/><S T="12" X="400" Y="225" L="110" H="12" P="0,0,0.3,0,0,0,0,0" o="D9BA71"/><S T="12" X="400" Y="205" L="270" H="28" P="0,0,0.3,0,0,0,0,0" o="71839E"/><S T="12" X="400" Y="188" L="286" H="8" P="0,0,0.3,0,0,0,0,0" o="F3D48A"/><S T="12" X="140" Y="333" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="140" Y="326" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="207" Y="291" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="207" Y="284" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="263" Y="249" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="263" Y="242" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="660" Y="333" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="660" Y="326" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="593" Y="291" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="593" Y="284" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="537" Y="249" L="75" H="12" P="0,0,0.3,0,0,0,0,0" o="98ABC3"/><S T="12" X="537" Y="242" L="75" H="3" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="400" Y="167" L="212" H="28" P="0,0,0.3,0,0,0,0,0" o="DCEBFA"/><S T="13" X="314" Y="156" L="29" H="29" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="13" X="347" Y="140" L="37" H="37" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="13" X="391" Y="124" L="46" H="46" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="13" X="437" Y="139" L="38" H="38" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="13" X="479" Y="155" L="30" H="30" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="12" X="400" Y="169" L="170" H="10" P="0,0,0.3,0,0,0,0,0" o="F4F9FF"/><S T="12" X="45" Y="339" L="22" H="58" P="0,0,0.3,0,0,0,0,0" o="596B87"/><S T="12" X="45" Y="308" L="34" H="8" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/><S T="12" X="755" Y="339" L="22" H="58" P="0,0,0.3,0,0,0,0,0" o="596B87"/><S T="12" X="755" Y="308" L="34" H="8" P="0,0,0.3,0,0,0,0,0" o="E2C77E"/></S><D><DS X="100" Y="350"/></D><O/></Z></C>]=]
tfm.exec.disableAutoShaman(true)
tfm.exec.disableAutoNewGame(true)
tfm.exec.disableAutoTimeLeft(true)
tfm.exec.disableAutoScore(true)
tfm.exec.disableAfkDeath(true)

function eventNewGame()
    tfm.exec.setUIMapName("<J><b>GIFTS</b> <BL>| Altar de las nubes")
    tfm.exec.setGameTime(3600)
end

function eventPlayerDied(name)
    tfm.exec.respawnPlayer(name)
end

function eventNewPlayer(name)
    tfm.exec.chatMessage("<J>Bienvenido a <b>#gifts</b>. <BL>El altar de las nubes te espera arriba.", name)
end

tfm.exec.newGame(MAP)
