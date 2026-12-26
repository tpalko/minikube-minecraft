package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.UUID;
import net.minecraft.ChatFormatting;
import net.minecraft.network.chat.Component;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerPlayer;

/**
 * Per-player skull cooldown, tracked server-side. Deliberately not the vanilla item cooldown:
 * that greys out the whole item on the client and would also block arrows.
 * In memory only: a server restart clears cooldowns.
 */
public final class SkullCooldowns {
	private static final Map<UUID, Long> READY_AT = new HashMap<>();

	private SkullCooldowns() {
	}

	/** Starts the cooldown and returns true if the skull is ready; false if still cooling down. */
	public static boolean tryStart(ServerPlayer player) {
		long now = player.level().getServer().getTickCount();
		Long readyAt = READY_AT.get(player.getUUID());
		if (readyAt != null && now < readyAt) {
			return false;
		}
		READY_AT.put(player.getUUID(), now + WitherBowTuning.SKULL_COOLDOWN_TICKS);
		return true;
	}

	/** Action bar: "Wither skull: Ns" while cooling down, "Wither skull ready" once, while holding the bow. */
	static void tick(MinecraftServer server) {
		long now = server.getTickCount();
		if (READY_AT.isEmpty() || now % WitherBowTuning.ACTION_BAR_INTERVAL_TICKS != 0) {
			return;
		}
		Iterator<Map.Entry<UUID, Long>> it = READY_AT.entrySet().iterator();
		while (it.hasNext()) {
			Map.Entry<UUID, Long> entry = it.next();
			ServerPlayer player = server.getPlayerList().getPlayer(entry.getKey());
			long remaining = entry.getValue() - now;
			boolean holding = player != null && isHoldingWitherBow(player);
			if (remaining > 0) {
				if (holding) {
					long seconds = (remaining + 19) / 20;
					player.sendOverlayMessage(Component.literal("Wither skull: " + seconds + "s").withStyle(ChatFormatting.GRAY));
				}
			} else {
				if (holding) {
					player.sendOverlayMessage(Component.literal("Wither skull ready").withStyle(ChatFormatting.DARK_GREEN));
				}
				it.remove();
			}
		}
	}

	private static boolean isHoldingWitherBow(ServerPlayer player) {
		return player.getMainHandItem().getItem() instanceof WitherBowItem
			|| player.getOffhandItem().getItem() instanceof WitherBowItem;
	}
}
