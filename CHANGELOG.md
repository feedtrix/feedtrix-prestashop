# Changelog

## 1.6.1

- The sign-up link in the module tells FeedTrix where the module was downloaded from (GitHub, FeedTrix panel or PrestaShop Addons), so we know which channel works. No store or customer data is sent.

## 1.6.0

- "AI-ready store" badge in the store footer with a link to the public AI readiness report (off by default, switch in Settings and in the FeedTrix panel).
- Settings: separate switches for the product feeds (Google Merchant Center with UCP checkout, ChatGPT, Meta). FeedTrix serves the feeds, so the switches are saved in FeedTrix; a feed that is off returns 404 and the Google switch also turns off the store UCP profile.
- Price and stock changes are sent to FeedTrix after the response to the customer (PHP-FPM), so saving an order does not wait for FeedTrix.

## 1.5.0

- WebMCP: tools for AI agents in the browser (search products, product details, categories, compare, cart, discount codes, checkout page). The agent never pays: the customer confirms the order. New switch in Settings, on by default.
- Sales from AI: carts changed by an AI agent count as sales from AI (webmcp).
- Catalog gaps on the Overview tab are shown in the back office language.

## 1.4.0

- Meta catalog feed (XML) for Facebook, Instagram and the Meta AI shopping assistant (Muse), shown with the other feed URLs.
- Sales from AI: visits from Meta AI (meta.ai) are recognized.
- AI bot statistics: Meta-ExternalFetcher and meta-webindexer (Meta AI) are counted.

## 1.3.0

- Module page like the Shoper app: Overview tab (plan, products in AI and the plan limit, AI bots and agents, AI shopping readiness, orders from AI, catalog gaps, feed URLs) and Settings tab with feature switches.

## 1.2.0

- /.well-known/ard.json (Agentic Resource Discovery): AI agents and Google Lighthouse find the store's MCP server and /llms.txt files.
- /agents.md: instructions for AI shopping agents.
- /.well-known/ucp: Universal Commerce Protocol profile (catalog search and lookup over MCP).

## 1.1.0

- AI shopping: the configuration page shows the product feed URLs for Google Merchant Center (XML) and ChatGPT (JSONL), with a link to the catalog readiness check in the FeedTrix panel.
- Product export sends the manufacturer, MPN, UPC and ISBN, so the feeds include the brand and product identifiers.

## 1.0.1

- PrestaShop Addons validator fixes: escaped admin template output, license headers, .htaccess, no Context::getContext() in classes, phpstan level 5 clean.

## 1.0.0

- Same features as the WooCommerce plugin.
- FeedTrix structured data (JSON-LD) on product pages:
  - extends the theme's Product node (AI description, attributes, tagged offer link) or adds its own node with the live price and availability;
  - adds a FAQPage node.
- Optional "Questions and answers" tab on product pages.
- /llms-full.txt (table of contents) and /llms-full/{n}.txt (100 products per file).
- Sales from AI: the visit source is stored in the ft_ai_source cookie, and paid orders from AI visits are reported to FeedTrix (no buyer data).
- FeedTrix can drop the local copies (controller=purge) and change the switches and cache times (controller=settings).
- The "Open FeedTrix panel" button opens the panel home page.
- New configuration page: overview, features and AI chat preview.
- The interface is in English and translated to Polish, German, Spanish, French and Italian.

## 0.1.1

- When the FeedTrix subscription is inactive, /llms.txt is no longer served and the local backup copy is removed.

## 0.1.0

- First release: store connection, /llms.txt, IndexNow key, product webhooks, AI bot statistics, public catalog for FeedTrix.
