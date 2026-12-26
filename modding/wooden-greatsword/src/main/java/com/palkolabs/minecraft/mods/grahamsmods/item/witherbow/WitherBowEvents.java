package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

import net.fabricmc.fabric.api.entity.event.v1.ServerLivingEntityEvents;
import net.fabricmc.fabric.api.event.lifecycle.v1.ServerTickEvents;
import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.tags.DamageTypeTags;
import net.minecraft.world.damagesource.DamageSource;
import net.minecraft.world.damagesource.DamageTypes;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.item.ItemEntity;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.gamerules.GameRules;

public final class WitherBowEvents {
	private WitherBowEvents() {
	}

	public static void register() {
		ServerTickEvents.END_SERVER_TICK.register(SkullCooldowns::tick);
		ServerLivingEntityEvents.AFTER_DEATH.register(WitherBowEvents::onDeath);
	}

	/**
	 * Vanilla only leaves a wither rose when the Wither boss kills something. Copy that rule
	 * (place the block if mobGriefing and there's room, otherwise drop the item) for mobs
	 * killed by Wither Bow wither or skulls.
	 */
	private static void onDeath(LivingEntity entity, DamageSource source) {
		if (!(entity.level() instanceof ServerLevel level) || entity instanceof Player) {
			return;
		}
		boolean diedOfBowWither = source.is(DamageTypes.WITHER) && entity.entityTags().contains(WitherBowTargets.WITHERED_TAG);
		if (!diedOfBowWither && !isFromBowSkull(source)) {
			return;
		}
		boolean placed = false;
		if (level.getGameRules().get(GameRules.MOB_GRIEFING)) {
			BlockPos pos = entity.blockPosition();
			BlockState rose = Blocks.WITHER_ROSE.defaultBlockState();
			if (level.getBlockState(pos).isAir() && rose.canSurvive(level, pos)) {
				level.setBlockAndUpdate(pos, rose);
				placed = true;
			}
		}
		if (!placed) {
			level.addFreshEntity(new ItemEntity(level, entity.getX(), entity.getY(), entity.getZ(), new ItemStack(Items.WITHER_ROSE)));
		}
	}

	/** Direct skull hit (wither_skull damage) or the skull's explosion. */
	private static boolean isFromBowSkull(DamageSource source) {
		Entity direct = source.getDirectEntity();
		return direct != null && direct.entityTags().contains(WitherBowTargets.SKULL_TAG)
			&& (source.is(DamageTypes.WITHER_SKULL) || source.is(DamageTypeTags.IS_EXPLOSION));
	}
}
