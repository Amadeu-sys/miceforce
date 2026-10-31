# Compatibilidad Lua: inventario de superficie

Fuentes: [documentación de Atelier801](https://atelier801.com/topic?f=6&t=896486) y [árbol oficial](https://atelier801.com/topic?f=5&t=451587).

**Una función registrada todavía puede tener firmas, permisos, estado o packets incorrectos. Este informe no acredita paridad.**

Cambios comprobados y siguientes bloques: [LUA_API.md](LUA_API.md).

87 funciones documentadas; 87 registradas; 0 ausentes.

| Función | Registro Java | Archivos Lua con referencia directa |
|---|---|---|
| `system.bindKeyboard` | Sí; pendiente de validación completa | 352 |
| `system.bindMouse` | Sí; pendiente de validación completa | 357 |
| `system.disableChatCommandDisplay` | Sí; pendiente de validación completa | 365 |
| `system.exit` | Sí; pendiente de validación completa | 6 |
| `system.giveAdventurePoint` | Sí; pendiente de validación completa | 0 |
| `system.giveEventGift` | Sí; pendiente de validación completa | 5 |
| `system.loadFile` | Sí; pendiente de validación completa | 338 |
| `system.loadPlayerData` | Sí; pendiente de validación completa | 360 |
| `system.luaEventLaunchInterval` | Sí; pendiente de validación completa | 0 |
| `system.newTimer` | Sí; pendiente de validación completa | 6 |
| `system.openEventShop` | Sí; pendiente de validación completa | 0 |
| `system.removeTimer` | Sí; pendiente de validación completa | 4 |
| `system.saveFile` | Sí; pendiente de validación completa | 338 |
| `system.savePlayerData` | Sí; pendiente de validación completa | 360 |
| `system.setLuaEventBanner` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.addBonus` | Sí; pendiente de validación completa | 116 |
| `tfm.exec.addConjuration` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.addImage` | Sí; pendiente de validación completa | 432 |
| `tfm.exec.addJoint` | Sí; pendiente de validación completa | 10 |
| `tfm.exec.addNPC` | Sí; pendiente de validación completa | 6 |
| `tfm.exec.addPhysicObject` | Sí; pendiente de validación completa | 223 |
| `tfm.exec.addShamanObject` | Sí; pendiente de validación completa | 367 |
| `tfm.exec.attachBalloon` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.changePlayerSize` | Sí; pendiente de validación completa | 169 |
| `tfm.exec.chatMessage` | Sí; pendiente de validación completa | 436 |
| `tfm.exec.disableAfkDeath` | Sí; pendiente de validación completa | 382 |
| `tfm.exec.disableAllShamanSkills` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.disableAutoNewGame` | Sí; pendiente de validación completa | 387 |
| `tfm.exec.disableAutoScore` | Sí; pendiente de validación completa | 357 |
| `tfm.exec.disableAutoShaman` | Sí; pendiente de validación completa | 412 |
| `tfm.exec.disableAutoTimeLeft` | Sí; pendiente de validación completa | 379 |
| `tfm.exec.disableDebugCommand` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.disableMinimalistMode` | Sí; pendiente de validación completa | 334 |
| `tfm.exec.disableMortCommand` | Sí; pendiente de validación completa | 334 |
| `tfm.exec.disablePhysicalConsumables` | Sí; pendiente de validación completa | 380 |
| `tfm.exec.disablePrespawnPreview` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.disableWatchCommand` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.displayParticle` | Sí; pendiente de validación completa | 368 |
| `tfm.exec.explosion` | Sí; pendiente de validación completa | 176 |
| `tfm.exec.freezePlayer` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.getPlayerSync` | Sí; pendiente de validación completa | 6 |
| `tfm.exec.giveCheese` | Sí; pendiente de validación completa | 348 |
| `tfm.exec.giveConsumables` | Sí; pendiente de validación completa | 3 |
| `tfm.exec.giveMeep` | Sí; pendiente de validación completa | 6 |
| `tfm.exec.giveTransformations` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.killPlayer` | Sí; pendiente de validación completa | 363 |
| `tfm.exec.linkMice` | Sí; pendiente de validación completa | 7 |
| `tfm.exec.lowerSyncDelay` | Sí; pendiente de validación completa | 157 |
| `tfm.exec.moveObject` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.movePhysicObject` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.movePlayer` | Sí; pendiente de validación completa | 360 |
| `tfm.exec.newGame` | Sí; pendiente de validación completa | 435 |
| `tfm.exec.playEmote` | Sí; pendiente de validación completa | 190 |
| `tfm.exec.playMusic` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.playSound` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.playerVictory` | Sí; pendiente de validación completa | 349 |
| `tfm.exec.removeBonus` | Sí; pendiente de validación completa | 114 |
| `tfm.exec.removeCheese` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.removeImage` | Sí; pendiente de validación completa | 397 |
| `tfm.exec.removeJoint` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.removeObject` | Sí; pendiente de validación completa | 359 |
| `tfm.exec.removePhysicObject` | Sí; pendiente de validación completa | 336 |
| `tfm.exec.respawnPlayer` | Sí; pendiente de validación completa | 373 |
| `tfm.exec.setAieMode` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.setAutoMapFlipMode` | Sí; pendiente de validación completa | 252 |
| `tfm.exec.setGameTime` | Sí; pendiente de validación completa | 375 |
| `tfm.exec.setNameColor` | Sí; pendiente de validación completa | 342 |
| `tfm.exec.setPlayerGravityScale` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.setPlayerNightMode` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.setPlayerScore` | Sí; pendiente de validación completa | 353 |
| `tfm.exec.setPlayerSync` | Sí; pendiente de validación completa | 5 |
| `tfm.exec.setRoomMaxPlayers` | Sí; pendiente de validación completa | 351 |
| `tfm.exec.setRoomPassword` | Sí; pendiente de validación completa | 230 |
| `tfm.exec.setShaman` | Sí; pendiente de validación completa | 131 |
| `tfm.exec.setShamanMode` | Sí; pendiente de validación completa | 125 |
| `tfm.exec.setVampirePlayer` | Sí; pendiente de validación completa | 6 |
| `tfm.exec.setWorldGravity` | Sí; pendiente de validación completa | 0 |
| `tfm.exec.snow` | Sí; pendiente de validación completa | 13 |
| `tfm.exec.stopMusic` | Sí; pendiente de validación completa | 0 |
| `ui.addPopup` | Sí; pendiente de validación completa | 143 |
| `ui.addTextArea` | Sí; pendiente de validación completa | 388 |
| `ui.removeTextArea` | Sí; pendiente de validación completa | 383 |
| `ui.setBackgroundColor` | Sí; pendiente de validación completa | 0 |
| `ui.setMapName` | Sí; pendiente de validación completa | 127 |
| `ui.setShamanName` | Sí; pendiente de validación completa | 0 |
| `ui.showColorPicker` | Sí; pendiente de validación completa | 91 |
| `ui.updateTextArea` | Sí; pendiente de validación completa | 323 |

## Eventos

| Evento | Despacho encontrado |
|---|---|
| `eventChatCommand` | Sí; comprobar argumentos y condiciones |
| `eventChatMessage` | Sí; comprobar argumentos y condiciones |
| `eventColorPicked` | Sí; comprobar argumentos y condiciones |
| `eventContactListener` | Sí; comprobar argumentos y condiciones |
| `eventEmotePlayed` | Sí; comprobar argumentos y condiciones |
| `eventFileLoaded` | Sí; comprobar argumentos y condiciones |
| `eventFileSaved` | Sí; comprobar argumentos y condiciones |
| `eventKeyboard` | Sí; comprobar argumentos y condiciones |
| `eventLoop` | Sí; comprobar argumentos y condiciones |
| `eventMouse` | Sí; comprobar argumentos y condiciones |
| `eventNewGame` | Sí; comprobar argumentos y condiciones |
| `eventNewPlayer` | Sí; comprobar argumentos y condiciones |
| `eventPlayerBonusGrabbed` | Sí; comprobar argumentos y condiciones |
| `eventPlayerDataLoaded` | Sí; comprobar argumentos y condiciones |
| `eventPlayerDied` | Sí; comprobar argumentos y condiciones |
| `eventPlayerGetCheese` | Sí; comprobar argumentos y condiciones |
| `eventPlayerLeft` | Sí; comprobar argumentos y condiciones |
| `eventPlayerMeep` | **Falta** |
| `eventPlayerRespawn` | Sí; comprobar argumentos y condiciones |
| `eventPlayerVampire` | Sí; comprobar argumentos y condiciones |
| `eventPlayerWon` | Sí; comprobar argumentos y condiciones |
| `eventPopupAnswer` | Sí; comprobar argumentos y condiciones |
| `eventSummoningCancel` | Sí; comprobar argumentos y condiciones |
| `eventSummoningEnd` | Sí; comprobar argumentos y condiciones |
| `eventSummoningStart` | Sí; comprobar argumentos y condiciones |
| `eventTalkToNPC` | Sí; comprobar argumentos y condiciones |
| `eventTextAreaCallback` | Sí; comprobar argumentos y condiciones |
