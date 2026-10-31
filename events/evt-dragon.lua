tfm.exec.disableAutoShaman(true)
tfm.exec.disablePhysicalConsumables(true)
arttir = 0
players = {}

function main()
	map = '<C><P H="2225" mc="" Ca="" d="x_transformice/x_evt/x_evt_06/jobnpcgy/premier plan.png" D="x_transformice/x_evt/x_evt_06/jobnpcgy/dragon.jpg" /><Z><S><S H="450" L="160" Y="334" c="1" X="129" P="0,0,,,,0,0,0" T="9" i="-20,0,x_transformice/x_evt/x_evt_06/jobnpcgy/lumiere.png" N="" /><S H="10" o="" L="500" i="355,-502,x_transformice/x_evt/x_evt_06/jobnpcgy/tete.png" X="250" P="0,0,0.3,0.2,0,0,0,0" T="12" Y="560" N="" /><S X="350" H="50" o="" L="300" i="-200,-57,x_transformice/x_evt/x_evt_06/jobnpcgy/arbre.png" P="0,0,0.3,0.2,0,0,0,0" T="12" Y="1265" N="" /><S X="350" H="40" o="324650" L="130" i="-10,-15,x_transformice/x_evt/x_evt_06/jobnpcgy/patte4.png" c="3" P="1,5,0.3,0.2,0,1,9999,9999" T="12" Y="1200" N="" /><S H="130" o="324650" L="40" i="0,0,x_transformice/x_evt/x_evt_06/jobnpcgy/patte3.png" c="4" X="405" P="1,0,0.3,0.2,40,0,9999,9999" T="12" Y="1154" /><S H="130" X="414" o="324650" L="40" i="-15,0,x_transformice/x_evt/x_evt_06/jobnpcgy/patte2.png" c="4" P="1,0,0.3,0.2,-30,0,9999,9999" T="12" Y="1081" /><S X="301" o="324650" L="129" i="-130,-180,x_transformice/x_evt/x_evt_06/jobnpcgy/dragon morceau.png" c="4" H="10" P="0,0,0.3,0.2,0,0,0,0" T="13" Y="867" /><S H="130" o="324650" L="40" Y="728" c="4" X="729" P="1,0,0.3,0.2,-30,0,9999,9999" T="12" i="-15,0,x_transformice/x_evt/x_evt_06/jobnpcgy/patte2.png" /><S H="130" X="776" o="324650" L="40" Y="831" c="4" P="1,0,0.3,0.2,-20,0,9999,9999" T="12" i="0,-20,x_transformice/x_evt/x_evt_06/jobnpcgy/patte3.png" /><S X="757" o="324650" L="130" Y="913" c="3" H="40" P="1,5,0.3,0.2,-40,1,9999,9999" T="12" i="-10,-15,x_transformice/x_evt/x_evt_06/jobnpcgy/patte4.png" N="" /><S X="690" o="324650" L="10" Y="675" c="4" H="10" P="0,0,0.3,0.2,0,0,0,0" T="13" i="-50,-50,x_transformice/x_evt/x_evt_06/jobnpcgy/patte1.png" /><S X="356" o="" L="130" Y="224" H="40" P="0,0,0.3,0.2,-50,0,0,0" T="12" /><S H="40" X="442" o="" L="130" Y="193" P="0,0,0.3,0.2,10,0,0,0" T="12" /><S H="40" X="325" o="" L="150" Y="340" P="0,0,0.3,0.2,-70,0,0,0" T="12" /><S H="40" o="" L="150" Y="329" X="329" P="0,0,0.3,0.2,-95,0,0,0" T="12" /><S H="40" o="" L="130" Y="225" X="563" P="0,0,0.3,0.2,20,0,0,0" T="12" /><S X="663" H="40" o="" L="100" Y="270" P="0,0,0.3,0.2,30,0,0,0" T="12" /><S X="724" H="40" o="" L="130" Y="344" P="0,0,0.3,0.2,65,0,0,0" T="12" /><S X="776" o="" L="130" Y="455" H="40" P="0,0,0.3,0.2,65,0,0,0" T="12" /><S H="20" o="" L="60" Y="582" X="515" P="0,0,0,0.2,40,0,0,0" T="12" /><S X="560" H="20" o="" L="100" Y="642" P="0,0,0,0.2,60,0,0,0" T="12" /><S X="620" o="" L="100" Y="713" H="20" P="0,0,0,0.2,40,0,0,0" T="12" /><S X="601" o="" L="100" Y="993" H="20" P="0,0,0,0.2,130,0,0,0" T="12" /><S H="20" X="558" o="" L="100" Y="1033" P="0,0,0,0.2,140,0,0,0" T="12" /><S H="20" X="665" o="" L="80" Y="992" P="0,0,0,0.2,215,0,0,0" T="12" /><S H="20" o="" L="80" Y="1040" X="727" P="0,0,0,0.2,220,0,0,0" T="12" /><S X="778" H="20" o="" L="80" Y="1097" P="0,0,0,0.2,235,0,0,0" T="12" /><S H="10" o="" L="300" Y="1099" c="3" X="124" P="0,0,0,0.2,14,0,0,0" T="12" /><S X="427" H="50" o="" L="500" Y="1514" P="0,0,0,0.2,-33,0,0,0" T="12" /><S X="479" o="" L="500" Y="1463" H="50" P="0,0,0,0.2,-40,0,0,0" T="12" /><S H="50" X="183" o="" L="100" Y="1679" P="0,0,0,0.2,-40,0,0,0" T="12" /><S H="10" o="" L="50" Y="1712" X="122" P="0,0,0,0.2,-55,0,0,0" T="12" /><S X="26" H="10" o="" L="150" Y="1769" P="0,0,0,0.2,38,0,0,0" T="12" /><S X="99" o="" L="50" Y="1834" H="10" P="0,0,0.3,0.2,50,0,0,0" T="12" /><S H="10" o="" L="160" Y="1935" X="46" P="0,0,0.3,0.2,-45,0,0,0" T="12" /><S X="97" o="" L="22" Y="1861" H="10" P="0,0,0.3,0.2,0,0,0,0" T="13" /><S H="50" X="681" o="" L="100" Y="1276" P="0,0,0,0.2,-70,0,0,0" T="12" /><S H="50" o="" L="100" Y="1222" X="684" P="0,0,0,0.2,-90,0,0,0" T="12" /><S X="653" H="50" o="" L="100" Y="1137" P="0,0,0,0.2,-120,0,0,0" T="12" /><S X="622" o="" L="100" Y="1104" H="50" P="0,0,0,0.2,-140,0,0,0" T="12" /><S H="50" X="581" o="" L="100" Y="1074" P="0,0,0,0.2,-150,0,0,0" T="12" /><S H="50" X="23" o="" L="300" Y="1062" c="3" P="0,0,0,0.2,14,0,0,0" T="12" /><S X="-73" o="" L="300" Y="1012" c="3" H="50" P="0,0,0,0.2,14,0,0,0" T="12" /><S H="50" o="" L="100" Y="1245" X="366" P="0,0,0.3,0.2,0,0,0,0" T="12" /><S X="278" H="52" o="" L="104" Y="1259" P="0,0,0.3,0.2,-15,0,0,0" T="12" /><S X="174" o="" L="100" Y="1290" H="50" P="0,0,0.3,0.2,-35,0,0,0" T="12" /><S H="50" X="100" o="" L="100" Y="1342" P="0,0,0.3,0.2,-35,0,0,0" T="12" /><S X="521" H="50" o="" L="70" Y="1276" P="0,0,0.3,0.2,20,0,0,0" T="12" /><S X="538" o="" L="50" Y="1292" H="30" P="0,0,0.3,0.2,20,0,0,0" T="12" /><S H="50" o="" L="350" Y="1920" X="335" P="0,0,0.3,0.2,0,0,0,0" T="12" /><S H="50" o="" L="100" Y="1950" X="675" P="0,0,0,0.2,-205,0,0,0" T="12" /><S X="724" H="50" o="" L="100" Y="1920" P="0,0,0,0.2,-215,0,0,0" T="12" /><S X="665" H="30" o="" L="100" Y="1980" P="0,0,0,0.2,-165,0,0,0" T="12" /><S X="511" o="" L="300" Y="2102" H="50" P="0,0,0,0.2,0,0,0,0" T="12" /><S H="50" X="317" o="" L="100" Y="2113" P="0,0,0,0.2,-13,0,0,0" T="12" /><S H="50" o="" L="100" Y="2148" X="236" P="0,0,0,0.2,-33,0,0,0" T="12" /><S X="171" H="50" o="" L="100" Y="2205" P="0,0,0,0.2,-50,0,0,0" T="12" /><S X="545" o="" L="100" Y="2083" H="50" P="0,0,0,0.2,-20,0,0,0" T="12" /><S H="50" X="600" o="" L="100" Y="2041" P="0,0,0,0.2,-40,0,0,0" T="12" /><S H="50" o="" L="100" Y="2011" X="623" P="0,0,0,0.2,-60,0,0,0" T="12" /><S X="892" H="100" o="" L="350" Y="1501" P="0,0,0.3,0.2,-20,0,0,0" T="12" /><S X="716" o="" L="50" Y="1570" H="100" P="0,0,0.3,0.2,-30,0,0,0" T="12" /><S H="100" X="699" o="" L="30" Y="1582" P="0,0,0.3,0.2,-50,0,0,0" T="12" /><S X="450" H="51" o="" L="101" Y="1267" P="0,0,0.3,0.2,25,0,0,0" T="12" /><S X="205" o="324650" L="60" Y="1025" c="4" P="1,0,0.3,0.2,0,0,0,0" m="" T="13" /><S X="205" H="10" o="ffffff" L="10" Y="1080" c="4" P="1,0,0.3,0.2,0,1,0,0" m="" T="12" /><S X="500" o="324650" L="100" Y="800" c="4" P="1,0,0.3,0.2,0,0,0,0" m="" T="13" /><S X="500" H="10" o="ffffff" L="10" Y="895" c="4" P="1,0,0.3,0.2,0,1,0,0" m="" T="12" /></S><D><DC X="284" Y="535" /><DS X="393" Y="2056" /></D><O><O C="22" X="374" P="0" Y="1197" /><O C="14" X="434" P="0" Y="1118" /><O C="11" X="388" P="0" Y="1029" /><O C="12" P="0" X="205" Y="1025" /><O C="11" P="0" X="700" Y="681" /><O C="14" P="0" X="754" Y="776" /><O C="22" P="0" X="796" Y="882" /><O C="12" P="0" X="500" Y="800" /></O><L><JR M1="64" M2="65" P1="205,1080" /><JP M1="65" M2="3" AXIS="1,0" /><JR M1="66" M2="67" P1="500,895" /><JP M1="67" M2="9" AXIS="1,0" /></L></Z></C>'
	tfm.exec.newGame(map)
end

function eventNewPlayer(n) 
	ui.setMapName("Chinese New Year", n) 
	tfm.exec.addImage("chinesenewyearcollectable.14551", "?5", 100, 300, n, -90)
	players[n]={ 
		aldin = false
	}
end

function eventEmotePlayed(n, id)
	if id == 9 then
		if (tfm.get.room.playerList[n].x>=195 and tfm.get.room.playerList[n].x<= 490 and tfm.get.room.playerList[n].y>=1880 and tfm.get.room.playerList[n].y<=1880) then
			system.giveTitle(n, 3458)
		end

	elseif id == 6 then
		if (tfm.get.room.playerList[n].x>=247 and tfm.get.room.playerList[n].x<= 487 and tfm.get.room.playerList[n].y>=540 and tfm.get.room.playerList[n].y<=540) then
			system.giveTitle(n, 3460)
		end

	elseif id == 0 then
		if (tfm.get.room.playerList[n].x>=350 and tfm.get.room.playerList[n].x<= 500 and tfm.get.room.playerList[n].y>=110 and tfm.get.room.playerList[n].y<=150) then
			system.giveTitle(n, 3461)
		end

	elseif id == 2 then
		if (tfm.get.room.playerList[n].x>=200 and tfm.get.room.playerList[n].x<= 250 and tfm.get.room.playerList[n].y>=1220 and tfm.get.room.playerList[n].y<=1225) then
			system.giveTitle(n, 3462)
		end
	end
end

function eventNewGame()
	for n,p in pairs(tfm.get.room.playerList) do
		eventNewPlayer(n)
	end
end

function eventLoop()
	arttir = arttir + 1
	if arttir >= 5 then
		for n,p in pairs(tfm.get.room.playerList) do
			if not tfm.get.room.playerList[n].isDead then
				if not players[n].aldin then
					if (math.abs(120 - tfm.get.room.playerList[n].x) < 50 and math.abs(300 - tfm.get.room.playerList[n].y) < 50) then
						tfm.exec.removeImage(-90, n)
						system.giveConsumables(n, 2235, 1)
						system.giveConsumables(n, 2240, 1)
						system.giveConsumables(n, 2349, 1)
						system.giveTitle(n, 3459)
						players[n].aldin = true
					end
				end
			end
		end
	end
end

main()