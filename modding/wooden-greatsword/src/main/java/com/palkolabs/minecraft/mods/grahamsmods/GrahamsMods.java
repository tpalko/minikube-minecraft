package com.palkolabs.minecraft.mods.grahamsmods;

import com.palkolabs.minecraft.mods.grahamsmods.item.ModItems;
import com.palkolabs.minecraft.mods.grahamsmods.item.witherbow.WitherBowEvents;
import net.fabricmc.api.ModInitializer;
import net.minecraft.resources.Identifier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class GrahamsMods implements ModInitializer {
	public static final String MOD_ID = "grahamsmods";
	public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

	@Override
	public void onInitialize() {
		ModItems.register();
		WitherBowEvents.register();
	}

	public static Identifier id(String path) {
		return Identifier.fromNamespaceAndPath(MOD_ID, path);
	}
}
