function main()
	tfm.exec.disableAutoShaman(true)
	--tfm.exec.disableAfkDeath(true)
	--tfm.exec.disableAutoNewGame(true)
	--tfm.exec.disableAutoTimeLeft(true)
	tfm.exec.disablePhysicalConsumables(true)
	players = {}
	ornament = {380, 150} 
	progress = 0 	
	yasayanlar = {}
	anan = 0
	hedef = 0
	fisek = false
	bitti = false
	map = '<C><P L="3200" Ca="" /><Z><S><S X="346" Y="393" L="688" H="22" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="200" Y="364" L="295" H="37" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="317" Y="325" L="39" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="272" Y="325" L="39" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="144" Y="325" L="39" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="99" Y="324" L="39" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="219" Y="321" L="42" H="19" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="184" Y="320" L="29" H="23" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="696" Y="375" L="60" H="14" T="0" P="0,0,0.3,0.2,-25,0,0,0" m="" /><S X="750" Y="355" L="60" H="14" T="0" P="0,0,0.3,0.2,-15,0,0,0" m="" /><S X="808" Y="345" L="60" H="14" T="0" P="0,0,0.3,0.2,-5,0,0,0" m="" /><S X="867" Y="343" L="60" H="14" T="0" P="0,0,0.3,0.2,0,0,0,0" m="" /><S X="926" Y="343" L="60" H="14" T="0" P="0,0,0.3,0.2,0,0,0,0" m="" /><S X="986" Y="346" L="60" H="14" T="0" P="0,0,0.3,0.2,7,0,0,0" m="" /><S X="1043" Y="358" L="60" H="14" T="0" P="0,0,0.3,0.2,16,0,0,0" m="" /><S X="1098" Y="378" L="60" H="14" T="0" P="0,0,0.3,0.2,23,0,0,0" m="" /><S X="1444" Y="392" L="648" H="17" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="3159" Y="254" L="82" H="291" T="9" P="0,0,,,,0,0,0" m="" /><S X="2834" Y="206" L="568" H="11" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2506" Y="130" L="86" H="259" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2602" Y="171" L="75" H="12" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2663" Y="181" L="26" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2849" Y="176" L="260" H="49" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2988" Y="188" L="23" H="30" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="3010" Y="198" L="24" H="17" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2908" Y="381" L="365" H="16" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2842" Y="353" L="146" H="45" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2638" Y="348" L="59" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2691" Y="362" L="36" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2586" Y="359" L="36" H="10" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2330" Y="268" L="443" H="18" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2091" Y="403" L="648" H="17" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2690" Y="394" L="1020" H="17" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="2910" Y="365" L="146" H="45" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="3025" Y="353" L="132" H="45" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="1603" Y="-11" L="3194" H="22" T="12" P="0,0,0.3,0.2,0,0,0,0" o="324650" m="" /><S X="3205" Y="192" L="427" H="10" T="12" P="0,0,0.3,0.2,90,0,0,0" o="324650" m="" /><S X="68" Y="272" L="146" H="10" T="12" P="0,0,0.3,0.2,90,0,0,0" o="324650" m="" /><S X="114" Y="180" L="159" H="10" T="12" P="0,0,0.3,0.2,-11,0,0,0" o="324650" m="" /><S X="269" Y="176" L="159" H="10" T="12" P="0,0,0.3,0.2,8,0,0,0" o="324650" m="" /><S X="2024" Y="581" L="648" H="17" T="12" P="0,0,0.3,0.2,36,0,0,0" o="324650" m="" /><S X="1914" Y="569" L="648" H="17" T="12" P="0,0,0.3,0.2,-33,0,0,0" o="324650" m="" /></S><D><DS X="2045" Y="379" /></D><O></O></Z></C>'
	tfm.exec.newGame(map)
	
end

translation = {
    ["EN"] = {
        ["lyric1"] = "Good tidings we bring",
        ["lyric2"] = "To you and your kin",
        ["lyric3"] = "Good tidings for Christmas",
        ["lyric4"] = "And a happy New Year",
        ["lyric5"] = "We wish you a Merry Christmas",
        ["lyric6"] = "And a happy New Year",
        ["santaNPC"] = "Santa Claus",
        ["mN"] = "North Pole <g> | <n>Progress : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a>]<n> Welcome to the North Pole! Here, you can visit Starbucks to drink some coffee or buy food for my dear reindeers. You can also have fun in the karaoke lounge, it's all up to you! However, don't forget to help us decorate the Christmas tree. When you find an ornament, put them in the bags which are placed next to the Christmas tree in the town.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a>]<n> Oh! Also don't forget to pay me a visit , I have special gifts for you!!",
        ["alreadyReceived"] = "<r>You have already received your gift.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Santa Claus</a> gave you <b>${ornamentAmount} ornaments</b> and <b>${consumableAmount} consumables</b>",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>You have ${ornamentAmount} ornament(s). Put them in the bags which are placed next to the Christmas tree in the town.</font>",
        ["karaokeStage"] = "<r>You need to be on the stage first.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menu</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ You have ${starAmount} star(s)</a>",
        ["eggnogLatteTitle"] = "<j>Eggnog Latte<bl> -<vp> 10 stars",
        ["eggnogLatteDesc"] = "<rose>Gift: three ornaments",
        ["candyCaneTitle"] = "<j>Candy Cane<bl> -<vp> 8 stars",
        ["candyCaneDesc"] = "<rose>You can feed the reindeers with this. Gift: an ornament",
        ["carrotTitle"] = "<j>Carrot<bl> -<vp> 2 stars",
        ["carrotDesc"] = "<rose>You can feed the reindeers with this.",
        ["buyButton"] = "Buy",
        ["howToEarnStars"] = "<ch>You can earn stars by singing the Christmas song on the karaoke lounge.",
        ["candyCaneAnnounce"] = "<vp>You have ${candyCaneAmount} candy cane(s).",
        ["carrotAnnounce"] = "<vp>You have ${carrotAmount} carrot(s).",
        ["reindeersFed"] = "<fc>• [Santa's Reindeers]<n> Thanks for feeding us!",
        ["noReindeerFood"] = "<r>You don't have any reindeer food.",
        ["alreadyFed"] = "<r>You already fed them.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a><r>] <n>Ho ho ho! Thank you my fellow mice! You have successfully finished decorating the Christmas tree! I hope you had fun!",
        ["clickOnBarista"] = "<rose>Welcome to Starbucks, ${name}. Click on the barista to see the menu.",
        ["clickOnStartButton"] = "<rose>Welcome to the Karaoke Lounge, ${name}. Click the START button and let audience feel the Christmas spirit!",
        ["task1"] = "<j>Go to the left and sit next to Santa Claus.",
        ["task2"] = "<j>and after that, go to the Karaoke Lounge.",
        ["task3"] = "<j>Go to the Starbucks.",
        ["task4"] = "<j>Go to the left and feed the reindeers.",
        ["task5"] = "<j>If you have any ornaments, don't forget to put these into the bags which are placed next to the Christmas tree in the town."

    },

    ["TR"] = {
        ["lyric1"] = "iyi haber getiririz",
        ["lyric2"] = "Sana ve akrabalarına",
        ["lyric3"] = "Noel için iyi haberler",
        ["lyric4"] = "Ve mutlu bir yıl",
        ["lyric5"] = "Size mutlu noeller diliyorum",
        ["lyric6"] = "Ve mutlu bir yıl",
        ["santaNPC"] = "Noel Baba",
        ["mN"] = "Kuzey Kutbu <g> | <n>İlerleme : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Noel Baba\">Noel Baba</a>]<n> Kuzey kutbuna hoş geldin! Burada, kahve içmek için veya rengeyiklerime yiyecek satın almak için Starbucks'a gidebilir, veya Karaoke salonunda eğlenebilirsiniz. Her şey size bağlı! Fakat, bize noel ağacını süslemede yardım etmeyi unutma. Bir süs bulduğunda, onları kent meydanındaki çam ağacının yanına yerleştirilmiş çantalara at.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Noel Baba\">Noel Baba</a>]<n> Aa! Ayrıca sakın beni ziyaret etmeyi unutma, senin için özel hediyelerim var!!",
        ["alreadyReceived"] = "<r>Hediyeni zaten aldın.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Noel Baba\">Noel Baba</a> sana <b>${ornamentAmount} süs</b> ve <b>${consumableAmount} envanter eşyası</b> verdi.",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>${ornamentAmount} süsün var. Hemen gidip kent meydanındaki çam ağacının yanındaki çantalara koy.</font>",
        ["karaokeStage"] = "<r>İlk önce sahneye çıkmalısınız.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menü</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ ${starAmount} yıldızın var</a>",
        ["eggnogLatteTitle"] = "<j>Eggnog Latte<bl> -<vp> 10 yıldız",
        ["eggnogLatteDesc"] = "<rose>Hedite: 3 tane süs",
        ["candyCaneTitle"] = "<j>Şeker Kamışı<bl> -<vp> 8 yıldız",
        ["candyCaneDesc"] = "<rose>Bununla rengeyiklerini besleyebilirsin. Hediye: bir tane süs",
        ["carrotTitle"] = "<j>Havuç<bl> -<vp> 2 yıldız",
        ["carrotDesc"] = "<rose>Bununla rengeyiklerini besleyebilirsin.",
        ["buyButton"] = "Satın al",
        ["howToEarnStars"] = "<ch>Karaoke salonunda şarkı söyleyerek yıldız kazanabilirsin.",
        ["candyCaneAnnounce"] = "<vp>${candyCaneAmount} şeker kamışın var.",
        ["carrotAnnounce"] = "<vp>${carrotAmount} havucun var.",
        ["reindeersFed"] = "<fc>• [Noel Baba'nın Rengeyikleri]<n> Bizi beslediğin için teşekkürler!",
        ["noReindeerFood"] = "<r>Hiç rengeyiği yiyeceğin yok.",
        ["alreadyFed"] = "<r>Onları zaten besledin.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Noel Baba\">Noel Baba</a><r>] <n>Ho ho ho! Teşekkür ederim! Noel ağacını süslemeyi başarıyla tamamladınız! Umarım eğlenmişsinizdir!",
        ["clickOnBarista"] = "<rose>Starbucks'a hoş geldin ${name}. Barista'ya tıklayarak menüyü açabilirsin.",
        ["clickOnStartButton"] = "<rose>Karaoke salonuna hoş geldin ${name}. Seyircilere noel ruhunu yaşatmaya başlamak için START butonuna tıkla",
        ["task1"] = "<j>Sol tarafa git ve noel babanın yanına otur.",
        ["task2"] = "<j>ve daha sonra, Karaoke salonuna git.",
        ["task3"] = "<j>Starbucks'a git.",
        ["task4"] = "<j>Sol tarafa git ve rengeyiklerini besle.",
        ["task5"] = "<j>Eğer süsün varsa, onları kent meydanındaki çam ağacının yanındaki çantalara koy."
    },

	["HU"] = {
       	["lyric1"] = "Kis karácsony, nagy karácsony,",
        ["lyric2"] = "Kisült-e már a kalácsom?",
        ["lyric3"] = "Ha kisült már, ide véle,",
        ["lyric4"] = "Hadd egyem meg melegébe.",
        ["lyric5"] = "Kellemes karácsonyi ünnepeket",
        ["lyric6"] = "És boldog új évet!",
        ["santaNPC"] = "Télapó",
        ["mN"] = "Északi-sark<g> | <n>Folyamatban : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Télapó</a>]<n> Üdv az Északi-sarkon! Itt ellátogathatsz a Starbucksba, hogy megihass egy kávét, vagy vehess élelmet a rénszarvasaimnak. Továbbá jól szórakozhatsz a Karaoke Bárban is, de minden rajtad múlik! Azonban ne felejts el segíteni nekünk feldíszíteni a Karácsonyfát. Ha találsz egy díszt, tedd a táskákba amelyek a Karácsonyfa mellé vannak helyezve a városban.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Télapó</a>]<n> Oh! Továbbá ne felejts el meglátogatni, különleges ajándékaim vannak számodra!!",
        ["alreadyReceived"] = "<r>Már megkaptad az ajándékod.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Télapó</a> adott neked <b>${ornamentAmount} ornaments</b> és <b>${consumableAmount} consumables</b>", 
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>Jelenleg ${ornamentAmount} ereklyéd van. Tedd be őket a csomagokba amelyek a Karácsonyfa mellett vannak.</font>",
        ["karaokeStage"] = "<r>Az első helyen kell lenned a színpadon.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menü</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ Jelenleg ${starAmount} csillagod van.</a>",
        ["eggnogLatteTitle"] = "<j>Tojáslikőr<bl> -<vp> 10 csillag",
        ["eggnogLatteDesc"] = "<rose>Ajándék: három ereklye",
        ["candyCaneTitle"] = "<j>Cukorpálca<bl> -<vp> 8 csillag",
        ["candyCaneDesc"] = "<rose>Ezzel meg tudod etetni a rénszarvasokat. Ajándék: egy ereklye",
        ["carrotTitle"] = "<j>Répa<bl> -<vp> 2 csillag",
        ["carrotDesc"] = "<rose>Ezzel meg tudod etetni a rénszarvasokat.",
        ["buyButton"] = "Vedd meg",
        ["howToEarnStars"] = "<ch>Szerezhetsz csillagokat, ha karácsonyi dalokat énekelsz a Karaoke Bárban.",
        ["candyCaneAnnounce"] = "<vp>Jelenleg ${candyCaneAmount} cukorpálcád van.",
        ["carrotAnnounce"] = "<vp>Jelenleg ${carrotAmount} répád van.",
        ["reindeersFed"] = "<fc>• [Télapó rénszarvasai]<n> Köszönjük, hogy megetettél minket!",
        ["noReindeerFood"] = "<r>Nincs rénszarvas élelmed.",
        ["alreadyFed"] = "<r>Már megetetted őket.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a><r>] <n>Ho ho ho! Köszönöm, egértársaim! Sikeresen feldíszítettétek a Karácsonyfát! Remélem jól éreztétek magatokat!",
        ["clickOnBarista"] = "<rose>Üdv a Starbucksban, ${name}. Kattints a  baristára, hogy lásd a menüt.",
        ["clickOnStartButton"] = "<rose>Üdv a Karaoke Bárban, ${name}. Kattints a START gombra és hagyd, hogy a közönség érezze a Karácsony szellemét!",
 		["task1"] = "<j>Menj el balra és ülj a Mikulás mellé.",
        ["task2"] = "<j>ezután menj el a Karaoké szobába.",
        ["task3"] = "<j>Menj el a Starbucksba.",
        ["task4"] = "<j>Menj el balra és etesd meg a rénszarvasokat.",
        ["task5"] = "<j>Hogyha van bármilyen díszed is, ne feledd őket beletenni a zsákba ami a városban lévő karácsonyfa alatt található."
    },

    ["PL"] = {
        ["lyric1"] = "W świąteczne dni magiczna jest miłości moc",
        ["lyric2"] = "Gdy dzielimy ją wśród ludzi wokół nas",
        ["lyric3"] = "Najlepsze prezenty ukryte są w sercach",
        ["lyric4"] = "W cudowną noc zatrzymaj się i w siebie patrz",
        ["lyric5"] = "Największy dar ukryty w sercu masz",
        ["lyric6"] = "Najlepsze prezenty ukryte są w sercach",
        ["santaNPC"] = "Święty Mikołaj",
        ["mN"] = "Biegun Północny <g> | <n>Postęp : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Święty Mikołaj</a>]<n> Witajcie na moim Biegunie Północnym! Możecie u nas zwiedzić Starbucks by móc napić się trochę kawy i kupić jedzenie dla moich reniferów. Możecie do tego zabawić się na naszej scenie, wybór jest Wasz! Pamiętajcie jednak, że naszym głównym zadaniem jest udekorowanie świątecznej choinki. Jak znajdziecie jakieś ozdoby, włóżcie je do worków, które znajdziecie blisko choinki.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Święty Mikołaj</a>]<n> Ach! Nie zapomnijcie też wpaść do mnie, mam dla Was kilka niespodzianek!",
        ["alreadyReceived"] = "<r>Otrzymano już nagrodę.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Święty Mikołaj</a> podarował Ci <b>${ornamentAmount} dekoracji</b> i <b>${consumableAmount} przedmiotów</b>",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>Masz ${ornamentAmount} różnych dekoracji. Zanieś je do worków blisko choinki.</font>",
        ["karaokeStage"] = "<r>Musisz najpierw wejść na scenę.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menu</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ Posiadasz ${starAmount} gwiazdek</a>",
        ["eggnogLatteTitle"] = "<j>Latte Egg Nog<bl> -<vp> 10 gwiazdek",
        ["eggnogLatteDesc"] = "<rose>Otrzymasz 3 dekoracje",
        ["candyCaneTitle"] = "<j>Cukierek<bl> -<vp> 8 stars",
        ["candyCaneDesc"] = "<rose>Można tym nakarmić renifery.",
        ["carrotTitle"] = "<j>Marchewka<bl> -<vp> 2 stars",
        ["carrotDesc"] = "<rose>Można tym nakarmić renifery.",
        ["buyButton"] = "Kup",
        ["howToEarnStars"] = "<ch>Możesz otrzymać gwiazdki śpiewając na scenie.",
        ["candyCaneAnnounce"] = "<vp>Masz przy sobie ${candyCaneAmount} cukierków.",
        ["carrotAnnounce"] = "<vp>Masz przy sobie ${carrotAmount} marchewek.",
        ["reindeersFed"] = "<fc>• [Renifery Mikołaja]<n> Dziękujemy!",
        ["noReindeerFood"] = "<r>Nie masz jedzenia dla reniferów.",
        ["alreadyFed"] = "<r>Renifery zostały już przez Ciebie nakarmione.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a><r>] <n>Ho ho ho! Dziękuję, myszki! Udało Wam się udekorować świąteczną choinkę! Mam nadzieję, że bawiliście się świetnie!",
        ["clickOnBarista"] = "<rose>Witaj w Starbucks, ${name}. Kliknij na baristę żeby otworzyć Menu.",
        ["clickOnStartButton"] = "<rose>Witaj na scenie karaoke, ${name}. Kliknij przycisk START i pokaż swoją świąteczną aurę!",
        ["task1"] = "<j>Idź w lewo i usiądź obok Świętego Mikołaja.",
        ["task2"] = "<j>Po tym, udaj się w stronę sceny Karaoke.",
        ["task3"] = "<j>Odwiedź Starbucks.",
        ["task4"] = "<j>Idź na lewo i nakarm renifery.",
        ["task5"] = "<j>Jeśli masz przy sobie jakieś dekoracje, nie zapomnij je odłożyć do worków które znajdują się blisko świątecznej choinki."
    },

    ["BR"] = {
		["lyric1"] = "Nós trazemos boas notícias",
		["lyric2"] = "Para você e seus parentes",
		["lyric3"] = "Boas notícias para o Natal",
		["lyric4"] = "E um feliz Ano Novo",
		["lyric5"] = "Desejamos-lhe um Feliz Natal",
		["lyric6"] = "E um feliz Ano Novo",
		["santaNPC"] = "Papai Noel",
		["mN"] = "Pólo Norte <g> | <n> Progresso: <CH> ${progress}/${hedef}",
		["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Papai Noel</a>]<n> Bem-vindo(a) ao Pólo Norte!  Aqui, você pode visitar o Starbucks para tomar um delicioso café ou comprar uma saborosa comida para minhas queridas renas. Você pode também se divertir no karaokê, tudo aqui depende de você! No entanto, não se esqueça de nos ajudar a decorar a árvore de Natal. Sempre você encontrar um enfeite, coloque-o nos sacos que estão colocados ao lado da árvore de Natal na cidade. ",
		["announce2"] = "<r> [<a href=\"event:x_mj;Santa Claus\"> Papai Noel </a>] <n> Oops! Também não se esqueça de me fazer uma pequena visitinha, eu tenho muuuitos presentes especiais para você!! ",
		["alreadyReceived"] = "<r>Você já recebeu o seu presente.",
		["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">O Papai Noel</a> lhe deu <b>${ornamentAmount} enfeites</b> e <b>${consumableAmount} consumíveis</b>",
		["ornamentAnnounce"] = "<font color='#FEB1FC'>Você tem ${ornamentAmount} enfeites. Coloque eles nos sacos que estão posicionados ao lado da árvore de Natal na cidade.</font>",
		["karaokeStage"] = "<r>Primeiro, você precisa estar encima do palco.",
		["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menu</font></p>",
		["starAmount"] = "<p align=\"center\">⭐ Você tem ${starAmount} estrelas</a>",
		["eggnogLatteTitle"] = "<j>Eggnog Latte<bl> -<vp> 10 estrelas",
		["eggnogLatteDesc"] = "<rose>Gift: três enfeites",
		["candyCaneTitle"] = "<j>Candy Cane<bl> -<vp> 8 estrelas",
		["candyCaneDesc"] = "<rose>Você pode alimentar as renas com isso. Gift: um enfeite",
		["carrotTitle"] = "<j>Carrot<bl> -<vp> 2 estrelas",
		["carrotDesc"] = "<rose>Você pode alimentas as renas com isso.",
		["buyButton"] = "Comprar",
		["howToEarnStars"] = "<ch>Você pode estar ganhando estrelas cantando a música natalina no karaokê.",
		["candyCaneAnnounce"] = "<vp>Você tem ${candyCaneAmount} bengalas doces(s).",
		["carrotAnnounce"] = "<vp>Você tem ${carrotAmount} cenouras.",
		["reindeersFed"] = "<fc>• [Renas do Papai Noel]<n> Obrigado por nos alimentar!",
		["noReindeerFood"] = "<r>Você não tem nenhuma comida de rena.",
		["alreadyFed"] = "<r>Você já alimentou as renas.",
		["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a><r>] <n>Ho ho ho! Muuuito obrigado querido ratinho! Você acaba de completar e finalizar a decoração na árvore Natalina! Eu espero que você tenha se divertido muito!",
		["clickOnBarista"] = "<rose>Bem-vindo(a) ao Starbucks, ${name}. Clique no balconista para visualizar o menu.",
		["clickOnStartButton"] = "<rose>Seja bem-vindo(a) ao salão de karaokê, ${name}. Clique no botão START e deixe o público sentir o espírito de Natal!",
		["task1"] = "<j>Mova seu rato para à esquerda e sente-se ao lado do Papai Noel.",
        ["task2"] = "<j>Logo depois disso, vá para o salão de Karaoke.",
        ["task3"] = "<j>Vá para a Starbucks.",
        ["task4"] = "<j>Mova seu rato para à esquerda e alimente as renas.",
        ["task5"] = "<j>Se você tem enfeites decorativos, não se esqueça de colocá-los nos sacos que estão ao lado da Árvore de Natal."	
    },

    ["AR"] = {
        ["lyric1"] = "يوم ورا يوم",
        ["lyric2"] = "حبيبي",
        ["lyric3"] = "ما جاني نوم",
        ["lyric4"] = "حبيبي",
        ["lyric5"] = "كرسماس سعيد",
        ["lyric6"] = "سنة جديدة سعيدة",
        ["santaNPC"] = "Santa Claus",
        ["mN"] = "<g>القطب الشمالي | <n>تجميع : <CH>${progress}/${hedef}",
        ["announce1"] = "<n>, مرحبًا بك في القطب الشمالي! هنا <r>[<a href=\"event:x_mj;Santa Claus\">بابا نويل</a>] يمكنك زيارة ستاربكس لشرب بعض القهوة أو شراء الطعام  لأحبابي غزلان الرنة. يمكنك أيضا الاستمتاع في صالة الكاريوكي ، الأمر كله متروك لك! ومع ذلك ، لا تنسوا مساعدتنا في تزيين شجرة عيد الميلاد. عندما تجد زخرفة ، ضعها في الحقائب التي توضع بجوار شجرة الكريسماس في البلدة. <r>[<a href=\"event:x_mj;Santa Claus\">بابا نويل</a>]<n>",
        ["announce2"] = "<n>أوه! أيضا لا تنسى أن تقوم بزيارة عندي، لدي هدايا خاصة لك <r>[<a href=\"event:x_mj;Santa Claus\">بابا نويل</a>]",
        ["alreadyReceived"] = "<r>.لقد تلقيت هديتك بالفعل",
        ["santaGiftAnnounce"] = "<b>من الهدايا<b>${consumableAmount}</b>من  الزخارف(الحلي) و ${ornamentAmount}</b><ch> أعطاك <a href=\"event:x_mj;Santa Claus\">بابا نويل</a> •  ",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>. من الزخارف(الحلي) ضعها في الحقائب التي توضع بجوار شجرة عيد الميلاد في المدينة ${ornamentAmount} لديك </font>",
        ["karaokeStage"] = "<r>. يجب أن تكون على المسرح أولاً",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">قائمة ستاربكس</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ من النجوم ${starAmount} لديك</a>",
        ["eggnogLatteTitle"] = "<j>بيض بالجبن لاتيه<bl> -<vp>10عشرة من النجوم",
        ["eggnogLatteDesc"] = "<rose>(هدية: ثلاثة من الزخارف(الحلي",
        ["candyCaneTitle"] = "<j>عصي الحلوى<bl> -<vp> 8ثمانية من النجوم",
        ["candyCaneDesc"] = "<rose>(يمكنك تغذية الرنة مع هذا. هدية: زخرفة(الحلي",
        ["carrotTitle"] = "<j>جزرة <bl> -<vp> 2 نجمتين",
        ["carrotDesc"] = "<rose>يمكنك إطعام حيوانات الرنة مع هذا.",
        ["buyButton"] = "شراء",
        ["howToEarnStars"] = "<ch>يمكنك كسب النجوم عن طريق غناء أغنية عيد الميلاد في صالة الكاريوكي",
        ["candyCaneAnnounce"] = "<vp>من عصي الحلوى ${candyCaneAmount} لديك",
        ["carrotAnnounce"] = "<vp>من الجزر ${carrotAmount} لديك",
        ["reindeersFed"] = "<n>شكراً يا أبو الصحاب <fc> [حيوانات الرنة الجامدين] •",
        ["noReindeerFood"] = "<r>ليس لديك أي طعام لحيوانات الرنة",
        ["alreadyFed"] = "<r>لقد اطعمتهم بالفعل",
        ["successfullyFinished"] = "<n> هو هو هو! شكرا لك زملائي الفئران! لقد انتهيت بنجاح من تزيين شجرة عيد الميلاد! أتمنى أن تكون قد استمتعت<r>[<a href=\"event:x_mj;Santa Claus\">بابا نويل</a><r>]",
        ["clickOnBarista"] = "<rose>انقر على باريستا لرؤية القائمة ${name} مرحبًا بك في ستاربكس يا",
        ["clickOnStartButton"] = "<rose>انقر على زر البداية ودع الجمهور يشعر بروح عيد الميلاد ${name} مرحبًا بك يا",
        ["task1"] = "<j>اذهب إلى اليسار وأجلس بجانب بابا نويل",
        ["task2"] = "<j>وبعد ذلك ، انتقل إلى صالة الكاريوكي",
        ["task3"] = "<j>انتقل إلى ستاربكس",
        ["task4"] = "<j>اذهب إلى اليسار وأطعم غزلان الرنة",
        ["task5"] = "<j>.إذا كان لديك أي زخارف ، لا تنسى وضعها في الحقائب التي توضع بجوار شجرة الكريسماس في المدينة"
    },

    ["ES"] = {
        ["lyric1"] = "Good tidings we bring",
        ["lyric2"] = "To you and your kin",
        ["lyric3"] = "Good tidings for Christmas",
        ["lyric4"] = "And a happy New Year",
        ["lyric5"] = "We wish you a Merry Christmas",
        ["lyric6"] = "And a happy New Year",
        ["santaNPC"] = "Santa Claus",
        ["mN"] = "Polo Norte <g> | <n>Progreso: <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a>]<n> ¡Bienvenidos al Polo Norte! Acá podrás visitar Starbucks para beber un café o comprar alimento para mis renos. También te puedes divertir en el Karaoke, ¡Todo depende de ti! Sin embargo, no te olvides de ayudarnos a decorar el Árbol Navideño. Cuando encuentres una decoración, ponlas en las bolsas cerca del Árbol Navideño en la ciudad.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a>]<n> ¡Oh! No olvides visitarme, ¡Tengo un regalo especial para ti!",
        ["alreadyReceived"] = "<r>Has ya recibido tu regalo.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Santa Claus</a> te ha dado <b>${ornamentAmount} decoraciones</b> y <b>${consumableAmount} consumibles</b>",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>Tienes ${ornamentAmount} decoración(es). Ponlas en las bolsas que están cerca del Árbol Navideño en la cuidad.</font>",
        ["karaokeStage"] = "<r>Necesitas estar en el escenario primero.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Menú</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ Tienes ${starAmount} estrella(s)</a>",
        ["eggnogLatteTitle"] = "<j>Ponche<bl> -<vp> 10 estrellas",
        ["eggnogLatteDesc"] = "<rose>Regalo: tres decoraciones",
        ["candyCaneTitle"] = "<j>Bastón de dulce<bl> -<vp> 8 estrellas",
        ["candyCaneDesc"] = "<rose>Puedes alimentar a los renos con ésto. Regalo: una decoración",
        ["carrotTitle"] = "<j>Zanahoria<bl> -<vp> 2 estrellas",
        ["carrotDesc"] = "<rose>Puedes alimentar a los renos con esto.",
        ["buyButton"] = "Comprar",
        ["howToEarnStars"] = "<ch>Puedes ganar estrellas cantando la canción Navideña en el Karaoke.",
        ["candyCaneAnnounce"] = "<vp>Tienes ${candyCaneAmount} bastón(es) de dulce.",
        ["carrotAnnounce"] = "<vp>Tienes ${carrotAmount} zanahoria(s).",
        ["reindeersFed"] = "<fc>• [Renos de Santa]<n> ¡Gracias por alimentarnos!",
        ["noReindeerFood"] = "<r>No tienes comida para renos.",
        ["alreadyFed"] = "<r>Ya los has alimentado.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Santa Claus</a><r>] <n>¡Ho ho ho! ¡Gracias mis queridos ratones! ¡Lograron decorar el Árbol de Navidad, espero que se hayan divertido!",
        ["clickOnBarista"] = "<rose>Bienvenido a Starbucks, ${name}. Haz click en el barman para ver el menú.",
        ["clickOnStartButton"] = "<rose>Bienvenido al Karaoke, ${name}. ¡Haz click en el botón START y deja que la audiencia sienta el espíritu Navideño!",
		["task1"] = "<j>Ve a la izquierda y siéntate junto a Santa Claus.",
        ["task2"] = "<j>Después de eso, ve al Karaoke.",
        ["task3"] = "<j>Ve al Starbucks.",
        ["task4"] = "<j>Ve a la izquierda y alimenta a los renos.",
        ["task5"] = "<j>Si tienes alguna decoración, no te olvides ponerlas en las bolsas que están cerca al Árbol Navideño en la ciudad."

    },

    ["RO"] = {
        ["lyric1"] = "Good tidings we bring",
        ["lyric2"] = "To you and your kin",
        ["lyric3"] = "Good tidings for Christmas",
        ["lyric4"] = "And a happy New Year",
        ["lyric5"] = "We wish you a Merry Christmas",
        ["lyric6"] = "And a happy New Year",
        ["santaNPC"] = "Moș Crăciun",
        ["mN"] = "Polul Nord <g> | <n>Progres : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Moș Crăciun</a>]<n> Bine ai venit la Polul Nord! Aici poți vizita Starbucks pentru a bea niște cafea sau ca să cumperi mâncare pentru dragii mei reni. De asemenea te poți distra în localul cu Karaoke, totul depinde de tine! În orice caz, nu uita să ne ajuți să decorăm bradul de Crăciun. Când găsești un ornament, pune-l în sacii care sunt plasați lângă bradul din oraș.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Moș Crăciun</a>]<n> Oh! De asemenea nu uita să mă vizitezi, am cadouri speciale pentru tine!!",
        ["alreadyReceived"] = "<r>Ți-ai primit deja cadoul.",
        ["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Moș Crăciun</a> ți-a oferit <b>${ornamentAmount} ornamente</b> și <b>${consumableAmount} consumabile</b>",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>Ai ${ornamentAmount} ornament(e). Pune-l/le în sacii care sunt plasați lângă bradul de Crăciun din oraș.</font>",
        ["karaokeStage"] = "<r>Trebuie să fii pe scenă mai întâi.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Meniu</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ Ai ${starAmount} stea(stele)</a>",
        ["eggnogLatteTitle"] = "<j>Lichior de ouă<bl> -<vp> 10 stele",
        ["eggnogLatteDesc"] = "<rose>Cadou: trei ornamente",
        ["candyCaneTitle"] = "<j>Acadea<bl> -<vp> 8 stele",
        ["candyCaneDesc"] = "<rose>Poți hrăni renii cu aceasta. Cadou: un ornament",
        ["carrotTitle"] = "<j>Morcov<bl> -<vp> 2 stele",
        ["carrotDesc"] = "<rose>Poți hrăni renii cu acesta.",
        ["buyButton"] = "Cumpără",
        ["howToEarnStars"] = "<ch>Poți câștiga stele cântând un colind în localul cu Karaoke.",
        ["candyCaneAnnounce"] = "<vp>Ai ${candyCaneAmount} acadea(le).",
        ["carrotAnnounce"] = "<vp>Ai ${carrotAmount} morcov(i).",
        ["reindeersFed"] = "<fc>• [Renii lui Moș Crăciun]<n> Mulțumim că ne-ai hrănit!",
        ["noReindeerFood"] = "<r>Nu ai mâncare pentru reni.",
        ["alreadyFed"] = "<r>Ai hrănit deja renii.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Moș Crăciun</a><r>] <n>Ho ho ho! Mulțumesc dragii mei șoricei! Ați terminat cu succes de decorat bradul de Crăciun! Sper că v-ați distrat!",
        ["clickOnBarista"] = "<rose>Bine ai venit la Starbucks, ${name}. Apasă pe barman pentru a vedea meniul.",
        ["clickOnStartButton"] = "<rose>Bine ai venit în localul cu Karaoke, ${name}. Apasă pe butonul START și lasă publicul să simtă atmosfera de Crăciun!",
        ["task1"] = "<j>Du-te în stânga și așează-te lângă Moș Crăciun.",
        ["task2"] = "<j>și după asta, du-te la localul cu karaoke",
        ["task3"] = "<j>Du-te la Starbucks.",
        ["task4"] = "<j>Du-te în stânga și hrănește renii.",
        ["task5"] = "<j>Dacă ai vreun ornament, nu uita să îl pui în sacii care sunt plasați lângă bradul de Crăciun din oraș."

    },

    ["RU"] = {
        ["lyric1"] = "К нам на праздничную ёлку ждём гостей из разных мест.",
        ["lyric2"] = "Все не сердятся нисколько, никого никто не ест.",
        ["lyric3"] = "Даже снег бежит вприпрыжку, а не просто так идёт.",
        ["lyric4"] = "Открывается, как книжка, наш весёлый новый год.",
        ["lyric5"] = "Все в хорошем настроенье, и колючки спрятал ёж,",
        ["lyric6"] = "И на общий день рожденья этот чудный день похож.",
        ["santaNPC"] = "Санта Клаус",
        ["mN"] = "Северный Полюс <g> | <n>Прогресс : <CH>${progress}/${hedef}",
        ["announce1"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Санта Клаус</a>]<n> Приветствую вас на моем Северном Полюсе! Вы можете сходить в Старбакс чтобы напиться кафе или какао и купить еду для моих оленёнков. До того как вы пойдете по кофе, вы можете поиграть на нашей сцене. Выбирайте сами! Помните, что нашим главным заданием является наша Рождественская Ёлка, которую нужно украсить. Если вы найдете какие-либо украшения, положите их в ваши мешки, которые вы найдете возле елки.",
        ["announce2"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Санта Клаус</a>]<n> Ох и Ах! Не забудьте забежать ко мне, у меня есть для вас несколько сюрпризов!",
        ["alreadyReceived"] = "<r>Награда уже получена.",
		["santaGiftAnnounce"] = "<ch>• <a href=\"event:x_mj;Santa Claus\">Санта Клаус</a> подарил тебе <b>${ornamentAmount} украшений</b> и <b>${consumableAmount} предметов</b>",
        ["ornamentAnnounce"] = "<font color='#FEB1FC'>У тебя есть ${ornamentAmount} различные украшения. Принеси их к елке.</font>",
        ["karaokeStage"] = "<r>Для начала ты должен войти на сцену.",
        ["starbucksMenu"] = "<p align=\"center\"><font size=\"15\" color=\"#EDCC8D\">Меню</font></p>",
        ["starAmount"] = "<p align=\"center\">⭐ У тебя есть ${starAmount} звездочек</a>",
        ["eggnogLatteTitle"] = "<j>Latte Egg Nog<bl> -<vp> 10 звездочек",
        ["eggnogLatteDesc"] = "<rose>Получаешь 3 декорации",
        ["candyCaneTitle"] = "<j>Конфетка<bl> -<vp> 8 звездочек",
        ["candyCaneDesc"] = "<rose>Этим можешь покормить оленёнков.",
        ["carrotTitle"] = "<j>Морковка<bl> -<vp> 2 звездочки",
        ["carrotDesc"] = "<rose>Этим можешь покормить оленёнков.",
        ["buyButton"] = "Купить",
        ["howToEarnStars"] = "<ch>Ты можешь получить звездочки когда будешь петь на сцене.",
        ["candyCaneAnnounce"] = "<vp>Имеешь при себе ${candyCaneAmount} конфеток.",
        ["carrotAnnounce"] = "<vp>Имеешь при себе ${carrotAmount} морковок.",
        ["reindeersFed"] = "<fc>• [Оленёнки Санты]<n> Спасибооо!",
        ["noReindeerFood"] = "<r>У тебя нет еды для оленёнков.",
        ["alreadyFed"] = "<r>Оленёнки благодаря тебе остались сытыми.",
        ["successfullyFinished"] = "<r>[<a href=\"event:x_mj;Santa Claus\">Санта Клаус</a><r>] <n>Хо хо хо! Спасибо, мышки! У вас получилось нарядить ёлочку! Надеюсь, что вы хорошо повеселились!",
        ["clickOnBarista"] = "<rose>Приветствуем в Старбаксе, ${name}. Кликни на баристу чтобы открыть меню.",
        ["clickOnStartButton"] = "<rose>Вы на сцене караоке, ${name}. Кликни кнопку СТАРТ и покажи всем свою рождественскую ауру!",
 		["task1"] = "<j>Иди влево и сядь возле Санты.",
        ["task2"] = "<j>После этого беги к сцене Караоке.",
        ["task3"] = "<j>Зайди в Starbucks.",
        ["task4"] = "<j>Иди влево и накорми оленей.",
        ["task5"] = "<j>Если у тебя есть при себе какие нибудь декорации, тогда не забудь отложить их в мешочки, которые находятся вблизи Рождественской Ёлки."
    }
}

gifts = { 
	package1 = {
		{"ornament", "1", math.random(2,3), "santaclaus.13996"}, 
		{"ornament", "2", math.random(2,3), "candycane.13995"},
		{"ornament", "3", math.random(2,3), "penguin.13997"},
		{"ornament", "4", math.random(2,3), "bellllllllllll.13999"},
		{"ornament", "5", math.random(2,3), "sockkkkkkkk.13998"},
	},

	package2 = {
		{"consumables", "14", math.random(2,50)},
		{"consumables", "21", math.random(2,50)},
		{"consumables", "30", math.random(2,50)},
		{"consumables", "15", math.random(2,50)},
		{"consumables", "10", math.random(2,50)},
		{"consumables", "31", math.random(2,50)},

		{"consumables", "2253", math.random(2,15)},
		{"consumables", "2254", math.random(2,15)},
		{"consumables", "2260", math.random(2,15)},
		{"consumables", "2261", math.random(2,15)},
		{"consumables", "2257", math.random(2,15)}
	}

}

system.community = tfm.get.room.community
if not translation[system.community] then system.community = "EN" end
function getMsg(msgName) return translation[system.community][msgName] end
function param(s, tab) return (s:gsub('($%b{})', function(w) return tab[w:sub(3, -2)] or w end)) end
function table.delete(tab, val) for k,v in pairs(tab) do if val == v then table.remove(tab, k) break end end end

function eventNewPlayer(n)

	players[n] = {
		giftPopup = false,
		starbucksPopup = false,
		karaoke = false,
		lyric1 = false,
		lyric2 = false,
		lyric3 = false,
		lyric4 = false,
		lyric5 = false,
		lyric6 = false,
		sBucksAnnounce = false,
		karaokeAnnounce = false,
		gift_number = "none",
		gift_type = "none",
		gift_id = "none",
		gift_amount = "none",
		gift_img = "none",
		gift_name = "none",
		gift_received = "no",

		gift_plus_number = "none",
		gift_plus_type = "none",
		gift_plus_id = "none",
		gift_plus_amount = "none",
		gift_plus_name = "none",
		ornamentAmount = 0,
		star = 3,
		carrot = 0,
		candycane = 0,
		reindeerFood = 0,
		reindeerFed = false,
		yardim_etti = false
	}

	players[n].gift_number = math.random(#gifts.package1)
	players[n].gift_plus_number = math.random(#gifts.package2)

	players[n].gift_type = gifts.package1[players[n].gift_number][1]
	players[n].gift_plus_type = gifts.package2[players[n].gift_plus_number][1]

	players[n].gift_id = gifts.package1[players[n].gift_number][2]
	players[n].gift_plus_id = gifts.package2[players[n].gift_plus_number][2]

	players[n].gift_amount = gifts.package1[players[n].gift_number][3]
	players[n].gift_plus_amount = gifts.package2[players[n].gift_plus_number][3]

	players[n].gift_img = gifts.package1[players[n].gift_number][4]

	tfm.exec.addImage("util_chatbox.6164", "&-994", 670, 350, n, -44)
	tfm.exec.addImage("ornaments-png.13988", "&-993", 680, 360, n, -43)

	ui.addTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)

	tfm.exec.addImage("xmasbackground.13932", "?0", 0, 0, n)
	if not bitti then
		tfm.exec.addImage("part22-png.13933", "?1", 0, 0, n, -13)
	end
	tfm.exec.addImage("xmasmapforeground.13934", "!0", 0, 0, n)
	
	mapName(n)
	tfm.exec.snow(240,10, n)
	tfm.exec.bindKeyboard(n,32,true,true)
	tfm.exec.bindKeyboard(n,3,true,true)
	system.addBot(-156, getMsg("santaNPC"), 3138, "1;21_AB0909+E6E6E6,0,3_C34304,4_5D5D64+6F5034,3_F7F0E8,0,0,0,0,3,0", 210, 295, n)
	tfm.exec.playEmote2(1, 8)
	ui.addTextArea(123, "<p align=\"center\"><font size=\"100\"><a href=\"event:starbucks\">\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n</a></font></p>", n, 2755, 210, 350, 99, 0x010101, 0x010101, 0, true)
	tfm.exec.addImage("tutorial_christmas.14136", "&-668", 135, 35, n, -85)
	ui.addTextArea(9669, "<a href=\"event:closetuto\">\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n</a>", n, 0, 0, 800, 400, 0x324650, 0x000000, 0, false)

end

function hedefsay()
	hedef = 0
	hedef = #yasayanlar * 3
end

function eventPlayerDied(n)
	table.delete(yasayanlar, n)
	mapName(n)
end

function eventPlayerLeft(n)
	table.delete(yasayanlar, n)
	mapName(n)
end

function mapName(n)
	hedefsay()
	if tfm.get.room.xmlMapInfo and tfm.get.room.xmlMapInfo.author then
    	local m = tfm.get.room.xmlMapInfo
        ui.setMapName(param(getMsg("mN"), { progress = progress, hedef = hedef }))
    end
end

function eventNewGame()

	yasayanlar = {}
	for n,p in pairs(tfm.get.room.playerList) do
		eventNewPlayer(n)
		if not n.isDead then
			table.insert(yasayanlar, n)
		end
	end

	hedefsay()
	tfm.exec.setGameTime(303)
	mapName()

	tfm.exec.chatMessage(getMsg("announce1"))
	tfm.exec.chatMessage(getMsg("announce2"))
	tfm.exec.chatMessage(getMsg("task1"))


end



function eventEmotePlayed(n, id)
	if id == 8 then
		if (tfm.get.room.playerList[n].x>=85 and tfm.get.room.playerList[n].x<= 115 or tfm.get.room.playerList[n].x>=125 and tfm.get.room.playerList[n].x<= 155 or tfm.get.room.playerList[n].x>=250 and tfm.get.room.playerList[n].x<= 280 or tfm.get.room.playerList[n].x>=300 and tfm.get.room.playerList[n].x<= 330 and tfm.get.room.playerList[n].y>=250 and tfm.get.room.playerList[n].y<=320) then
			if players[n].gift_received == "no" then

				if players[n].giftPopup ~= true then 
					ui.addTextArea(10, "<a href=\"event:gift\">\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n</a>", n, 130, 31, 568, 361, 0x324650, 0x000000, 0, false)
					tfm.exec.addImage("santagift-bg1.13993", "&-998", 117, 18, n, -48)

					players[n].giftPopup = true
				end
					else
			tfm.exec.chatMessage(getMsg("alreadyReceived"), n)
			players[n].giftPopup = true
			end
		end

		
	end
end


function eventTextAreaCallback(id, n, cb)
	if cb == "giftclose" then
		tfm.exec.removeImage(-49, n)
		tfm.exec.removeImage(-47, n)
		ui.removeTextArea(20, n)
		players[n].giftPopup = false
	end

	if cb == "closetuto" then
		tfm.exec.removeImage(-85, n)
		ui.removeTextArea(9669, n)
	end

	if cb == "gift" then
		if players[n].gift_received == "no" then
			tfm.exec.removeImage(-48, n)
			ui.removeTextArea(10, n)
			ui.addTextArea(20, "<a href=\"event:giftclose\">\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n</a>", n, 130, 31, 568, 361, 0x324650, 0x000000, 0, false)
			tfm.exec.addImage("santagift-bg2.13994", "&-999", 117, 18, n, -49)

			if players[n].gift_type == "ornament" then
				tfm.exec.addImage(players[n].gift_img, "&-997", ornament[1], ornament[2], n, -47)
				players[n].ornamentAmount = players[n].ornamentAmount + players[n].gift_amount
			end

			players[n].star = players[n].star + 1
			
			tfm.exec.chatMessage(param(getMsg("santaGiftAnnounce"), { ornamentAmount = players[n].gift_amount, consumableAmount = players[n].gift_plus_amount }), n)
			ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
			tfm.exec.chatMessage(param(getMsg("ornamentAnnounce"), { ornamentAmount = players[n].gift_amount }), n)
			system.giveConsumables(n, players[n].gift_plus_id, players[n].gift_plus_amount)

			players[n].gift_received = "yes"
			tfm.exec.chatMessage(getMsg("task2"), n)
			players[n].giftPopup = true
		end
	end


	if cb == "startKaraoke" then
			if (tfm.get.room.playerList[n].x>=2720 and tfm.get.room.playerList[n].x<= 2975 and tfm.get.room.playerList[n].y>=120 and tfm.get.room.playerList[n].y<=160) then
				players[n].karaoke = true
				ui.removeTextArea(1, n)
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric1").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				tfm.exec.disableChat(n, true)
			else
				tfm.exec.chatMessage(getMsg("karaokeStage"), n)
			end
	end

	if cb == "starbucks" then
		if players[n].starbucksPopup ~= true then
			if (tfm.get.room.playerList[n].x>=2550 and tfm.get.room.playerList[n].x<= 3110 and tfm.get.room.playerList[n].y>=200 and tfm.get.room.playerList[n].y<=375) then
				tfm.exec.addImage("prophunt_helpbg.5927", "&-800", 146, 43, n, -30)
				tfm.exec.addImage("close_button.4921", "&-800", 624, 46, n, -31)
				tfm.exec.addImage("https://mforum.ist/media/task_window.5402/full", "&-800", 222, 284, n, -800)
				tfm.exec.addImage("menu-eggnoglatte.14012", "&-801", 170, 125, n, -801)
				tfm.exec.addImage("menu-carrotbar.14010", "&-802", 170, 300, n, -802)
				tfm.exec.addImage("menu-candycane.14009", "&-803", 170, 216, n, -803)
				tfm.exec.addImage("https://mforum.ist/media/task_window.5402/full", "&-804", 222, 201, n, -804)
				tfm.exec.addImage("https://mforum.ist/media/task_window.5402/full", "&-805", 222, 113, n, -805)
				tfm.exec.addImage("https://mforum.ist/media/task_buttons.5401/full", "&-806", 245, 153, n, -806)
				tfm.exec.addImage("https://mforum.ist/media/task_buttons.5401/full", "&-807", 245, 322, n, -807)
				tfm.exec.addImage("https://mforum.ist/media/task_buttons.5401/full", "&-808", 245, 241, n, -808)
				ui.addTextArea(90, getMsg("starbucksMenu"), n, 153, 43, 515, 34, 0x324650, 0x000000, 0, false)
			    ui.addTextArea(91, "<a href=\"event:kapat\">\n\n</a>", n, 620, 44, 24, 22, 0x324650, 0x000000, 0, false)
				ui.addTextArea(599, param(getMsg("starAmount"), { starAmount = players[n].star }), n, 154, 73, 505, 22, 0x324650, 0x000000, 0, false)
				ui.addTextArea(899, getMsg("eggnogLatteTitle"), n, 245, 121, 270, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(869, getMsg("eggnogLatteDesc"), n, 245, 135, 270, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(109, getMsg("candyCaneTitle"), n, 245, 208, 270, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(992, getMsg("candyCaneDesc"), n, 245, 221, nil, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(999, getMsg("carrotTitle"), n, 245, 291, 270, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(993, getMsg("carrotDesc"), n, 245, 303, nil, 23, 0x324650, 0x000000, 0, false)
				ui.addTextArea(149, "<p align=\"center\"><a href=\"event:buy1\">"..getMsg("buyButton").."</a></p>", n, 252, 155, 107, 100, 0x324650, 0x000000, 0, false)
				ui.addTextArea(159, "<p align=\"center\"><a href=\"event:buy2\">"..getMsg("buyButton").."</a></p>", n, 251, 243, 107, 100, 0x324650, 0x000000, 0, false)
				ui.addTextArea(169, "<p align=\"center\"><a href=\"event:buy3\">"..getMsg("buyButton").."</a></p>", n, 253, 324, 107, 100, 0x324650, 0x000000, 0, false)
				tfm.exec.chatMessage(getMsg("howToEarnStars"), n)
				players[n].starbucksPopup = true
			end
		end
	end

	if cb == "buy1" then
		if players[n].star >= 10 then
			tfm.exec.chatMessage("<ch>Yumm! *-*", n)
			players[n].star = players[n].star - 10
			ui.addTextArea(599, param(getMsg("starAmount"), { starAmount = players[n].star }), n, 154, 73, 505, 22, 0x324650, 0x000000, 0, false)
			players[n].ornamentAmount = players[n].ornamentAmount + 3
			ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
			tfm.exec.chatMessage(param(getMsg("ornamentAnnounce"), { ornamentAmount = players[n].gift_amount }), n)
		end
	end

	if cb == "buy2" then
		if players[n].star >= 8 then
			players[n].star = players[n].star - 8
			players[n].ornamentAmount = players[n].ornamentAmount + 1
			players[n].candycane = players[n].candycane + 1
			ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
			tfm.exec.chatMessage(param(getMsg("ornamentAnnounce"), { ornamentAmount = players[n].gift_amount }), n)
			ui.addTextArea(599, param(getMsg("starAmount"), { starAmount = players[n].star }), n, 154, 73, 505, 22, 0x324650, 0x000000, 0, false)
			tfm.exec.chatMessage(param(getMsg("candyCaneAnnounce"), { candyCaneAmount = players[n].candycane }), n)
			tfm.exec.chatMessage(getMsg("task4"), n)
		end
	end

	if cb == "buy3" then
		if players[n].star >= 2 then
			players[n].star = players[n].star - 2
			players[n].carrot = players[n].carrot + 1
			ui.addTextArea(599, param(getMsg("starAmount"), { starAmount = players[n].star }), n, 154, 73, 505, 22, 0x324650, 0x000000, 0, false)
			tfm.exec.chatMessage(param(getMsg("carrotAnnounce"), { carrotAmount = players[n].carrot }), n)
			tfm.exec.chatMessage(getMsg("task4"), n)
		end
	end

	if cb == "kapat" then
		tfm.exec.removeImage(-30, n)
		tfm.exec.removeImage(-31, n)
		tfm.exec.removeImage(-800, n)
		tfm.exec.removeImage(-801, n)
		tfm.exec.removeImage(-802, n)
		tfm.exec.removeImage(-803, n)
		tfm.exec.removeImage(-804, n)
		tfm.exec.removeImage(-805, n)
		tfm.exec.removeImage(-806, n)
		tfm.exec.removeImage(-807, n)
		tfm.exec.removeImage(-808, n)
		ui.removeTextArea(90, n)
		ui.removeTextArea(91, n)
		ui.removeTextArea(869, n)
		ui.removeTextArea(599, n)
		ui.removeTextArea(899, n)
		ui.removeTextArea(109, n)
		ui.removeTextArea(999, n)
		ui.removeTextArea(992, n)
		ui.removeTextArea(993, n)
		ui.removeTextArea(149, n)
		ui.removeTextArea(159, n)
		ui.removeTextArea(169, n)
		players[n].starbucksPopup = false
	end

end

function eventChatMessage(n, m)
	if players[n].karaoke == true then
		if players[n].lyric1 == false then
			if m:lower() == getMsg("lyric1"):lower() then	
				tfm.exec.playEmote(n, 20)			
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric2").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1

				players[n].lyric1 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
			end
		elseif players[n].lyric1 == true and players[n].lyric2 == false then
			if m:lower() == getMsg("lyric2"):lower() then
				tfm.exec.playEmote(n, 20)
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric3").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1
				players[n].lyric2 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
			end
		elseif players[n].lyric1 == true and players[n].lyric2 == true and players[n].lyric3 == false then
			if m:lower() == getMsg("lyric3"):lower() then
				tfm.exec.playEmote(n, 20)
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric4").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1
				players[n].lyric3 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
			end
		elseif players[n].lyric1 == true and players[n].lyric2 == true and players[n].lyric3 == true and players[n].lyric4 == false then
			if m:lower() == getMsg("lyric4"):lower() then
				tfm.exec.playEmote(n, 20)
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric5").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1
				players[n].lyric4 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
			end
		elseif players[n].lyric1 == true and players[n].lyric2 == true and players[n].lyric3 == true and players[n].lyric4 == true and players[n].lyric5 == false then
			if m:lower() == getMsg("lyric5"):lower() then
				tfm.exec.playEmote(n, 20)
				ui.addTextArea(2, "<p align=\"center\"><font size=\"15\"><vp>"..getMsg("lyric6").."</vp></font></p>", n, 2555, 210, 558, 30, 0x010101, 0x010101, 0.9, true)
				
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1
				players[n].lyric5 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
			end
		elseif players[n].lyric1 == true and players[n].lyric2 == true and players[n].lyric3 == true and players[n].lyric4 == true and players[n].lyric5 == true and players[n].lyric6 == false then
			if m:lower() == getMsg("lyric6"):lower() then
				tfm.exec.playEmote(n, 20)
				players[n].ornamentAmount = players[n].ornamentAmount + 1

				ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
				tfm.exec.chatMessage(param(getMsg("ornamentAnnounce"), { ornamentAmount = players[n].ornamentAmount }), n)
				
				players[n].karaoke = "ready"
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m, n)
				players[n].star = players[n].star + 1
				players[n].lyric6 = true
			else
				tfm.exec.chatMessage("<v>[<a href=\"event:x_mj;"..n.."\">"..n.."</a>]<n> "..m)
				
			end
		end
	end


	if players[n].karaoke == "ready" then
		ui.removeTextArea(2, n)
		tfm.exec.chatMessage(getMsg("task3"), n)
		ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
		players[n].karaoke = "finished"
		tfm.exec.disableChat(n, false)
	end
end


function eventKeyboard(n, k, d, x, y)
	if k == 3 or k == 32 then
		if (x>=445 and x<= 585 and y>=365 and y<=370) then
			if not players[n].reindeerFed then
				players[n].reindeerFood = players[n].carrot + players[n].candycane 

				if players[n].reindeerFood > 0 then
					tfm.exec.chatMessage(getMsg("reindeersFed"), n)
					players[n].ornamentAmount = players[n].ornamentAmount + 1
					ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
					system.giveConsumables(n, 785, players[n].reindeerFood) --reindeer coin
					tfm.exec.chatMessage(getMsg("task5"), n)
					players[n].reindeerFood = 0
					players[n].carrot = 0
					players[n].candycane = 0
					players[n].reindeerFed = true
				else
					tfm.exec.chatMessage(getMsg("noReindeerFood"), n)
				end
			else
				tfm.exec.chatMessage(getMsg("alreadyFed"), n)
			end
		end
	end

	if k == 3 or k == 32 then
		if not bitti then
			if (x>=1780 and x<= 1825 and y>=375 and y<=390) or (x>=2105 and x<= 2165 and y>=375 and y<=390) then
				if players[n].ornamentAmount > 0 then

					progress = progress + players[n].ornamentAmount
					mapName()
					
					
					
					if players[n].ornamentAmount >= 3 then
						players[n].yardim_etti = true 
					end

					players[n].ornamentAmount = 0
					ui.updateTextArea(125, "<font size=\"25\"><j>"..players[n].ornamentAmount.."</font>", n, 720, 360, auto, auto, 0x324650, 0x000000, 0, false)
				end
			end
		end
	end
end

function fireworks(x, y, n)
    local particles = {0, 1, 2, 9, 11, 13}
    for i = 0, 150 do
        tfm.exec.displayParticle(particles[math.random(#particles)], x, y, math.cos(i) * 6 * math.random(50), math.sin(i) * 6 * math.random(50), 0, 5, n)
    end
end

function eventLoop()
	if fisek then
		for n in pairs(tfm.get.room.playerList) do
			fireworks(math.random(1455, 2455), math.random(60, 360), n)
		end
	end

	anan = anan + 1 	

	if anan >= 5 then
		if not bitti then

			if progress >= hedef then

				for n in pairs(tfm.get.room.playerList) do
					tfm.exec.removeImage(-13, n)
					if not n.isDead then
						tfm.exec.movePlayer(n,1973,377,false,0,50,false)
					end

					if players[n].yardim_etti then
						mf.ilerleme(n, 60, 1)
					end

				end
				
				tfm.exec.chatMessage(getMsg("successfullyFinished"))

				tfm.exec.setGameTime(20)
				bitti = true
				fisek = true
			end
		end

		for n in pairs(tfm.get.room.playerList) do
        		    local v = tfm.get.room.playerList[n]
        			if v ~= nil and not v.isDead then
        				if not players[n].sBucksAnnounce then
        					if (v.x>=2550 and v.x<= 3110 and v.y>=200 and v.y<=375) then
        						tfm.exec.chatMessage(param(getMsg("clickOnBarista"), { name = n }), n)
        						players[n].sBucksAnnounce = true
        					end
        				end



        				if not players[n].karaokeAnnounce then
        					if (v.x>=2560 and v.x<= 3105 and v.y>=50 and v.y<=185) then
        						ui.addTextArea(1, "<p align=\"center\"><font size=\"25\"><a href=\"event:startKaraoke\"><j>START</j></a></font></p>", n, 2800, 160, 120, nil, 0x010101, 0x010101, 0.9, true)
        						tfm.exec.chatMessage(param(getMsg("clickOnStartButton"), { name = n }), n)

        						players[n].karaokeAnnounce = true

        					end
        				end
        			end
        		end
	end
end

main()


--[[
	Titles:
	Santa's Reindeer (village)
	Jesus Christmouse (village)

	Dasher (village)
	Dancer (village)
	Prancer (village)
	Vixen (village)
	Comet (village)
	Cupid (village)
	Donner (village)
	Blitzen (village)

	eggnog latte (helpDecorate > 10)
	Nutcracker (helpDecorate > 20)
	Midnight Wish (helpDecorate > 30)
	Red-Nosed Reinmouse (helpDecorate > 40)
	Mistletoe (helpDecorate > 45)
	Mrs/Mr. Claus (helpDecorate > 50)

]]