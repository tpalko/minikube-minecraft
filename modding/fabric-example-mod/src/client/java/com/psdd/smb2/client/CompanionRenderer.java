package com.psdd.smb2.client;

import com.psdd.smb2.entity.CompanionEntity;

import net.minecraft.client.renderer.entity.MobRenderer;
import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.resources.ResourceLocation;

// Renders the companion using your Blockbench model (gribshark) and texture.
public class CompanionRenderer extends MobRenderer<CompanionEntity, gribshark<CompanionEntity>> {

	private static final ResourceLocation TEXTURE =
			new ResourceLocation("smb2", "textures/entity/texture.png");

	public CompanionRenderer(EntityRendererProvider.Context context) {
		super(context, new gribshark<>(context.bakeLayer(gribshark.LAYER_LOCATION)), 0.5f);
	}

	@Override
	public ResourceLocation getTextureLocation(CompanionEntity entity) {
		return TEXTURE;
	}
}
