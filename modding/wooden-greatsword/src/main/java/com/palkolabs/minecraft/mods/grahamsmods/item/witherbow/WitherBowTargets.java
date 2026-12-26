package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.OwnableEntity;
import net.minecraft.world.entity.animal.golem.IronGolem;
import net.minecraft.world.entity.monster.Enemy;
import net.minecraft.world.entity.npc.villager.AbstractVillager;
import net.minecraft.world.entity.player.Player;
import org.jspecify.annotations.Nullable;

/** Who the Wither Bow may not hurt, plus the entity tags used to track its projectiles. */
public final class WitherBowTargets {
	/** Scoreboard tag on arrows fired from a Wither Bow. */
	public static final String ARROW_TAG = "grahamsmods.wither_bow_arrow";
	/** Scoreboard tag on wither skulls fired from a Wither Bow. */
	public static final String SKULL_TAG = "grahamsmods.wither_bow_skull";
	/** Scoreboard tag on mobs hit by Wither Bow wither (for wither rose drops). */
	public static final String WITHERED_TAG = "grahamsmods.wither_bow_withered";

	private WitherBowTargets() {
	}

	/** Players, the shooter, tamed pets, villagers and iron golems are never hurt. */
	public static boolean isProtected(Entity target, @Nullable Entity shooter) {
		if (target == shooter || target instanceof Player) {
			return true;
		}
		if (target instanceof OwnableEntity pet && pet.getOwnerReference() != null && !(target instanceof Enemy)) {
			return true;
		}
		return target instanceof AbstractVillager || target instanceof IronGolem;
	}
}
