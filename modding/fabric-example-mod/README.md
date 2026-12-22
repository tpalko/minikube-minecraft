# SMB2 (Fabric mod)

Mod id `smb2`. Adds a `companion` creature (Gribshark model) and its spawn egg.

- Minecraft 1.20.1, Fabric Loader 0.20.1, Fabric API 0.92.13+1.20.1 (`gradle.properties`)
- Mojang official mappings (`loom.officialMojangMappings()`)
- Java 17 target. Gradle 9.8.2 (wrapper) runs on JDK 17+; the system VM (openjdk-bin-21) works.

## source

https://github.com/FabricMC/fabric-example-mod.git

## Layout

```
src/main/java/com/psdd/smb2/        common code: Smb2Mod (registers entity, spawn egg, attributes), entity/, mixin/
src/client/java/com/psdd/smb2/client/   client only: Smb2ModClient, CompanionModel, CompanionRenderer, gribshark (Blockbench export)
src/main/resources/                 fabric.mod.json, smb2.mixins.json, assets/smb2/ (lang, models, textures, icon)
../gribshark.bbmodel                Blockbench source for the model/texture
```

## Build

```
./gradlew build
```
Output: `build/libs/modid-1.0.0.jar` (jar name comes from `rootProject.name` in `settings.gradle`).

## Test in a dev client

```
./gradlew runClient
```
- Uses `run/` as the game directory (saves, options, logs).
- In a creative world: Spawn Eggs tab → companion spawn egg, or `/summon smb2:companion`.
- Logs: `run/logs/latest.log`.

Dedicated server: `./gradlew runServer` (accept the EULA in `run/eula.txt` on first run).

## Install in a real game

Copy `build/libs/modid-1.0.0.jar` and the matching Fabric API jar into the Fabric 1.20.1 instance's `mods/`.

## Useful

```
./gradlew genSources     # decompiled Minecraft sources for IDE navigation
./gradlew clean
```

## Loose ends from the template

- `src/client/java/com/example/client/` and `modid.client.mixins.json` are unused example code (not referenced in `fabric.mod.json`).
- `rootProject.name = 'modid'`, `group = com.example`.
