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

## Items

### Wooden Greatsword

#### Damage
10 damage

> **Q:** 10 is for which tier?

> A: 10 for wood, 12 for stone, 14 for iron, gold, diamond, 15 for netherite

#### Tiers
Wood, stone, iron, gold, diamond, netherite.

#### Attack Speed
No cooldown

> **Q:** Does "no cooldown" mean spam-click with no attack-speed penalty?

> A:yes

#### Cooldown
none
#### Durability & Repair
wood

> **Q (follow-up):** "wood" for every tier, or each tier repairs with its own material (e.g., cobblestone, iron, gold, diamond, netherite)?

> A:each tier repairs with its own ore

#### Enchantments
any
#### Targets
whoever the player is looking at
#### World Effects

#### Obtaining
A thick stick at the bottom 2 wooden swords going straight up
Same with iron, gold, diamond, netherite and stone

> **Q:** Draw the grid.

> A:
[      ][sword     ][      ]
[      ][sword      ][      ]
[      ][thickstick     ][      ]

#### Abilities
Parry with right click
Parry knocks them back and does some damage
Smash the ground with every hit

> **Q:** Parry: hold right-click like a shield, or a timing window? Blocks projectiles or only melee?

> A:both projectiles and melee

> **Q:** Parry: how much damage blocked, how much dealt back, how strong the knockback?

> A:infinite damage blockable 4-8 damage depends on how much damage they do to the player

> **Q:** "Smash the ground": visual only, or does it also hurt nearby mobs? Radius?

> A:15 by 15 radius

> **Q (follow-up):** Parry: hold right-click (like a shield) or a short timing window? (Projectiles + melee answered.)

> A:shield for as log as the player wants projectiles and melee and it slows them down while parrying

> **Q (follow-up):** Smash: how much damage does it deal to things in the 15x15? With no attack cooldown that is a spammable huge area attack. Intended?

> A:it now has a cooldown of 5 seconds it deals 10 hearts

> **Q (round 3):** Smash "10 hearts" = 20 points, which kills an unarmored player (20 health) in one hit across the 15x15. Intended, or 10 points?

> A:15 points for a crit 10 points regular

#### Appearance 
A wider version of a regular wooden sword
And taller

### Smash Bros Hammer

#### Damage
13 damage
ULTRA SMASH does 16 damage

> **Q (follow-up):** 13 / 16 is for which tier? Damage for the other tiers?

> A:wooden=7 hearts stone=8 hearts iron=9 hearts gold=9 hearts diamond=9 hearts netherite=10 hearts

> **Q (round 3):** Tier damage 7-10 conflicts with the original 13 / 16. Are 7-10 the normal hit, with SMASH 13 and ULTRA SMASH 16 for every tier? Or something else?

> A:regular SMASH wooden 7 points stone 8 points copper 9 points gold 9 points iron 9 points diamond 10 points netherite 11 points same thing with ULTRA SMASH just 7 more points for every tier with ULTRA SMASH

#### Tiers
Wood, stone, iron, gold, diamond, netherite.

#### Attack Speed
5
#### Cooldown
3 second cooldown

> **Q:** Cooldown applies to ULTRA SMASH only?

> A:yes

#### Durability & Repair
repair with only its self
#### Enchantments
any
#### Targets
closest group
#### World Effects
nothing
#### Obtaining
2 thick sticks at the bottom and wooden logs across same with iron, gold, diamond, netherite, and stone

> **Q:** Logs for every tier, or the tier's material (iron ingots, diamonds, …) for the others?

> A:

> **Q:** Draw the grid.

> A:
[ore block    ][ore block      ][ore block      ]
[      ][thick stick      ][      ]
[      ][thick stick      ][      ]

> **Q (follow-up):** Description says logs across the top; the grid says "ore block". Is that raw ore or a storage block (block of iron)? What goes on top for the wood and stone tiers?

> A:it is 2 wooden sticks going straight up in middle any ore block across

> **Q (round 3):** Latest answer says "2 wooden sticks"; earlier recipes use thick sticks. Which?

> A:thick sticks

> **Q (round 3):** "Any ore block": raw ore (iron ore) or storage block (block of iron)? Which block makes which tier, and what do the wood and stone tiers use (e.g., logs, cobblestone)?

> A:thick sticks for every tier but block of ore NO RAW ORE BLOCK NONE

#### Abilities
Right click to ULTRA SMASH
Regular left click does a regular SMASH

> **Q:** Besides damage, how do SMASH and ULTRA SMASH differ (area, knockback, launch upward)?

> A:regular SMASH does 13 hearts/points launches them upward 3 blocks ULTRA SMASH does 16 hearts/points and  launches them up 6 blocks the radius for both are 7 by 7 blocks 

#### Appearance
A big hammer (more details? Ask Crackers)
The title is all uppercase

> **Q:** Item name displays as "SMASH BROS HAMMER"?

> A:yes

### Rapid Fire CROSSBOW
(crossbows are underrated)

#### Damage
3-5 damage per shot

> **Q:** Is 3-5 random, or does it depend on something?

> A:how fast and the damage can stack

> **Q (follow-up):** "How fast and the damage can stack": what does that mean in numbers? (e.g., faster arrow = more damage, or each hit on the same target adds damage)

> A:each arrow does 4 hearts and the next one does double as many hearts. more arrows at a time = more damage

> **Q (round 3):** Doubling: 4, 8, 16, 32 ... reaches 2048 by the 10th arrow. Cap (e.g., max 16)? Does it reset after each volley, or after a few seconds without hitting?

> A:max is 18 points then resets

#### Tiers
one, the O.G one

#### Attack Speed
50
#### Cooldown
Little less than crossbow load time

> **Q:** Per arrow loaded, or total?

> A:total

#### Durability & Repair
with redstone or its self
#### Enchantments
anything

> **Q:** Multishot, Piercing, Quick Charge: allowed, and how do they combine with 10 loads?

> A:yes

#### Targets
who the players looking at
#### World Effects
nothing
#### Obtaining
A crossbow but redstone dust at the bottom corners

> **Q:** Crossbow item + 2 redstone, or full crossbow recipe with redstone added? Draw the grid.

> A:
[stick][iron][stick]
[string][tripwire hook][string]
[redstone dust][stick][redstone dust]

> **Q (follow-up):** The grid is the plain vanilla crossbow recipe. Where does the redstone go? Bottom-left and bottom-right per the description?

> A:the bottom corners

#### Abilities
Load 10 times or under then fire as many times as loaded before

> **Q:** Loading: hold right-click and it keeps loading? One arrow used per load? Fireworks allowed?

> A:fire works are allowed holding to load is allowed

> **Q:** Firing: one shot per click, or all at once?

> A:one shot shoots one arrow holding shoots all of them
> **Q:** How does the player see how many are loaded (name, lore, action bar message)?

> A:if player hovers mouse above crossbow it will say 0/10 shots loaded

> **Q (follow-up):** Holding right-click both loads and fires all. What decides which happens? (e.g., hold loads until 10 or release; then click fires one, sneak+hold fires all)

> A:right click loads them one by one then left-click shoots them one by one

> **Q (follow-up):** Does each load use one arrow (10 loads = 10 arrows)? With Multishot, does each shot fire 3?

> A:yes

> **Q (round 3):** Left-click to fire has the same vanilla-client problem as the bows. Fallback sneak + right-click to fire, like the bows?

> A:sneak left click if not then sneak right click

#### Appearance 
a regular crossbow but redstone on the bottom corners like in the crafting recipe 

### Fang katana

#### Damage
Fangs do regular evoker fang damage

> **Q:** Melee damage?

> A:yes

> **Q (follow-up):** Melee damage number?

> A:4-5 hearts

#### Tiers
fire, with blaze rof instead of stick

> **Q (follow-up):** Fire version: what does it do differently (e.g., sets targets on fire, fire fangs)? Recipe grid?

> A:it sets them on fire
[      ][fang pieces][   ]
[      ][fang pieces][   ]
[      ][blaze rod][   ]
```fire edition

#### Attack Speed
5/fast
#### Cooldown
3 second cooldown

#### Durability & Repair
fang pieces
#### Enchantments
any
#### Targets
whoever the player is looking at
#### World Effects
nothing
#### Obtaining
One stick at the bottom middle fang pieces one the top straight up

> **Q:** Draw the grid.

> A:
[      ][fang pieces][      ]
[      ][fang pieces][      ]
[      ][stick][      ]

#### Abilities
Right click to summon fangs in the direction its pointing and if pointed down summons fangs around player

> **Q:** How many fangs, how far forward?

> A:500

> **Q:** How far down must the player look to get the ring instead? Ring radius?

> A:the player needs to look down to break a block if they just point it at air then the fangs go forward the ring radius is 50

> **Q (follow-up):** 500 fangs in a line and a ring of radius 50 are far beyond an evoker (~16) and will lag the server; long lines also reach into unloaded parts of the world. Acceptable cap for line length and ring radius?

> A:25 line legnth 15 in ring radius

> **Q (round 3):** Ring radius 15: one outline (~90 fangs) or a filled circle (~700 fangs)?

> A:ring radius is now 5

#### Appearance
A katana that has gray going up from the dark handle with withering pieces of gray coming off

### Flash flash Bang bang sword

#### Damage
12 damage

#### Tiers
fire with blaze rod instead of stick

> **Q (follow-up):** Fire version: what does it do differently? Recipe grid?

> A:
[      ][lightning bits][      ]
[      ][lightning bits][      ]
[      ][blaze rod][      ]

> **Q (round 3):** Fire version: is "row of fire + lightning" its ability? Lightning fire is suppressed for the normal version; does the fire version's row of fire stay, and for how long?

> A:it lays out fire infront of the player and lightning follows the fire stays there for as long as it can or it is put out when a player left-click or rain

#### Attack Speed

> **Q (follow-up):** Blank. Value?

> A:it lines up a row of fire and strikes lightning

> **Q (round 3):** The answer above ("lines up a row of fire and strikes lightning") looks like an ability, not a speed. Is that the fire version's ability? Attack speed value (see Reference Scales)?

> A:yes

#### Cooldown
3 second cooldown

#### Durability & Repair
lightning bits
#### Enchantments
any
#### Targets
whoever the player is looking at
#### World Effects
Nothing
> **Q:** Vanilla lightning transformations allowed (creeper → charged, pig → zombified piglin, villager → witch)?

> A:yes

> **Q (follow-up):** "Nothing", but lightning starts fires. Suppress the fire?

> A:yes
#### Obtaining
Stick at the bottom 2 lightning rods on top

> **Q:** Draw the grid.

> A:
[      ][lightning bits][      ]
[      ][lightning bits][      ]
[      ][lightning rod][      ]

> **Q (follow-up):** Description says stick + 2 lightning rods; the grid says 2 lightning bits + lightning rod. Which is right?

> A:one lightning rod 2 lightning bits

#### Abilities
Every time it hits something lightning strikes, the lightning hits the opponent
Right-click to strike lightning wherever the player looks 

> **Q:** Right-click max range?

> A:50

#### Appearance
A stick with lightning coming out at a distance

### Lava shot bow

#### Damage
regular bow damage but lava damage added

> **Q (round 3):** "Lava damage added": how much, and for how long (e.g., sets target on fire 5 s)?

> A:it just does normal lava damage

#### Tiers
wither and lava shot

> **Q (follow-up):** "wither and lava shot": is there a combined bow that does both? What does it do, and what is its recipe?

> A:the recipe is instead a lava skull. lava wither skeletons spawn by lava lakes in the nether has the same chance to drop a regular wither skull from a regular wither skeletons
[coal][][string]
[coal][lava skull][string]
[coal][][string]

> **Q (round 3):** Combined bow moved to its own section: see Lava Wither Bow.

> A:it can still shoot wither skulls with the same cool down but also shoots arrows that spawn lava and do wither damage for 10 seconds

#### Attack Speed
100
#### Cooldown

> **Q:** Fireball cooldown?

> A:no cooldown

#### Durability & Repair
fireballs

> **Q (follow-up):** "fireballs" = fire charges?

> A:yes although there is no ammo just a cooldown that lasts 3 seconds

#### Enchantments
any
#### Targets
whoever the player is looking at
#### World Effects
nothing

> **Q (follow-up):** "Nothing", but arrows place lava and ghast fireballs explode. Does the lava stay forever or disappear (how long)? Do explosions break blocks?

> A:lava stays for 5 seconds the explosions do break blocks

#### Obtaining
Bow crafting recipe but with lava in the middle

> **Q:** Lava bucket returns an empty bucket? Draw the grid.

> A:yes it returns an empty bucket
[      ][stick][string]
[stick][lava bucket][string]
[      ][stick][string]

#### Abilities
Shoot the bow to shoot moving lava 
Left-click to shoot a fire ball

> **Q:** "Moving lava": a lava projectile, or lava placed where it lands? If placed, does it disappear later?

> A:a arrow that spawns lava where ever it hits

> **Q:** Ammo: arrows, or nothing?

> A:arrows that is all

> **Q:** Fireball: small blaze fireball or exploding ghast fireball?

> A:exploding ghast fireball

> **Q:** Left-click in the air may not be detectable from a vanilla client, and left-click on a block starts breaking it. Fallback control (e.g. sneak + right-click)?

> A:sure but show that on the bow

> **Q (follow-up):** Fireball with no cooldown = unlimited exploding fireballs. Intended, or add a cooldown or ammo (e.g., fire charge)?

> A:no ammo a 3 second cooldown 

> **Q (follow-up):** Confirm controls: right-click (draw) = lava arrow; sneak + right-click = fireball; lore line on the bow shows this.

> A:confirmed yes

#### Appearance

A bow but a moving fire ball in the middle

### Thor’s Axe

#### Damage

> **Q:** Melee damage?

> A:17 hearts/points

> **Q (round 3):** Damage when the thrown axe hits something (vanilla trident thrown = 8)?

> A:yeah

#### Tiers
itself
#### Attack Speed
5
#### Cooldown
5 second cooldown

#### Durability & Repair
lightning bits
#### Enchantments
any
> **Q:** Loyalty allowed?

> A:loyalty 3 is allready on the axe

#### Targets
anything the player looks at

> **Q (follow-up):** Does the 5x5 lightning hit other players, pets, the thrower?

> A:not the thrower and not pets

#### World Effects

> **Q (follow-up):** Blank. Lightning starts fires; allow or suppress?

> A:throwed lightning does not start fires

#### Obtaining
Axe recipe but lightning rods instead of sticks and lightning bits

> **Q:** Lightning bits replace which ingredient? Draw the grid.

> A:

> **Q (follow-up):** Grid still blank. Draw it.

> A:
[lightning bits][lightning bits][      ]
[lightning bits][lightning rods][      ]
[      ][lightning rods][      ]
#### Abilities
Throwable and when thrown summons a lot of lightning in a 5X5 radius for five seconds 
Gives opponents Lightning Sizzle(which is like poison,wither,freeze ect)

> **Q:** Returns after throw like a Loyalty trident? Still chops wood?

> A:yes

> **Q:** 5x5 area or radius 5? Strikes per second?

> A:5x5 area one strike per second

> **Q:** Lightning Sizzle: damage per second, slowness, duration? Stacks if hit again?

> A:one heart per second no slowness 20 seconds and it does stack

> **Q:** A flying axe and a custom effect icon need workarounds for vanilla clients. Plain look acceptable if needed?

> A:no try to give off sparks around the axe

> **Q (follow-up):** Lightning Sizzle "stacks": does a new hit extend the 20 s, or add more damage per second (e.g., 2 hearts, then 3 hearts)?

> A:the Lightning Sizzle can stack like more damage like one heart then 2 then 3 can stack up to 4 hearts and then goes to 20 seconds every time the player gets hit

> **Q (follow-up):** Cooldown 5 s starts on throw or on return?

> A:on thrown

#### Appearance
Like Thors hammer but an axe giving off lightning vibes

### Wither Bow

#### Damage
regular bow damage that do wither damage
#### Tiers
lava and itself wither

> **Q (follow-up):** "lava and itself": same combined-bow question as the Lava Bow.

> A:yes and lava wither

> **Q (round 3):** Combined bow moved to its own section: see Lava Wither Bow.

> A:shoots lava arrows that still summon lava but also do wither damage for 10 seconds shoots a ghast fireball that gives anything touched by explosion wither for 20 seconds with cool down of 5 seconds

#### Attack Speed
regular bow attack speed
#### Cooldown
Can still shoot arrows while in cooldown

> **Q:** Which cooldown, how long? Skulls don't have one listed.

> A:skulls have 3 second cool down

#### Durability & Repair
a wither bow or skulls
#### Enchantments
any
#### Targets
anything the bow is looking at
#### World Effects
wither

> **Q:** Skulls break blocks?

> A:yes

> **Q (follow-up):** "wither": the wither effect on targets, or wither roses / block destruction?

> A:both

#### Obtaining
Wither bones as sticks and a wither skull in the middle

> **Q:** "Wither bones": new item, or the regular bone wither skeletons drop? Draw the grid.

> A:instead of wither bones use coal
[      ][coal][string]
[coal][wither skull][string]
[      ][coal][string]

#### Abilities
Right-click can shoot withering arrows
Left-click shoot wither skulls players can hold on the left-click allowing it to show as many as they wish which is rapid-firing

> **Q:** Withering arrows: wither level and duration?

> A:wither 2 and it lasts 20 seconds

> **Q:** Skull ammo: what is used up per skull?

> A:nothing

> **Q:** Holding left-click may not be detectable from a vanilla client. Fallback control?

> A:no the player now cannot hold on the wither skulls and it has a cooldown and the fall back control will be shift-left-click

> **Q (follow-up):** Shift+left-click has the same problem as left-click: a vanilla client does not report it when aimed at air. Use sneak + right-click for skulls instead?

> A:yes

#### Appearance 
Bow with wither skull in front

### Lava Wither Bow

#### Damage

> **Q (round 3):** Damage per arrow, and what effect (wither, fire, both)?

> A:both the player is on fire while wither damage

#### Tiers

#### Attack Speed

#### Cooldown

> **Q (round 3):** Cooldowns for each ability?

> A:yes except the arrows the arrows have no cooldown

#### Durability & Repair

> **Q (round 3):** Durability (vanilla bow 384)? Repair material?

> A:384 duribility itself and lava wither skulls that come from lava wither skeletons which spawn near lava pools and set you on fire and give you wither have 30 hearts have the same chance to drop a wither skull from a wither skeleton as a wither lava wither skeleton

#### Enchantments

#### Targets

#### World Effects

> **Q (round 3):** Lava placement, block-breaking skulls, fireball explosions: which carry over?

> A:yes

#### Obtaining
From Lava shot bow answer:
[coal][][string]
[coal][lava skull][string]
[coal][][string]

> **Q (round 3):** This grid has coal down the left column; the Wither Bow uses a bow shape (coal top, left, bottom). Is the shape difference intended?

> A:i meant and theres a 70% chance for a wither bone to drop from a wither skeleton
[string][][wither bone]
[string][lava skull][wither bone]
string[][][wither bone]
#### Abilities

> **Q (round 3):** What does it do: both bows' abilities (lava arrows, withering arrows, fireballs, wither skulls)? Which control fires which?

> A:regular right-click and hold shoots arrows that summon lava and give wither for 10 seconds to whoever the arrow hits and sneak+right click to fire an exploding fire ball that gives wither to anybody who gets explodedand summons fire around the explosion

#### Appearance

> **Q (round 3):** Look?

> A:a bow with a skull with

### Lava Skull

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

### Lava Wither Skeleton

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

### Thick sticks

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

### Fang pieces

#### Damage
6 hearts/points
#### Tiers
royal ones which players can only find in a woodland mansion

> **Q (follow-up):** Royal fang pieces: what makes them different from regular ones (e.g., damage, uses, katana variant)?

> A:3 more damage looks like the same fang pieces but has a crown near it

> **Q (round 3):** Royal fang pieces: chance per woodland mansion chest, and how many?

> A:100 every woodland mansion spread outaround the woodland mansion

#### Attack Speed
900
#### Cooldown
nothing
#### Durability & Repair
nothing
#### Enchantments
any
#### Targets
any thing the player is looking at
#### World Effects
nothing
#### Obtaining
Can be found in pillager outposts and from Evokers
Used to craft the Fang Katana

> **Q:** Evoker drop rate? Outpost chest chance?

> A:Evoker drop rate is at least one every Evoker and 4 with looting 2 6 with looting 3 and 40% chance from a pillager outpost

> **Q (follow-up):** Evoker drop with Looting 1? "40% from a pillager outpost" = chance per chest, and how many?

> A:4 from outposts 2 with looting 1

#### Abilities
Can summon fangs 3 times

> **Q:** How (right-click)? Used up after 3?

> A:right-click any wherever the player is looking and one piece is three sets 

> **Q (follow-up):** "One piece is three sets": 3 right-clicks, then the piece is used up? Line or ring, and how many fangs per set?

> A:10

> **Q (round 3):** 10 fangs per set: in a line or a ring?

> A:if facing somewhere out of reach it is a line if the player is looking at somewhere where they can reach then it is a ring

#### Appearance
A mini fang

### Lighting bits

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
