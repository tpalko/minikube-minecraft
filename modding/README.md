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

#### Appearance 
A wider version of a regular wooden sword
And taller

### Smash Bros Hammer

#### Damage
13 damage
ULTRA SMASH does 16 damage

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
```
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
[      ][stick][      ]
```
#### Abilities
Load 10 times or under then fire as many times as loaded before

> **Q:** Loading: hold right-click and it keeps loading? One arrow used per load? Fireworks allowed?
> A:fire works are allowed holding to load is allowed

> **Q:** Firing: one shot per click, or all at once?
> A:one shot shoots one arrow holding shoots all of them
> **Q:** How does the player see how many are loaded (name, lore, action bar message)?
> A:if player hovers mouse above crossbow it will say 0/10 shots loaded

#### Appearance 
a regular crossbow but redstone on the bottom corners like in the crafting recipe 

### Fang katana

#### Damage
Fangs do regular evoker fang damage

> **Q:** Melee damage?
> A:yes

#### Tiers
fire, with blaze rof instead of stick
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
```
#### Abilities
Right click to summon fangs in the direction its pointing and if pointed down summons fangs around player

> **Q:** How many fangs, how far forward?
> A:500

> **Q:** How far down must the player look to get the ring instead? Ring radius?
> A:the player needs to look down to break a block if they just point it at air then the fangs go forward the ring radius is 50

#### Appearance
A katana that has gray going up from the dark handle with withering pieces of gray coming off

### Flash flash Bang bang sword

#### Damage
12 damage

#### Tiers
fire with blaze rod instead of stick
#### Attack Speed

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

#### Obtaining
Stick at the bottom 2 lightning rods on top

> **Q:** Draw the grid.
> A:
[      ][lightning bits][      ]
[      ][lightning bits][      ]
[      ][lightning rod][      ]
```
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
#### Tiers
wither and lava shot
#### Attack Speed
100
#### Cooldown

> **Q:** Fireball cooldown?
> A:no cooldown

#### Durability & Repair
fireballs
#### Enchantments
any
#### Targets
whoever the player is looking at
#### World Effects
nothing
#### Obtaining
Bow crafting recipe but with lava in the middle

> **Q:** Lava bucket returns an empty bucket? Draw the grid.
> A:yes it returns an empty bucket
[      ][stick][string]
[stick][lava bucket][string]
[      ][stick][string]
```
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

#### Appearance

A bow but a moving fire ball in the middle

### Thor’s Axe

#### Damage

> **Q:** Melee damage?
> A:17 hearts/points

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
#### World Effects

#### Obtaining
Axe recipe but lightning rods instead of sticks and lightning bits

> **Q:** Lightning bits replace which ingredient? Draw the grid.
> A:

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

#### Appearance
Like Thors hammer but an axe giving off lightning vibes

### Wither Bow

#### Damage
regular bow damage that do wither damage
#### Tiers
lava and itself wither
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

#### Obtaining
Wither bones as sticks and a wither skull in the middle

> **Q:** "Wither bones": new item, or the regular bone wither skeletons drop? Draw the grid.
> A:instead of wither bones use coal
[      ][coal][string]
[coal][wither skull][string]
[      ][coal][string]
```

#### Abilities
Right-click can shoot withering arrows
Left-click shoot wither skulls players can hold on the left-click allowing it to show as many as they wish which is rapid-firing

> **Q:** Withering arrows: wither level and duration?
> A:wither 2 and it lasts 20 seconds

> **Q:** Skull ammo: what is used up per skull?
> A:nothing

> **Q:** Holding left-click may not be detectable from a vanilla client. Fallback control?
> A:no the player now cannot hold on the wither skulls and it has a cooldown and the fall back control will be shift-left-click

#### Appearance 
Bow with wither skull in front

### Thick sticks

#### Damage
Can do 3 damage when by itself

#### Tiers
all the other wood types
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
```

#### Abilities
nothing
#### Appearance
Exactly what it sounds like
a thud
### Fang pieces

#### Damage
6 hearts/points
#### Tiers
royal ones which players can only find in a woodland mansion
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

#### Abilities
Can summon fangs 3 times

> **Q:** How (right-click)? Used up after 3?
> A:right-click any wherever the player is looking and one piece is three sets 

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
#### Obtaining
Used to craft Thor’s axe

> **Q:** Where do they come from (drops, loot, crafting)? Not specified yet.
> A:from lightning strikes and the lightning strikes drop lightning bits

#### Abilities
Can summon lighting 3 times

> **Q:** How (right-click)? Used up after 3?
> A:right-click wherever the player is looking

#### Appearance 
Lightning but broken up into three pieces
