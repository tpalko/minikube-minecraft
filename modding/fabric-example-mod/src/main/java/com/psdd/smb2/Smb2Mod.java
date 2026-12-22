package com.psdd.smb2;

import com.psdd.smb2.entity.CompanionEntity;

import net.fabricmc.api.ModInitializer;
import net.fabricmc.fabric.api.biome.v1.BiomeModifications;
import net.fabricmc.fabric.api.biome.v1.BiomeSelectors;
import net.fabricmc.fabric.api.itemgroup.v1.ItemGroupEvents;
import net.fabricmc.fabric.api.object.builder.v1.entity.FabricDefaultAttributeRegistry;

import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.MobCategory;
import net.minecraft.world.entity.SpawnPlacements;
import net.minecraft.world.item.CreativeModeTabs;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.SpawnEggItem;
import net.minecraft.world.level.levelgen.Heightmap;

public class Smb2Mod implements ModInitializer {
	public static final String MOD_ID = "smb2";

	// The custom mob's entity type. Registered before onInitialize runs (static init).
	public static final EntityType<CompanionEntity> COMPANION = Registry.register(
			BuiltInRegistries.ENTITY_TYPE,
			new ResourceLocation(MOD_ID, "companion"),
			EntityType.Builder.of(CompanionEntity::new, MobCategory.CREATURE)
					.sized(0.9f, 0.9f)
					.build("companion"));

	// A spawn egg so the mob is easy to test in creative, independent of world spawning.
	public static final Item COMPANION_SPAWN_EGG = Registry.register(
			BuiltInRegistries.ITEM,
			new ResourceLocation(MOD_ID, "companion_spawn_egg"),
			new SpawnEggItem(COMPANION, 0x8f8f8f, 0xffd0a0, new Item.Properties()));

	@Override
	public void onInitialize() {
		// Attributes (health, speed, etc.) must be registered for any living entity.
		FabricDefaultAttributeRegistry.register(COMPANION, CompanionEntity.createAttributes());

		// Where the mob is allowed to spawn: on solid ground, using the standard animal spawn check.
		SpawnPlacements.register(
				COMPANION,
				SpawnPlacements.Type.ON_GROUND,
				Heightmap.Types.MOTION_BLOCKING_NO_LEAVES,
				CompanionEntity::checkCompanionSpawnRules);

		// Natural spawning in overworld biomes. Args: weight, minGroup, maxGroup.
		BiomeModifications.addSpawn(
				BiomeSelectors.foundInOverworld(),
				MobCategory.CREATURE,
				COMPANION,
				10, 1, 3);

		// Put the spawn egg in the vanilla "Spawn Eggs" creative tab.
		ItemGroupEvents.modifyEntriesEvent(CreativeModeTabs.SPAWN_EGGS)
				.register(entries -> entries.accept(COMPANION_SPAWN_EGG));
	}
}
