declare namespace App {
	interface Locals {
		/**
		 * The page whose blocks are rendering, set by MarketingBlocks.astro.
		 * Block components only receive their own value, so blocks that show
		 * page details (the Article block's published date) read it here.
		 */
		blocksPage?: { publishedAt: Date | null };
	}
}
