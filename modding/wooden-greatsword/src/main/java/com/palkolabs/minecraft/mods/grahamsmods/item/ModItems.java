package com.palkolabs.minecraft.mods.grahamsmods.item;

import com.palkolabs.minecraft.mods.grahamsmods.GrahamsMods;
import com.palkolabs.minecraft.mods.grahamsmods.item.witherbow.WitherBowItem;
import java.util.function.Function;
import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.ResourceKey;
import net.minecraft.world.item.Item;

public final class ModItems {
	public static final Item WITHER_BOW = register("wither_bow", WitherBowItem::new, WitherBowItem.properties());

	private ModItems() {
	}

	private static Item register(String name, Function<Item.Properties, Item> factory, Item.Properties properties) {
		ResourceKey<Item> key = ResourceKey.create(Registries.ITEM, GrahamsMods.id(name));
		return Registry.register(BuiltInRegistries.ITEM, key, factory.apply(properties.setId(key)));
	}

	/** Forces class loading so the static fields above register. */
	public static void register() {
	}
}
