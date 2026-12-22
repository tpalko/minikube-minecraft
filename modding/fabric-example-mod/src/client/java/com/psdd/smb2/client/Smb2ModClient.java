package com.psdd.smb2.client;

import com.psdd.smb2.Smb2Mod;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.rendering.v1.EntityModelLayerRegistry;
import net.fabricmc.fabric.api.client.rendering.v1.EntityRendererRegistry;

public class Smb2ModClient implements ClientModInitializer {

	@Override
	public void onInitializeClient() {
		// Register the geometry layer defined by the Blockbench model, then the renderer.
		EntityModelLayerRegistry.registerModelLayer(gribshark.LAYER_LOCATION, gribshark::createBodyLayer);
		EntityRendererRegistry.register(Smb2Mod.COMPANION, CompanionRenderer::new);
	}
}
