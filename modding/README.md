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
[      ][      ][      ]
[      ][      ][      ]
[      ][      ][      ]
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
> A:

#### Cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
A thick stick at the bottom 2 wooden swords going straight up
Same with iron, gold, diamond, netherite and stone

> **Q:** Draw the grid.
> A:

#### Abilities
Parry with right click
Parry knocks them back and does some damage
Smash the ground with every hit

> **Q:** Parry: hold right-click like a shield, or a timing window? Blocks projectiles or only melee?
> A:

> **Q:** Parry: how much damage blocked, how much dealt back, how strong the knockback?
> A:

> **Q:** "Smash the ground": visual only, or does it also hurt nearby mobs? Radius?
> A:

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

#### Cooldown
3 second cooldown

> **Q:** Cooldown applies to ULTRA SMASH only?
> A:

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
2 thick sticks at the bottom and wooden logs across same with iron, gold, diamond, netherite, and stone

> **Q:** Logs for every tier, or the tier's material (iron ingots, diamonds, …) for the others?
> A:

> **Q:** Draw the grid.
> A:

#### Abilities
Right click to ULTRA SMASH
Regular left click does a regular SMASH

> **Q:** Besides damage, how do SMASH and ULTRA SMASH differ (area, knockback, launch upward)?
> A:

#### Appearance
A big hammer (more details? Ask Crackers)
The title is all uppercase

> **Q:** Item name displays as "SMASH BROS HAMMER"?
> A:

### Rapid Fire CROSSBOW
(crossbows are underrated)

#### Damage
3-5 damage per shot

> **Q:** Is 3-5 random, or does it depend on something?
> A:

#### Tiers

#### Attack Speed

#### Cooldown
Little less than crossbow load time

> **Q:** Per arrow loaded, or total?
> A:

#### Durability & Repair

#### Enchantments

> **Q:** Multishot, Piercing, Quick Charge: allowed, and how do they combine with 10 loads?
> A:

#### Targets

#### World Effects

#### Obtaining
A crossbow but redstone dust at the bottom corners

> **Q:** Crossbow item + 2 redstone, or full crossbow recipe with redstone added? Draw the grid.
> A:

#### Abilities
Load 10 times or under then fire as many times as loaded before

> **Q:** Loading: hold right-click and it keeps loading? One arrow used per load? Fireworks allowed?
> A:

> **Q:** Firing: one shot per click, or all at once?
> A:

> **Q:** How does the player see how many are loaded (name, lore, action bar message)?
> A:

#### Appearance 
a regular crossbow but redstone on the bottom corners like in the crafting recipe 

### Fang katana

#### Damage
Fangs do regular evoker fang damage

> **Q:** Melee damage?
> A:

#### Tiers

#### Attack Speed

#### Cooldown
3 second cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
One stick at the bottom middle fang pieces one the top straight up

> **Q:** Draw the grid.
> A:

#### Abilities
Right click to summon fangs in the direction its pointing and if pointed down summons fangs around player

> **Q:** How many fangs, how far forward?
> A:

> **Q:** How far down must the player look to get the ring instead? Ring radius?
> A:

#### Appearance
A katana that has gray going up from the dark handle with withering pieces of gray coming off

### Flash flash Bang bang sword

#### Damage
12 damage

#### Tiers

#### Attack Speed

#### Cooldown
3 second cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

> **Q:** Vanilla lightning transformations allowed (creeper → charged, pig → zombified piglin, villager → witch)?
> A:

#### Obtaining
Stick at the bottom 2 lightning rods on top

> **Q:** Draw the grid.
> A:

#### Abilities
Every time it hits something lightning strikes, the lightning hits the opponent
Right-click to strike lightning wherever the player looks 

> **Q:** Right-click max range?
> A:

#### Appearance
A stick with lightning coming out at a distance

### Lava shot bow

#### Damage

#### Tiers

#### Attack Speed

#### Cooldown

> **Q:** Fireball cooldown?
> A:

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
Bow crafting recipe but with lava in the middle

> **Q:** Lava bucket returns an empty bucket? Draw the grid.
> A:

#### Abilities
Shoot the bow to shoot moving lava 
Left-click to shoot a fire ball

> **Q:** "Moving lava": a lava projectile, or lava placed where it lands? If placed, does it disappear later?
> A:

> **Q:** Ammo: arrows, or nothing?
> A:

> **Q:** Fireball: small blaze fireball or exploding ghast fireball?
> A:

> **Q:** Left-click in the air may not be detectable from a vanilla client, and left-click on a block starts breaking it. Fallback control (e.g. sneak + right-click)?
> A:

#### Appearance

A bow but a moving fire ball in the middle

### Thor’s Axe

#### Damage

> **Q:** Melee damage?
> A:

#### Tiers

#### Attack Speed

#### Cooldown
5 second cooldown

#### Durability & Repair

#### Enchantments

> **Q:** Loyalty allowed?
> A:

#### Targets

#### World Effects

#### Obtaining
Axe recipe but lightning rods instead of sticks and lightning bits

> **Q:** Lightning bits replace which ingredient? Draw the grid.
> A:

#### Abilities
Throwable and when thrown summons a lot of lightning in a 5X5 radius for five seconds 
Gives opponents Lightning Sizzle(which is like poison,wither,freeze ect)

> **Q:** Returns after throw like a Loyalty trident? Still chops wood?
> A:

> **Q:** 5x5 area or radius 5? Strikes per second?
> A:

> **Q:** Lightning Sizzle: damage per second, slowness, duration? Stacks if hit again?
> A:

> **Q:** A flying axe and a custom effect icon need workarounds for vanilla clients. Plain look acceptable if needed?
> A:

#### Appearance
Like Thors hammer but an axe giving off lightning vibes

### Wither Bow

#### Damage

#### Tiers

#### Attack Speed

#### Cooldown
Can still shoot arrows while in cooldown

> **Q:** Which cooldown, how long? Skulls don't have one listed.
> A:

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

> **Q:** Skulls break blocks?
> A:

#### Obtaining
Wither bones as sticks and a wither skull in the middle

> **Q:** "Wither bones": new item, or the regular bone wither skeletons drop? Draw the grid.
> A:

#### Abilities
Right-click can shoot withering arrows
Left-click shoot wither skulls players can hold on the left-click allowing it to show as many as they wish which is rapid-firing

> **Q:** Withering arrows: wither level and duration?
> A:

> **Q:** Skull ammo: what is used up per skull?
> A:

> **Q:** Holding left-click may not be detectable from a vanilla client. Fallback control?
> A:

#### Appearance 
Bow with wither skull in front

### Thick sticks

#### Damage
Can do 3 damage when by itself

#### Tiers

#### Attack Speed

#### Cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
Players can get them when chopping trees
Used to craft greatswords and smash bros hammer

> **Q:** Drop chance per log? Any tree, any tool?
> A:

> **Q:** Also craftable (from planks or sticks)? Draw the grid.
> A:

#### Abilities

#### Appearance
Exactly what it sounds like

### Fang pieces

#### Damage

#### Tiers

#### Attack Speed

#### Cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
Can be found in pillager outposts and from Evokers
Used to craft the Fang Katana

> **Q:** Evoker drop rate? Outpost chest chance?
> A:

#### Abilities
Can summon fangs 3 times

> **Q:** How (right-click)? Used up after 3?
> A:

#### Appearance
A mini fang

### Lighting bits

#### Damage

#### Tiers

#### Attack Speed

#### Cooldown

#### Durability & Repair

#### Enchantments

#### Targets

#### World Effects

#### Obtaining
Used to craft Thor’s axe

> **Q:** Where do they come from (drops, loot, crafting)? Not specified yet.
> A:

#### Abilities
Can summon lighting 3 times

> **Q:** How (right-click)? Used up after 3?
> A:

#### Appearance 
Lightning but broken up into three pieces
