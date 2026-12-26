# Graham's Mods

## Overview 

This README holds basic description of new items to introduce to Minecraft (java edition). 

### File Structure

```
fabric-example-mod: initial sandbox for mod development, essentially trash but do not delete
wooden-greatsword: a newly cloned repo for actual mod developent, named as such but may hold multiple new weapons and items and therefore could be renamed appropriately later on
```

## Conventions

Answer prompts inline after `A:`. Write `n/a` where a section doesn't apply.

> **Q:** Damage numbers in this file are points (1 point = half a heart; netherite sword = 8) or hearts?

> A points

> **Q (follow-up):** Attack speed answers (5, 50, 100, 900, 0.1) are far from vanilla (sword 1.6). Anything 20 or higher all means "no cooldown"; 0.1 means one full swing every 10 s. Use the Attack speed table under Reference Scales to pick values.

> A:

> **Q (follow-up):** Area attacks (Greatsword 15x15, Hammer 7x7, Thor's Axe 5x5, Fang ring) hit everyone nearby, not just who the player looks at. Do they hurt other players? Pets? Villagers? The user?

> A:

> **Q (follow-up):** Some items list a "Tier" that is really a variant (fire version with a blaze rod, lava/wither bows listing each other, thick sticks per wood type). For each one, what does the variant do differently?

> A:

> **Q (follow-up):** Durability: how many uses for each item and tier? (vanilla reference: wood 59, stone 131, iron 250, gold 32, diamond 1561, netherite 2031, bow 384, crossbow 465.)

> A:

> **Q (round 3):** Many answers say "hearts" (Greatsword smash 10, Hammer tiers 7-10, Crossbow 4, Katana 4-5, Thor's Axe 17, Lightning Sizzle 1/s) while this answer says points. 1 heart = 2 points, so it doubles. Go through each and mark hearts or points, or confirm every number is points.

> A:

Sections under each item:

- **Damage**: melee/projectile/ability damage.
- **Tiers**: which material versions exist and what changes per tier (damage, durability, speed).
- **Attack Speed**: swings per second (vanilla sword 1.6, axe 0.8).
- **Cooldown**: length, and whether it blocks only the ability or the whole item.
- **Durability & Repair**: uses before breaking; anvil repair material.
- **Enchantments**: which apply.
- **Targets**: who abilities can hurt (mobs, players, pets, villagers, the user).
- **World Effects**: fire, explosions, placed blocks; follow `mobGriefing` or not.
- **Obtaining**: crafting grid, drops, loot chests, creative tab.
- **Abilities**: special mechanics (right-click, left-click, etc.).
- **Appearance**

Recipe grid template:

```
[      ][      ][   ]
[      ][      ][   ]
[      ][      ][   ]
```

## Reference Scales

Vanilla Java values (minecraft.wiki, 26.4.1) and our servers' settings. Use these to pick numbers. 20 ticks = 1 second.

### Health

| Thing | Health (points) |
|---|---|
| Player | 20 |
| Zombie, skeleton | 20 |
| Iron golem | 100 |
| Wither | 300 |
| Warden | 500 |

Armor and Protection reduce damage taken; a fully armored player takes much less than the number listed.

### Melee damage (points)

| Weapon | Wood | Stone | Iron | Gold | Diamond | Netherite |
|---|---|---|---|---|---|---|
| Fist | 1 | | | | | |
| Sword | 4 | 5 | 6 | 4 | 7 | 8 |
| Axe | 7 | 9 | 9 | 7 | 9 | 10 |
| Trident | | | | | | 9 (one tier) |
| Mace (normal hit) | | | | | | 6 (one tier) |

### Attack speed (full-strength swings per second)

Cooldown between full-strength swings = 20 / speed ticks. Valid range 0 to 1024; anything 20 or higher is effectively no cooldown (1 tick).

| Weapon | Speed | Seconds between full swings |
|---|---|---|
| Fist | 4 | 0.25 |
| Sword | 1.6 | 0.6 |
| Trident | 1.1 | 0.9 |
| Axe (gold, diamond, netherite) | 1.0 | 1.0 |
| Axe (iron) | 0.9 | 1.1 |
| Axe (wood, stone) | 0.8 | 1.25 |
| Mace | 0.6 | 1.65 |

Bows and crossbows don't use attack speed; they use draw/load time (below).

### Bows and crossbows

| | Value |
|---|---|
| Bow full draw | 0.9 s |
| Bow damage | 1 (tap) to 6 (full draw), crit up to 11 |
| Crossbow load | 1.25 s; Quick Charge I/II/III = 1 / 0.75 / 0.5 s |
| Crossbow arrow damage | 7 to 11 |

### Durability (uses)

| Wood | Stone | Iron | Gold | Diamond | Netherite | Bow | Crossbow | Trident | Mace | Shield |
|---|---|---|---|---|---|---|---|---|---|---|
| 59 | 131 | 250 | 32 | 1561 | 2031 | 384 | 465 | 250 | 500 | 336 |

### Cooldowns (vanilla items)

| Item | Cooldown |
|---|---|
| Ender pearl | 1 s |
| Evoker fang spell | 5 s |
| Goat horn | 7 s |

### Abilities and effects

| Thing | Value |
|---|---|
| Lightning bolt | 5 damage, sets target on fire; fire in 2-block radius (Normal/Hard) |
| Evoker fang | 6 damage each (Normal) |
| Evoker line attack | 16 fangs over 20 blocks |
| Evoker circle attack | 5 fangs at radius 1.5 + 8 fangs at radius 2.5 |
| Mace smash area | 2.5-block radius knockback |
| Wither I | 1 damage every 2 s |
| Wither II | 1 damage every 1 s |
| Poison I | 1 damage every 1.25 s (can't kill) |
| Wither skeleton hit | Wither I for 10 s |

Total damage from an effect = damage per second × seconds. Example: 2 points/s for 20 s = 40 points = two full player health bars.

### Explosions (power)

| Source | Power |
|---|---|
| Ghast fireball | 1 (sets fire) |
| Wither skull | 1 |
| Creeper | 3 (charged: 6) |
| TNT | 4 |

### Distance

| Thing | Blocks |
|---|---|
| Melee reach | 3 |
| Block reach | 4.5 |
| Our servers: simulation distance (things move/act) | 10 chunks = 160 |
| Our servers: view distance | 10 chunks = 160 |

Anything beyond ~160 blocks from a player is frozen (not simulated). An area "15x15" = 225 blocks of ground; "radius 50" = a circle 100 blocks across.

### Drop chances

| Drop | Chance |
|---|---|
| Wither skeleton skull | 2.5%; +1% per Looting level |
| Evoker totem of undying | 100% |
| Evoker emeralds | 0-1 at 50%; Looting III 0-4 |

## Weapons

See `spec/*`.

## Items 

### I1. Lava Skull

#### Obtaining
Drops from Lava Wither Skeletons, same chance as a wither skull from a wither skeleton (vanilla 2.5%, +1% per Looting level).

> **Q (round 3):** Only from player kills (like vanilla wither skulls)?

> A:yes

#### Uses
Crafts the Lava Wither Bow.

> **Q (round 3):** Placeable as a block like a wither skull? Wearable? Any other use?

> A:no

#### Appearance

> **Q (round 3):** Look (e.g., wither skull with lava cracks)?

> A:wither skull with lava pouring down the sides but not all the way covered

### I2: Thick sticks

#### Damage
Can do 3 damage when by itself

#### Tiers
all the other wood types

> **Q (follow-up):** Per wood type: different stats, or only different look?

> A:only different look

#### Attack Speed
0.1
#### Cooldown
no cooldown
#### Durability & Repair
no durability
#### Enchantments
any
#### Targets
anything the player looks at
#### World Effects
nausea

> **Q (follow-up):** Nausea: given to whoever is hit? Duration?

> A:yes for 10 seconds

#### Obtaining
Players can get them when chopping trees
Used to craft greatswords and smash bros hammer

> **Q:** Drop chance per log? Any tree, any tool?

> A:60% chance with any thing but an axe it has a 90% chance to drop when using an axe

> **Q:** Also craftable (from planks or sticks)? Draw the grid.

> A:sticks any wher together on the board/grid
[      ][stick][stick]
[      ][      ][   ]
[      ][      ][   ]

> **Q (follow-up):** Drop is per log block broken? How many thick sticks does the 2-stick recipe make?

> A:one

> **Q (round 3):** 60% / 90% chance is per log block broken?

> A:the log is  INVINCIBLE except for a cactus and lava and smelting

#### Abilities
nothing
#### Appearance
Exactly what it sounds like
a thud

> **Q (follow-up):** "a thud": a sound when it hits something?

> A:yes

### I3: Fang / Royal Fang pieces

#### Damage

regular:    6 points
royal:      9 points

#### Tiers

Fang
Royal Fang

> **Q (follow-up):** Royal fang pieces: what makes them different from regular ones (e.g., damage, uses, katana variant)?

> A: we will describe the differences in each category

> **Q (round 3):** Royal fang pieces: chance per woodland mansion chest, and how many?

> A: will describe under obtaining

#### Attack Speed

900

#### Cooldown

1 second

#### Durability & Repair

nothing

#### Enchantments

any

#### Targets

any thing the player is looking at

#### World Effects

nothing

#### Obtaining

as an Evoker drop: no looting = 70%, looting 1 = 80%, looting 2 = 90%, looting 3 = 100%
as finding in the world, 40% chance from a pillager outpost
as finding in a woodland mansion, 0-3 pieces (chance evenly distributed) per chest
fang pieces cannot be crafted 

#### Abilities

When right-clicking, fangs come up from the ground. 
If the player is looking beyond their reach, it creates a line of 10 fangs side to side.
If the player is looking within their reach, it creates two concentric rings around the player.
This can be done three times per piece.
After this is used up and removed from inventory.

#### Appearance

A mini fang

---

### I4: Lighting bits

#### Damage
3-4
#### Tiers
its self
#### Attack Speed
5
#### Cooldown
no cooldown
#### Durability & Repair
nothing
#### Enchantments
any
#### Targets
anything the player is looking at
#### World Effects
Lightning Sizzle

> **Q (follow-up):** Lightning Sizzle on whoever the bit hits in melee, or on whoever its lightning strikes? Duration?

> A:whoever the lightning strkes for 30 seconds

#### Obtaining
Used to craft Thor’s axe

> **Q:** Where do they come from (drops, loot, crafting)? Not specified yet.

> A:from lightning strikes and the lightning strikes drop lightning bits

> **Q (follow-up):** Drop chance and count per lightning strike? Natural storm lightning only, or also lightning from the Flash sword / Thor's Axe? (If mod lightning drops bits, they are unlimited.)

> A:60% drop chance 2 per lightning strike

> **Q (round 3):** Do strikes caused by the mod (Flash sword on every hit, Thor's Axe, lightning bits) also drop bits? If yes, bits are unlimited. Natural storm lightning only?

> A:only natural

#### Abilities
Can summon lighting 3 times

> **Q:** How (right-click)? Used up after 3?

> A:right-click wherever the player is looking

> **Q (follow-up):** 3 strikes, then the bit is used up? Max range?

> A:yes it is used up the range is 10 blocks

#### Appearance 
Lightning but broken up into three pieces

## Mobs

### M1: Lava Wither Skeleton

#### Health

> **Q (round 3):** Health (vanilla wither skeleton 20)?

> A:10 hearts

#### Damage

> **Q (round 3):** Melee damage and effect (vanilla wither skeleton: 8 + Wither I 10 s)? Sets targets on fire?

> A:yes and sets them on fire

#### Behavior

> **Q (round 3):** Same as a wither skeleton otherwise? Immune to fire and lava? Can it swim in lava?

> A:yes

#### Spawning
Spawns by lava lakes in the Nether.

> **Q (round 3):** How common (e.g., 1 in 10 wither skeletons, or its own spawn)? Nether fortresses too, or only near lava?

> A:only near lava only in the nether

#### Drops
Lava skull, same chance as a wither skull from a wither skeleton.

> **Q (round 3):** Other drops (e.g., coal, bones, magma cream)?

> A:yes

#### Appearance

> **Q (round 3):** Vanilla clients can only draw existing mob shapes. OK to look like a wither skeleton with a different texture and fire/lava particles?

> A:yes with lava pouring down the sides but not fully covering the head with half black half lava spreaded around the body with a drippy look
