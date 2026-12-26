package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.tags.EntityTypeTags;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.projectile.Projectile;
import net.minecraft.world.entity.projectile.hurtingprojectile.WitherSkull;
import net.minecraft.world.level.EntityBasedExplosionDamageCalculator;
import net.minecraft.world.level.Explosion;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.gameevent.GameEvent;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.EntityHitResult;
import net.minecraft.world.phys.HitResult;
import net.minecraft.world.phys.Vec3;

/**
 * A vanilla black wither skull (same entity type, damage and Wither II effect) that skips protected
 * targets and uses an explosion that doesn't hurt or push them. Block breaking follows mobGriefing
 * (ExplosionInteraction.MOB), as vanilla.
 */
public class WitherBowSkull extends WitherSkull {
	public WitherBowSkull(Level level, LivingEntity owner, Vec3 direction) {
		super(level, owner, direction);
		this.addTag(WitherBowTargets.SKULL_TAG);
	}

	@Override
	protected boolean canHitEntity(Entity entity) {
		return !WitherBowTargets.isProtected(entity, this.getOwner()) && super.canHitEntity(entity);
	}

	@Override
	protected void onHitEntity(EntityHitResult hitResult) {
		super.onHitEntity(hitResult);
		if (hitResult.getEntity() instanceof LivingEntity living && living.isAlive()) {
			living.addTag(WitherBowTargets.WITHERED_TAG);
		}
	}

	/** Same dispatch as Projectile#onHit, then our filtered explosion instead of WitherSkull's. */
	@Override
	protected void onHit(HitResult hitResult) {
		if (hitResult.getType() == HitResult.Type.ENTITY) {
			EntityHitResult entityHit = (EntityHitResult) hitResult;
			Entity entity = entityHit.getEntity();
			if (entity.is(EntityTypeTags.REDIRECTABLE_PROJECTILE) && entity instanceof Projectile projectile) {
				this.onRedirectProjectile(projectile);
			}
			this.onHitEntity(entityHit);
			this.level().gameEvent(GameEvent.PROJECTILE_LAND, hitResult.getLocation(), GameEvent.Context.of(this, null));
		} else if (hitResult.getType() == HitResult.Type.BLOCK) {
			BlockHitResult blockHit = (BlockHitResult) hitResult;
			this.onHitBlock(blockHit);
			this.level().gameEvent(GameEvent.PROJECTILE_LAND, blockHit.getBlockPos(),
				GameEvent.Context.of(this, this.level().getBlockState(blockHit.getBlockPos())));
		}
		if (this.level() instanceof ServerLevel) {
			this.filteredExplode();
		}
	}

	@Override
	public void killFromHeight() {
		this.filteredExplode();
	}

	private void filteredExplode() {
		Entity owner = this.getOwner();
		this.level().explode(
			this,
			Explosion.getDefaultDamageSource(this.level(), this),
			new EntityBasedExplosionDamageCalculator(this) {
				@Override
				public boolean shouldDamageEntity(Explosion explosion, Entity entity) {
					return !WitherBowTargets.isProtected(entity, owner) && super.shouldDamageEntity(explosion, entity);
				}

				@Override
				public float getKnockbackMultiplier(Entity entity) {
					return WitherBowTargets.isProtected(entity, owner) ? 0.0F : super.getKnockbackMultiplier(entity);
				}
			},
			this.getX(), this.getY(), this.getZ(),
			WitherBowTuning.SKULL_EXPLOSION_POWER,
			false,
			Level.ExplosionInteraction.MOB
		);
		this.discard();
	}
}
