package com.palkolabs.minecraft.mods.grahamsmods.item.witherbow;

/** All Wither Bow numbers in one place (spec/w08.md). Candidates for a config file later. */
public final class WitherBowTuning {
	public static final int DURABILITY = 250;
	/** Vanilla bow enchantability. */
	public static final int ENCHANTABILITY = 1;

	/** Withering arrows: Wither II for 20 s. Amplifier is zero-based (1 = level II). */
	public static final int ARROW_WITHER_TICKS = 20 * 20;
	public static final int ARROW_WITHER_AMPLIFIER = 1;

	/** Skull cooldown: 3 s. */
	public static final int SKULL_COOLDOWN_TICKS = 3 * 20;
	/** Vanilla wither skull explosion power. */
	public static final float SKULL_EXPLOSION_POWER = 1.0F;
	/** Vanilla wither skull acceleration (slow, ~5 blocks/s). Raise to speed skulls up. */
	public static final double SKULL_ACCELERATION = 0.1;
	public static final int SKULL_DURABILITY_COST = 1;

	/** How often (ticks) the action bar cooldown text refreshes. */
	public static final int ACTION_BAR_INTERVAL_TICKS = 10;

	private WitherBowTuning() {
	}
}
