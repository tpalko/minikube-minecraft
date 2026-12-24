# minecraft-modding

Fabric mods for the family Minecraft servers (k3s, namespace `minecraft`).

## Layout
- `fabric-example-mod/`: earlier work (smb2 companion entity, MC 1.20.1). Reference only; not clean or shippable.
- `wooden-greatsword/`: new project. Fresh Fabric template, still `com.example`/`modid` placeholders.
  - `minecraft_version=26.4.1`, `loader_version=0.20.1`, `loom_version=1.20-SNAPSHOT`, `fabric_api_version=0.170.0+26.4.1`.
- `gribshark.bbmodel`, `gribshark.java`: Blockbench model + export.

## wooden-greatsword: approach
Goal: a new item with no client mod. Players use vanilla clients.

Mechanism (server-side item):
- Reuse a vanilla item (e.g. `minecraft:wooden_sword`) as the client-visible base.
- Data components on the stack: `custom_name`, `lore`, `attribute_modifiers` (damage, attack speed, reach), `enchantment_glint_override`; `custom_data` marker identifies it server-side.
- Crafting: recipe JSON outputs the base item with components (datapack data).
- Behavior beyond components: server-side Fabric code.
- Appearance: `item_model` component → model/texture delivered by a server resource pack (vanilla clients download on join).

Decision: Fabric server + **Polymer** (registers a server item, maps it to a vanilla item, generates the resource pack). Paper was considered; it would need the resource-pack mapping hand-built.
- Polymer `0.19.1+26.4.1` (Modrinth, 2026-12-17) supports 26.4.1.
- Template's `src/client` source set and client mixins can be dropped.

## Server resources (user sets up)
- Live pods are vanilla (26.2, 26.3; a 26.4.1 vanilla server exists).
- Dev server: separate Fabric instance, itzg image:
  - `TYPE=FABRIC`, `VERSION=26.4.1`, `FABRIC_LOADER_VERSION=0.20.1`
  - `MODRINTH_PROJECTS=fabric-api,polymer`
- Resource pack delivery: Polymer autohost over the game port (unverified behind NodePort/TCP routing). Fallback: host zip on the nginx proxy, set `resource-pack` + `resource-pack-sha1` in `server.properties`.
- Clients: vanilla 26.4.1, server resource packs Enabled/Prompt.

## Status (updated as we go)
- Done: approach chosen (Fabric + Polymer, server-side only); versions confirmed.
- In progress: mod spec. Round 3 answered (2026-12-23). Still open: global follow-ups (attack speed, area-attack targets, durability, hearts vs points), Lava Wither Bow conflicting answers (skulls vs fireball), lava wither skeleton health (10 vs 30 hearts) + spawn rate + drops, wood/stone hammer blocks, thick stick "invincible" answer, wither bone 70% drop use, Flash fire-variant fire spread, royal fang placement. Proposed: restructure to spec/<item>.md (Spec / Open / Resolved).
- Next: Fabric 26.4.1 dev server with fabric-api + polymer; rename template package/modid; implement per spec.
- Open questions / blockers:
  - Which vanilla base item.
  - Which behaviors need code vs components.
  - Polymer autohost through the k3s service.
- Last updated: 2026-12-23
