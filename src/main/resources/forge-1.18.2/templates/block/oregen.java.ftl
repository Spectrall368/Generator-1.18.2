<#--
 # MCreator (https://mcreator.net/)
 # Copyright (C) 2012-2020, Pylo
 # Copyright (C) 2020-2021, Pylo, opensource contributors
 #
 # This program is free software: you can redistribute it and/or modify
 # it under the terms of the GNU General Public License as published by
 # the Free Software Foundation, either version 3 of the License, or
 # (at your option) any later version.
 #
 # This program is distributed in the hope that it will be useful,
 # but WITHOUT ANY WARRANTY; without even the implied warranty of
 # MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 # GNU General Public License for more details.
 #
 # You should have received a copy of the GNU General Public License
 # along with this program.  If not, see <https://www.gnu.org/licenses/>.
 #
 # Additional permission for code generator templates (*.ftl files)
 #
 # As a special exception, you may create a larger work that contains part or
 # all of the MCreator code generator templates (*.ftl files) and distribute
 # that work under terms of your choice, so long as that work isn't itself a
 # template for code generation. Alternatively, if you modify or redistribute
 # the template itself, you may (at your option) remove this special exception,
 # which will cause the template and the resulting code generator output files
 # to be licensed under the GNU General Public License without this special
 # exception.
-->

<#-- @formatter:off -->
<#include "../procedures.java.ftl">
<#include "../mcitems.ftl">
package ${package}.world.features.ores;
<#assign isDimensionTag = false>
<#assign spawnBiomes = w.filterBrokenReferences(data.restrictionBiomes)>
<#if spawnBiomes?has_content>
	<#list spawnBiomes as spawnBiome>
        <#if spawnBiome == "#minecraft:is_overworld" || spawnBiome == "#minecraft:is_nether" || spawnBiome == "#minecraft:is_end">
			<#assign isDimensionTag = true>
			<#assign dimensionTag = spawnBiome>
			<#break>
		</#if>
	</#list>
</#if>

public class ${name}Feature extends OreFeature {
	private static ${name}Feature FEATURE = null;
	public static Holder<ConfiguredFeature<OreConfiguration, ?>> CONFIGURED_FEATURE = null;
	private static Holder<PlacedFeature> PLACED_FEATURE = null;

	public ${name}Feature() {
		super(OreConfiguration.CODEC);
	}

	public static Feature<?> feature() {
		FEATURE = new ${name}Feature();
		CONFIGURED_FEATURE = FeatureUtils.register("${modid}:${registryname}", FEATURE,
				new OreConfiguration(${name}FeatureRuleTest.INSTANCE, ${JavaModName}Blocks.${REGISTRYNAME}.get().defaultBlockState(), ${data.frequencyOnChunk}));
		PLACED_FEATURE = PlacementUtils.register("${modid}:${registryname}", CONFIGURED_FEATURE, List.of(
				CountPlacement.of(${data.frequencyPerChunks}), InSquarePlacement.spread(),
				HeightRangePlacement.${data.generationShape?lower_case}(VerticalAnchor.absolute(${data.minGenerateHeight}), VerticalAnchor.absolute(${data.maxGenerateHeight})),
				BiomeFilter.biome()));
		return FEATURE;
	}

	public static Holder<PlacedFeature> placedFeature() {
		return PLACED_FEATURE;
	}

	public static final Set<ResourceLocation> GENERATE_BIOMES =
	<#if spawnBiomes?has_content && !isDimensionTag>
	Set.of(
		<#list spawnBiomes as spawnBiome>
		    <#assign expandedBiomes = expandBiomeTag(spawnBiome)>
		    <#if expandedBiomes?has_content>
                <#list expandedBiomes as expandedBiome>
                new ResourceLocation("${expandedBiome}")<#sep>,
                </#list><#sep>,
		    </#if>
        </#list>
	)
	<#else>
	null
	</#if>;

	<#if spawnBiomes?has_content && isDimensionTag>
	private final Set<ResourceKey<Level>> generate_dimensions = Set.of(
		    <#if dimensionTag == "#minecraft:is_overworld">
		        Level.OVERWORLD
		    <#elseif dimensionTag == "#minecraft:is_nether">
		        Level.NETHER
		    <#else>
		        Level.END
		    </#if>
	);

	@Override public boolean place(FeaturePlaceContext<OreConfiguration> context) {
		WorldGenLevel world = context.level();
		if (!generate_dimensions.contains(world.getLevel().dimension()))
			return false;

		return super.place(context);
	}
	</#if>

	@Mod.EventBusSubscriber(bus = Mod.EventBusSubscriber.Bus.MOD) private static class ${name}FeatureRuleTest extends RuleTest {
		static final ${name}FeatureRuleTest INSTANCE = new ${name}FeatureRuleTest();
		private static final Codec<${name}FeatureRuleTest> CODEC = Codec.unit(() -> INSTANCE);
		private static final RuleTestType<${name}FeatureRuleTest> CUSTOM_MATCH = () -> CODEC;

		@SubscribeEvent public static void init(FMLCommonSetupEvent event) {
			Registry.register(Registry.RULE_TEST, new ResourceLocation("${modid}:${registryname}_match"), CUSTOM_MATCH);
		}

		@Override public boolean test(BlockState blockstate, Random random) {
		    return ${containsAnyOfBlocks(data.blocksToReplace "blockstate")};
		}

		@Override protected RuleTestType<?> getType() {
			return CUSTOM_MATCH;
		}
	}
}
<#-- @formatter:on -->
<#function expandBiomeTag biomeTag visitedTags=[]>
    <#local result = []>

    <#if biomeTag?starts_with("#")>
        <#if visitedTags?seq_contains(biomeTag)>
            <#return result>
        </#if>
        <#local nextVisited = visitedTags + [biomeTag]>
        <#local tagFound = false>

        <#local tagElements = w.getWorkspace().getTagElements()>
        <#list tagElements.keySet() as rawKey>
            <#if rawKey.type().name() == "BIOMES">
                <#local currentTag = ("#" + (rawKey.resourcePath()?contains(":")?then("", "minecraft:")) + rawKey.resourcePath())?replace("mod:", modid + ":")>
                <#if currentTag == biomeTag>
                    <#local tagFound = true>
                    <#local biomeEntries = tagElements.get(rawKey)>
                    <#list biomeEntries as entry>
                        <#local entryName = entry.name()>
                        <#if entryName?starts_with("#")>
                            <#local result = result + expandBiomeTag(entryName, nextVisited)>
                        <#else>
                            <#local result = result + [generator.map(entryName, "biomes")]>
                        </#if>
                    </#list>
                    <#break>
                </#if>
            </#if>
        </#list>

        <#if !tagFound>
            <#local result = result + [biomeTag?remove_beginning("#")]>
        </#if>
    <#else>
        <#local result = result + [biomeTag]>
    </#if>

    <#return result>
</#function>