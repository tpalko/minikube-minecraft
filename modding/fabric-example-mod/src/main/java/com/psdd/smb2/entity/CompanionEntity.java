package com.psdd.smb2.entity;

import org.jetbrains.annotations.Nullable;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.AgeableMob;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.MobSpawnType;
import net.minecraft.world.entity.TamableAnimal;
import net.minecraft.world.entity.ai.attributes.AttributeSupplier;
import net.minecraft.world.entity.ai.attributes.Attributes;
import net.minecraft.world.entity.ai.goal.FloatGoal;
import net.minecraft.world.entity.ai.goal.FollowOwnerGoal;
import net.minecraft.world.entity.ai.goal.LookAtPlayerGoal;
import net.minecraft.world.entity.ai.goal.RandomLookAroundGoal;
import net.minecraft.world.entity.ai.goal.SitWhenOrderedToGoal;
import net.minecraft.world.entity.ai.goal.TemptGoal;
import net.minecraft.world.entity.ai.goal.WaterAvoidingRandomStrollGoal;
import net.minecraft.world.entity.animal.Animal;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.crafting.Ingredient;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.LevelAccessor;
import net.minecraft.core.BlockPos;
import net.minecraft.util.RandomSource;

public class CompanionEntity extends TamableAnimal {

	public CompanionEntity(EntityType<? extends TamableAnimal> type, Level level) {
		super(type, level);
	}

	// Base stats for the entity. Referenced from Smb2Mod during registration.
	public static AttributeSupplier.Builder createAttributes() {
		return Animal.createMobAttributes()
				.add(Attributes.MAX_HEALTH, 12.0)
				.add(Attributes.MOVEMENT_SPEED, 0.3)
				.add(Attributes.ATTACK_DAMAGE, 2.0);
	}

	// Standard "animals spawn on grass in light" rule, matching vanilla passive mobs.
	public static boolean checkCompanionSpawnRules(EntityType<CompanionEntity> type, LevelAccessor level,
			MobSpawnType spawnType, BlockPos pos, RandomSource random) {
		return Animal.checkAnimalSpawnRules(type, level, spawnType, pos, random);
	}

	@Override
	protected void registerGoals() {
		this.goalSelector.addGoal(0, new FloatGoal(this));
		this.goalSelector.addGoal(1, new SitWhenOrderedToGoal(this));
		this.goalSelector.addGoal(2, new FollowOwnerGoal(this, 1.0, 10.0f, 2.0f, false));
		this.goalSelector.addGoal(3, new TemptGoal(this, 1.1, Ingredient.of(Items.BONE), false));
		this.goalSelector.addGoal(4, new WaterAvoidingRandomStrollGoal(this, 1.0));
		this.goalSelector.addGoal(5, new LookAtPlayerGoal(this, Player.class, 6.0f));
		this.goalSelector.addGoal(6, new RandomLookAroundGoal(this));
	}

	@Override
	public boolean isFood(ItemStack stack) {
		return stack.is(Items.BONE) || stack.is(Items.ROTTEN_FLESH);
	}

	// Right-click behavior: tame with bones, then toggle sitting for the owner.
	@Override
	public InteractionResult mobInteract(Player player, InteractionHand hand) {
		ItemStack stack = player.getItemInHand(hand);

		if (this.level().isClientSide) {
			boolean canInteract = this.isOwnedBy(player) || this.isTame()
					|| (stack.is(Items.BONE) && !this.isTame());
			return canInteract ? InteractionResult.CONSUME : InteractionResult.PASS;
		}

		if (this.isTame()) {
			if (this.isOwnedBy(player)) {
				this.setOrderedToSit(!this.isOrderedToSit());
				this.jumping = false;
				this.navigation.stop();
				this.setTarget(null);
				return InteractionResult.SUCCESS;
			}
		} else if (stack.is(Items.BONE)) {
			if (!player.getAbilities().instabuild) {
				stack.shrink(1);
			}
			if (this.random.nextInt(3) == 0) {
				this.tame(player);
				this.navigation.stop();
				this.setOrderedToSit(true);
				this.level().broadcastEntityEvent(this, (byte) 7); // hearts
			} else {
				this.level().broadcastEntityEvent(this, (byte) 6); // smoke
			}
			return InteractionResult.SUCCESS;
		}

		return super.mobInteract(player, hand);
	}

	@Nullable
	@Override
	public AgeableMob getBreedOffspring(ServerLevel level, AgeableMob partner) {
		CompanionEntity baby = com.psdd.smb2.Smb2Mod.COMPANION.create(level);
		if (baby != null) {
			baby.setOwnerUUID(this.getOwnerUUID());
			baby.setTame(this.isTame());
		}
		return baby;
	}
}
