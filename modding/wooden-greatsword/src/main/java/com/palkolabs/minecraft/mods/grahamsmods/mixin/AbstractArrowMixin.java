package com.palkolabs.minecraft.mods.grahamsmods.mixin;

import com.palkolabs.minecraft.mods.grahamsmods.item.witherbow.WitherBowTargets;
import com.palkolabs.minecraft.mods.grahamsmods.item.witherbow.WitherBowTuning;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.projectile.Projectile;
import net.minecraft.world.entity.projectile.arrow.AbstractArrow;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

/** Wither Bow arrows (tagged at creation): pass through protected targets; apply Wither II on hit. */
@Mixin(AbstractArrow.class)
public abstract class AbstractArrowMixin {
	@Inject(method = "canHitEntity", at = @At("HEAD"), cancellable = true)
	private void grahamsmods$skipProtected(Entity entity, CallbackInfoReturnable<Boolean> cir) {
		AbstractArrow self = (AbstractArrow) (Object) this;
		if (self.entityTags().contains(WitherBowTargets.ARROW_TAG)
			&& WitherBowTargets.isProtected(entity, ((Projectile) self).getOwner())) {
			cir.setReturnValue(false);
		}
	}

	@Inject(method = "doPostHurtEffects", at = @At("HEAD"))
	private void grahamsmods$applyWither(LivingEntity mob, CallbackInfo ci) {
		AbstractArrow self = (AbstractArrow) (Object) this;
		if (self.entityTags().contains(WitherBowTargets.ARROW_TAG)) {
			mob.addEffect(new MobEffectInstance(MobEffects.WITHER,
				WitherBowTuning.ARROW_WITHER_TICKS, WitherBowTuning.ARROW_WITHER_AMPLIFIER), self.getEffectSource());
			mob.addTag(WitherBowTargets.WITHERED_TAG);
		}
	}
}
