package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

import com.palkolabs.minecraft.mods.grahamsmods.GrahamsMods;
import eu.pb4.polymer.core.api.item.PolymerItem;
import java.util.List;
import net.fabricmc.fabric.api.networking.v1.context.PacketContext;
import net.minecraft.ChatFormatting;
import net.minecraft.core.HolderLookup;
import net.minecraft.core.component.DataComponents;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.sounds.SoundEvents;
import net.minecraft.sounds.SoundSource;
import net.minecraft.tags.TagKey;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.entity.projectile.Projectile;
import net.minecraft.world.entity.projectile.arrow.AbstractArrow;
import net.minecraft.world.item.BowItem;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.component.ItemLore;
import net.minecraft.world.level.Level;
import net.minecraft.world.phys.Vec3;

/**
 * W08 Wither Bow, tier 1. Vanilla clients see a regular bow (Polymer).
 * Draw + release: withering arrow. Sneak + right-click: wither skull on a cooldown.
 */
public class WitherBowItem extends BowItem implements PolymerItem {
	public static final TagKey<Item> REPAIR_MATERIALS =
		TagKey.create(Registries.ITEM, GrahamsMods.id("wither_bow_repair_materials"));

	private static final Component NAME = Component.literal("Wither Bow")
		.withStyle(style -> style.withItalic(false));
	private static final List<Component> LORE = List.of(
		Component.literal("Sneak + right-click: wither skull")
			.withStyle(style -> style.withItalic(false).withColor(ChatFormatting.GRAY))
	);

	public WitherBowItem(Item.Properties properties) {
		super(properties);
	}

	public static Item.Properties properties() {
		return new Item.Properties()
			.durability(WitherBowTuning.DURABILITY)
			.enchantable(WitherBowTuning.ENCHANTABILITY)
			.repairable(REPAIR_MATERIALS)
			.component(DataComponents.LORE, new ItemLore(LORE));
	}

	@Override
	public InteractionResult use(Level level, Player player, InteractionHand hand) {
		if (player.isShiftKeyDown() && level instanceof ServerLevel serverLevel
			&& player instanceof ServerPlayer serverPlayer && SkullCooldowns.tryStart(serverPlayer)) {
			fireSkull(serverLevel, serverPlayer, hand);
			return InteractionResult.SUCCESS_SERVER;
		}
		// Not sneaking, or skull on cooldown: normal bow draw (arrows still work during the cooldown).
		return super.use(level, player, hand);
	}

	private static void fireSkull(ServerLevel level, ServerPlayer player, InteractionHand hand) {
		Vec3 look = player.getLookAngle();
		WitherBowSkull skull = new WitherBowSkull(level, player, look);
		skull.accelerationPower = WitherBowTuning.SKULL_ACCELERATION;
		skull.setPos(player.getX() + look.x, player.getEyeY() - 0.1 + look.y, player.getZ() + look.z);
		level.addFreshEntity(skull);
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
			SoundEvents.WITHER_SHOOT, SoundSource.PLAYERS, 0.5F, 1.0F);
		player.getItemInHand(hand).hurtAndBreak(WitherBowTuning.SKULL_DURABILITY_COST, player, hand);
	}

	@Override
	protected Projectile createProjectile(Level level, LivingEntity shooter, ItemStack weapon, ItemStack ammo, boolean crit) {
		Projectile projectile = super.createProjectile(level, shooter, weapon, ammo, crit);
		// Wither is applied on hit by AbstractArrowMixin. Using Arrow#addEffect instead would turn
		// picked-up arrows into free tipped Arrows of Wither.
		if (projectile instanceof AbstractArrow) {
			projectile.addTag(WitherBowTargets.ARROW_TAG);
		}
		return projectile;
	}

	// --- Polymer: what vanilla clients see ---

	@Override
	public Item getPolymerItem(ItemStack stack, PacketContext context) {
		return Items.BOW;
	}

	/** Placeholder look: the vanilla bow model (keeps the draw animation). No resource pack needed yet. */
	@Override
	public Identifier getPolymerItemModel(ItemStack stack, PacketContext context, HolderLookup.Provider lookup) {
		return BuiltInRegistries.ITEM.getKey(Items.BOW);
	}

	/** Clients have no lang entry for our item yet, so show a literal name unless the player renamed it. */
	@Override
	public void modifyBasePolymerItemStack(ItemStack out, ItemStack stack, PacketContext context, HolderLookup.Provider lookup) {
		if (!out.has(DataComponents.CUSTOM_NAME)) {
			out.set(DataComponents.CUSTOM_NAME, NAME);
		}
	}
}
