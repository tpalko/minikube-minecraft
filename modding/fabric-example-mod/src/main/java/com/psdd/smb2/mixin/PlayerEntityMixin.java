package com.psdd.smb2.mixin;

import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.phys.Vec3;

import org.spongepowered.asm.mixin.Mixin;
import com.llamalad7.mixinextras.injector.ModifyReturnValue;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(LivingEntity.class)
public class PlayerEntityMixin {
    
    @ModifyReturnValue(method = "getJumpPower", at = @At("RETURN"))
    private float modifyJumpPower(float original) {
        if (!((Object)(this) instanceof Player)) {
            return original; // Only modify jump power for players
        }
        return original * 5f; // Increase jump power by 50%
    }  

    @ModifyReturnValue(method = "calculateFallDamage", at = @At("RETURN"))
    private int modifyFallDamage(int original) {
        if (!((Object)(this) instanceof Player)) {
            return original;
        }
        return 0; // Reduce fall damage by 50%
    }

    @Inject(method = "jumpFromGround", at = @At("TAIL"))
    private void onJumpFromGround(CallbackInfo ci) {
        LivingEntity self = (LivingEntity)(Object)this;
        Vec3 velocity = self.getDeltaMovement();
        self.setDeltaMovement(velocity.x * 10, velocity.y, velocity.z * 10);
    }
}
