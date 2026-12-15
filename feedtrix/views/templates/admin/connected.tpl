{*
 * FeedTrix module page after connecting (like the Shoper app and the Magento module):
 * Overview tab with statistics from FeedTrix and Settings tab with feature switches.
 *
 * @author    FeedTrix
 * @copyright FeedTrix
 * @license   AFL-3.0
 *}
{assign var=s value=$ftx_summary}
<div class="ftx">
<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs><linearGradient id="gOk" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#34d399"/><stop offset="1" stop-color="#2563eb"/></linearGradient></defs></svg>
{if !$ftx_friendly_urls}
  <p class="alert">{l s="Turn on friendly URLs (Shop Parameters → Traffic & SEO) so that /llms.txt and the IndexNow key file work." mod='feedtrix'}</p>
{/if}
<section class="hero">
  <div>
    {if $s && !$s.active}
      <span class="pill pill-off"><span class="dot dot-off"></span>{l s="Subscription inactive" mod='feedtrix'}</span>
    {else}
      <span class="pill"><span class="dot"></span>{l s="Connected to FeedTrix" mod='feedtrix'}</span>
    {/if}
    <h1>{l s="Your store in AI search engines" mod='feedtrix'}</h1>
    <div class="hero-meta">
      <span class="chip">{$ftx_domain|escape:'html':'UTF-8'}</span>
      {if $s}<span class="chip">{l s="Plan" mod='feedtrix'} <b>{$s.plan|escape:'html':'UTF-8'}</b>{if $s.paid_until} · {l s="until %s" sprintf=[$s.paid_until] mod='feedtrix'}{/if}</span>{/if}
      {if $s && $s.last_sync}<span class="chip">{l s="Synced %s" sprintf=[$s.last_sync] mod='feedtrix'}</span>{/if}
    </div>
  </div>
  {if $ftx_panel_url}<a class="btn btn-light" href="{$ftx_panel_url|escape:'html':'UTF-8'}" target="_blank" rel="noopener">{l s="Open FeedTrix panel" mod='feedtrix'} <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M13.5 6H5.25A2.25 2.25 0 0 0 3 8.25v10.5A2.25 2.25 0 0 0 5.25 21h10.5A2.25 2.25 0 0 0 18 18.75V10.5m-10.5 6L21 3m0 0h-5.25M21 3v5.25"/></svg></a>{/if}
</section>

<nav class="tabs">
  <a href="{$ftx_tab_overview|escape:'html':'UTF-8'}" class="tab{if $ftx_tab != 'settings'} tab-on{/if}">{l s="Overview" mod='feedtrix'}</a>
  <a href="{$ftx_tab_settings|escape:'html':'UTF-8'}" class="tab{if $ftx_tab == 'settings'} tab-on{/if}">{l s="Settings" mod='feedtrix'}</a>
</nav>

{if $ftx_tab == 'settings'}
<section class="card card-gap">
  <div class="card-head"><span class="ico g-slate"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M11.42 15.17 17.25 21A2.652 2.652 0 0 0 21 17.25l-5.877-5.877M11.42 15.17l2.496-3.03c.317-.384.74-.626 1.208-.766M11.42 15.17l-4.655 5.653a2.548 2.548 0 1 1-3.586-3.586l6.837-5.63m5.108-.233c.55-.164 1.163-.188 1.743-.14a4.5 4.5 0 0 0 4.486-6.336l-3.276 3.277a3.004 3.004 0 0 1-2.25-2.25l3.276-3.276a4.5 4.5 0 0 0-6.336 4.486c.091 1.076-.071 2.264-.904 2.95l-.102.085m-1.745 1.437L5.909 7.5H4.5L2.25 3.75l1.5-1.5L7.5 4.5v1.409l4.26 4.26m-1.745 1.437 1.745-1.437m6.615 8.206L15.75 15.75M4.867 19.125h.008v.008h-.008v-.008Z"/></svg></span><div><h2>{l s="Settings" mod='feedtrix'}</h2><p class="muted small">{l s="The same settings are available in the FeedTrix panel." mod='feedtrix'}</p></div></div>
  <form method="post" action="{$ftx_tab_settings|escape:'html':'UTF-8'}">
    <ul class="toggles">
      {foreach $ftx_features as $key => $feature}
      <li>
        <label for="ftx-set-{$key|escape:'html':'UTF-8'}">
          <span><b>{$feature.title|escape:'html':'UTF-8'}</b><br><span class="muted small">{$feature.description|escape:'html':'UTF-8'}</span>
            {if $key == 'json_ld'}<br><span class="small warn-text">{l s="This is the main feature of the module. Without it Google and AI will not see the attributes or FAQ of your products." mod='feedtrix'}</span>{/if}</span>
          <input type="checkbox" class="switch" id="ftx-set-{$key|escape:'html':'UTF-8'}" name="{$key|escape:'html':'UTF-8'}" value="1" {if $feature.on}checked{/if}>
        </label>
      </li>
      {/foreach}
    </ul>
    <h3 class="toggles-head">{l s="Product feeds" mod='feedtrix'}</h3>
    <p class="muted small">{l s="Feeds are served by FeedTrix. A feed that is off returns 404 at its address." mod='feedtrix'}</p>
    <ul class="toggles">
      {foreach $ftx_feed_features as $key => $feature}
      <li>
        <label for="ftx-set-{$key|escape:'html':'UTF-8'}">
          <span><b>{$feature.title|escape:'html':'UTF-8'}</b><br><span class="muted small">{$feature.description|escape:'html':'UTF-8'}</span></span>
          <input type="checkbox" class="switch" id="ftx-set-{$key|escape:'html':'UTF-8'}" name="{$key|escape:'html':'UTF-8'}" value="1" {if $feature.on}checked{/if}>
        </label>
      </li>
      {/foreach}
    </ul>
    <button type="submit" name="feedtrixSettings" class="btn">{l s="Save settings" mod='feedtrix'}</button>
  </form>
</section>
{else}

{if !$s}
  <p class="notice">{l s="Statistics from FeedTrix are not available right now. The module keeps working; try again in a moment." mod='feedtrix'}</p>
{/if}
{if isset($ftx_account.verified) && !$ftx_account.verified}
  <p class="notice">✉ {l s="Confirm your email address using the link from FeedTrix, then choose a plan in the panel (first days free)." mod='feedtrix'}</p>
{/if}
{if $s && !$s.active}
  <p class="alert">{l s="Your FeedTrix subscription is inactive: AI files and feeds are not generated. Choose a plan in the FeedTrix panel." mod='feedtrix'}</p>
{/if}

{if $s}
  {if $s.over_limit}
  <section class="card card-warn card-gap" style="display:flex;gap:16px;align-items:center;justify-content:space-between;flex-wrap:wrap">
    <div><h2>{l s="Product limit exceeded" mod='feedtrix'}</h2>
      <p class="muted small" style="margin:0">{l s="Your plan covers up to %s products." sprintf=[$s.limit] mod='feedtrix'}{if $s.skipped > 0} {l s="%s products do not reach AI." sprintf=[$s.skipped_label] mod='feedtrix'}{/if} {l s="Raise the limit in the FeedTrix panel: Plan and billing." mod='feedtrix'}</p></div>
    {if $ftx_panel_url}<a class="btn" href="{$ftx_panel_url|escape:'html':'UTF-8'}" target="_blank" rel="noopener">{l s="Raise the limit in the FeedTrix panel" mod='feedtrix'} <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M13.5 6H5.25A2.25 2.25 0 0 0 3 8.25v10.5A2.25 2.25 0 0 0 5.25 21h10.5A2.25 2.25 0 0 0 18 18.75V10.5m-10.5 6L21 3m0 0h-5.25M21 3v5.25"/></svg></a>{/if}
  </section>
  {/if}

<section class="stats">
  <div class="stat">
    <span class="ico g-blue"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M21 7.5 12 3 3 7.5m18 0-9 4.5m9-4.5v9L12 21m0-9L3 7.5m9 4.5v9M3 7.5v9L12 21"/></svg></span>
    <span class="stat-label">{l s="Products in AI" mod='feedtrix'}</span>
    <span class="stat-value">{$s.total|escape:'html':'UTF-8'}</span>
    <span class="stat-sub">{l s="of %s in your plan" sprintf=[$s.limit] mod='feedtrix'}{if $s.skipped > 0} · <span class="warn">{l s="%s over the limit" sprintf=[$s.skipped_label] mod='feedtrix'}</span>{/if}</span>
    <span class="bar"><i style="width: {$s.bar|intval}%"></i></span>
  </div>
  <div class="stat">
    <span class="ico g-violet"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M8.25 3v1.5M4.5 8.25H3m18 0h-1.5M4.5 12H3m18 0h-1.5m-15 3.75H3m18 0h-1.5M8.25 19.5V21M12 3v1.5m0 15V21m3.75-18v1.5m0 15V21m-9-1.5h10.5a2.25 2.25 0 0 0 2.25-2.25V6.75a2.25 2.25 0 0 0-2.25-2.25H6.75A2.25 2.25 0 0 0 4.5 6.75v10.5a2.25 2.25 0 0 0 2.25 2.25Z"/></svg></span>
    <span class="stat-label">{l s="AI bots and agents · 7 days" mod='feedtrix'}</span>
    <span class="stat-value">{$s.bots_7d|escape:'html':'UTF-8'}</span>
    <span class="stat-sub">{l s='AI agents read the catalog %1$s× · llms.txt fetched %2$s× in 30 days' sprintf=[$s.mcp_reads, $s.llms_fetches] mod='feedtrix'}</span>
  </div>
  <div class="stat">
    <span class="stat-label">{l s="AI shopping readiness" mod='feedtrix'}</span>
    <div class="ring {$s.ring|escape:'html':'UTF-8'}" style="margin-top:8px">
      <svg viewBox="0 0 64 64"><circle class="track" cx="32" cy="32" r="26" fill="none" stroke-width="8"/><circle class="val" cx="32" cy="32" r="26" fill="none" stroke-width="8" stroke-dasharray="{$s.circle|floatval}" stroke-dashoffset="{$s.offset|floatval}"/></svg>
      <div><span class="stat-value">{$s.pct|intval}%</span><span class="stat-sub" style="display:block">{l s='%1$s/%2$s in feeds' sprintf=[$s.exportable, $s.commerce_total] mod='feedtrix'}</span></div>
    </div>
  </div>
  <div class="stat">
    <span class="ico g-green"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 18 9 11.25l4.306 4.306a11.95 11.95 0 0 1 5.814-5.518l2.74-1.22m0 0-5.94-2.281m5.94 2.28-2.28 5.941"/></svg></span>
    <span class="stat-label">{l s="Orders from AI · month" mod='feedtrix'}</span>
    <span class="stat-value">{if $ftx_features.attribution.on}{$s.ai_orders|intval}{else}–{/if}</span>
    <span class="stat-sub">{if !$ftx_features.attribution.on}{l s="Tracking off in Settings" mod='feedtrix'} · {/if}{l s="%s changes submitted to Bing" sprintf=[$s.indexnow] mod='feedtrix'}</span>
  </div>
  <p class="muted small">{l s="Traffic from AI assistants usually starts after a few weeks: AI bots visit the store first, and only later do assistants start recommending products and sending customers." mod='feedtrix'}</p>
</section>

<div class="grid2">
  <section class="card">
    <div class="card-head"><span class="ico g-violet"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M8.25 3v1.5M4.5 8.25H3m18 0h-1.5M4.5 12H3m18 0h-1.5m-15 3.75H3m18 0h-1.5M8.25 19.5V21M12 3v1.5m0 15V21m3.75-18v1.5m0 15V21m-9-1.5h10.5a2.25 2.25 0 0 0 2.25-2.25V6.75a2.25 2.25 0 0 0-2.25-2.25H6.75A2.25 2.25 0 0 0 4.5 6.75v10.5a2.25 2.25 0 0 0 2.25 2.25Z"/></svg></span><div><h2>{l s="Who reads your store" mod='feedtrix'}</h2><p class="muted small">{l s="AI bots in the last 7 days" mod='feedtrix'}</p></div></div>
    {if !$s.by_bot}
      <div class="empty">{l s="AI bots have not visited the store yet." mod='feedtrix'}</div>
    {else}
      <ul class="bots">
        {foreach $s.by_bot as $b}
          <li><span class="bot-name">{$b.bot|escape:'html':'UTF-8'}</span><span class="bot-bar"><i style="width: {$b.width|intval}%"></i></span><span class="bot-n">{$b.hits|intval}</span></li>
        {/foreach}
      </ul>
    {/if}
  </section>
  <section class="card">
    <div class="card-head"><span class="ico g-amber"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M11.42 15.17 17.25 21A2.652 2.652 0 0 0 21 17.25l-5.877-5.877M11.42 15.17l2.496-3.03c.317-.384.74-.626 1.208-.766M11.42 15.17l-4.655 5.653a2.548 2.548 0 1 1-3.586-3.586l6.837-5.63m5.108-.233c.55-.164 1.163-.188 1.743-.14a4.5 4.5 0 0 0 4.486-6.336l-3.276 3.277a3.004 3.004 0 0 1-2.25-2.25l3.276-3.276a4.5 4.5 0 0 0-6.336 4.486c.091 1.076-.071 2.264-.904 2.95l-.102.085m-1.745 1.437L5.909 7.5H4.5L2.25 3.75l1.5-1.5L7.5 4.5v1.409l4.26 4.26m-1.745 1.437 1.745-1.437m6.615 8.206L15.75 15.75M4.867 19.125h.008v.008h-.008v-.008Z"/></svg></span><div><h2>{l s="What to improve in the catalog" mod='feedtrix'}</h2><p class="muted small">{l s="Gaps that lower visibility in ChatGPT and Google" mod='feedtrix'}</p></div></div>
    {if !$s.issues}
      <div class="empty"><span class="ok">✓</span> {l s="Products have complete data for ChatGPT and Google." mod='feedtrix'}</div>
    {else}
      <ul class="issues">
        {foreach $s.issues as $i}<li><span>{$i.issue|escape:'html':'UTF-8'}</span><b>{$i.count|intval}</b></li>{/foreach}
      </ul>
      <p class="muted small" style="margin:12px 0 0">{l s="Product list: FeedTrix panel → AI shopping." mod='feedtrix'}</p>
    {/if}
  </section>
</div>
{/if}

<section class="card card-gap">
  <div class="card-head"><span class="ico g-green"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M16.023 9.348h4.992v-.001M2.985 19.644v-4.992m0 0h4.992m-4.993 0 3.181 3.183a8.25 8.25 0 0 0 13.803-3.7M4.031 9.865a8.25 8.25 0 0 1 13.803-3.7l3.181 3.182m0-4.991v4.99"/></svg></span><div><h2>{l s="Integration status" mod='feedtrix'}</h2><p class="muted small">{l s="Runs in the background, without your involvement" mod='feedtrix'}</p></div></div>
  <div class="checks">
    <div class="check">
      <span class="ico g-blue" style="width:34px;height:34px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M16.023 9.348h4.992v-.001M2.985 19.644v-4.992m0 0h4.992m-4.993 0 3.181 3.183a8.25 8.25 0 0 0 13.803-3.7M4.031 9.865a8.25 8.25 0 0 1 13.803-3.7l3.181 3.182m0-4.991v4.99"/></svg></span>
      <div><b>{l s="Product sync" mod='feedtrix'}</b><span class="state ok">{l s="Active" mod='feedtrix'}</span><small>{l s="Price and stock changes in seconds." mod='feedtrix'}</small></div>
    </div>
    <div class="check">
      <span class="ico g-slate" style="width:34px;height:34px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M19.5 14.25v-2.625a3.375 3.375 0 0 0-3.375-3.375h-1.5A1.125 1.125 0 0 1 13.5 7.125v-1.5a3.375 3.375 0 0 0-3.375-3.375H8.25m0 12.75h7.5m-7.5 3H12M10.5 2.25H5.625c-.621 0-1.125.504-1.125 1.125v17.25c0 .621.504 1.125 1.125 1.125h12.75c.621 0 1.125-.504 1.125-1.125V11.25a9 9 0 0 0-9-9Z"/></svg></span>
      <div><b>{l s="AI files" mod='feedtrix'}</b>{if !$ftx_features.llms_txt.on}<span class="state">{l s="Off in Settings" mod='feedtrix'}</span>{else}<span class="state ok">{l s="Served on your domain" mod='feedtrix'}</span>{/if}
        <small class="files">{foreach ['/llms.txt', '/llms-full.txt'] as $file}<a href="{$ftx_shop_url|escape:'html':'UTF-8'}{$file|escape:'html':'UTF-8'}" target="_blank" rel="noopener">{$file|escape:'html':'UTF-8'} ↗</a>{/foreach}</small></div>
    </div>
    <div class="check">
      <span class="ico g-pink" style="width:34px;height:34px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 3h1.386c.51 0 .955.343 1.087.835l.383 1.437M7.5 14.25a3 3 0 0 0-3 3h15.75m-12.75-3h11.218c1.121-2.3 2.1-4.684 2.924-7.138a60.114 60.114 0 0 0-16.536-1.84M7.5 14.25 5.106 5.272M6 20.25a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Zm12.75 0a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Z"/></svg></span>
      <div><b>{l s="AI shopping" mod='feedtrix'}</b>{if $s && $s.feeds_off}<span class="state">{l s="Off in Settings" mod='feedtrix'}</span>{elseif $s && $s.feeds}<span class="state ok">{l s="Feeds ready" mod='feedtrix'}</span>{else}<span class="state warn">{l s="Preparing" mod='feedtrix'}</span>{/if}<small>{l s="ChatGPT, Google Merchant and Meta." mod='feedtrix'}</small></div>
    </div>
  </div>
</section>

{if $s && $s.feeds}
<section class="card card-gap">
  <div class="card-head"><span class="ico g-pink"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M12.75 19.5v-.75a7.5 7.5 0 0 0-7.5-7.5H4.5m0-6.75h.75c7.87 0 14.25 6.38 14.25 14.25v.75M6 18.75a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Z"/></svg></span><div><h2>{l s="Product feeds for ChatGPT, Google and Meta" mod='feedtrix'}</h2><p class="muted small">{l s="Customers find the product in AI and buy in your store" mod='feedtrix'}</p></div></div>
  {if isset($s.feeds.google)}
  <div class="feed">
    <div class="feed-head"><b>Google Merchant Center</b><span class="tag">XML</span></div>
    <p class="muted small" style="margin:4px 0 8px">{l s="In Google Merchant Center choose Products → Data sources → Add product source → File from a URL, paste this address and set a daily fetch." mod='feedtrix'}</p>
    <div class="copy"><input type="text" readonly value="{$s.feeds.google|escape:'html':'UTF-8'}" onclick="this.select()"><button type="button" class="btn-copy" data-copy="{$s.feeds.google|escape:'html':'UTF-8'}" data-done="{l s="Copied ✓" mod='feedtrix'}">{l s="Copy" mod='feedtrix'}</button></div>
  </div>
  {/if}
  {if isset($s.feeds.acp)}
  <div class="feed">
    <div class="feed-head"><b>ChatGPT</b><span class="tag">JSONL</span></div>
    <p class="muted small" style="margin:4px 0 8px">{l s="In ChatGPT open Business Hub, claim and verify your business profile, then add a hosted feed with this address in the Products section." mod='feedtrix'}</p>
    <div class="copy"><input type="text" readonly value="{$s.feeds.acp|escape:'html':'UTF-8'}" onclick="this.select()"><button type="button" class="btn-copy" data-copy="{$s.feeds.acp|escape:'html':'UTF-8'}" data-done="{l s="Copied ✓" mod='feedtrix'}">{l s="Copy" mod='feedtrix'}</button></div>
  </div>
  {/if}
  {if isset($s.feeds.meta)}
  <div class="feed">
    <div class="feed-head"><b>Meta: Facebook, Instagram, Meta AI</b><span class="tag">XML</span></div>
    <p class="muted small" style="margin:4px 0 8px">{l s="In Meta Commerce Manager choose Catalog → Data sources → Add products → Data feed → Scheduled feed, paste this address and set a daily fetch. The Meta AI shopping assistant (Muse) can recommend products from your Meta catalog." mod='feedtrix'}</p>
    <div class="copy"><input type="text" readonly value="{$s.feeds.meta|escape:'html':'UTF-8'}" onclick="this.select()"><button type="button" class="btn-copy" data-copy="{$s.feeds.meta|escape:'html':'UTF-8'}" data-done="{l s="Copied ✓" mod='feedtrix'}">{l s="Copy" mod='feedtrix'}</button></div>
  </div>
  {/if}
</section>
{/if}

<section class="card card-gap">
  <div class="card-head"><span class="ico g-pink"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M12.75 19.5v-.75a7.5 7.5 0 0 0-7.5-7.5H4.5m0-6.75h.75c7.87 0 14.25 6.38 14.25 14.25v.75M6 18.75a.75.75 0 1 1-1.5 0 .75.75 0 0 1 1.5 0Z"/></svg></span><div><h2>{l s="Store check" mod='feedtrix'}</h2><p class="muted small">{l s="robots.txt, sitemap, structured data and what AI bots see in your store" mod='feedtrix'}</p></div></div>
  <a class="btn" href="{$ftx_audit_url|escape:'html':'UTF-8'}" target="_blank" rel="noopener">{l s="Run the full AI audit" mod='feedtrix'} ↗</a>
</section>
{/if}

<details class="tech">
  <summary>{l s="Technical details" mod='feedtrix'}</summary>
  <dl class="facts">
    <div><dt>{l s="Store" mod='feedtrix'}</dt><dd>{$ftx_shop_url|escape:'html':'UTF-8'}</dd></div>
    {if isset($ftx_account.email) && $ftx_account.email}<div><dt>{l s="FeedTrix account" mod='feedtrix'}</dt><dd>{$ftx_account.email|escape:'html':'UTF-8'}</dd></div>{/if}
    <div><dt>Store Key</dt><dd><code>{$ftx_store_key|escape:'html':'UTF-8'}</code></dd></div>
    <div><dt>{l s="Module version" mod='feedtrix'}</dt><dd>{$ftx_version|escape:'html':'UTF-8'}</dd></div>
  </dl>
  <form method="post" action="{$ftx_action|escape:'html':'UTF-8'}" style="margin-top:12px;display:flex;gap:8px">
    <button type="submit" name="feedtrixRefresh" class="btn btn-ghost">{l s="Refresh statistics" mod='feedtrix'}</button>
  </form>
  {if !$ftx_bundled}
  <form method="post" action="{$ftx_action|escape:'html':'UTF-8'}" style="margin-top:8px" onsubmit="return confirm(this.dataset.confirm)" data-confirm="{l s="Disconnect your store from FeedTrix?" mod='feedtrix'}">
    <button type="submit" name="feedtrixDisconnect" class="btn btn-ghost">{l s="Disconnect" mod='feedtrix'}</button>
  </form>
  {/if}
</details>
</div>
<script>
  document.querySelectorAll('.ftx [data-copy]').forEach(function (b) {
    var label = b.textContent;
    b.addEventListener('click', function () {
      var done = function () { b.textContent = b.dataset.done; setTimeout(function () { b.textContent = label; }, 1800); };
      if (navigator.clipboard) { navigator.clipboard.writeText(b.dataset.copy).then(done, function () { b.previousElementSibling.select(); document.execCommand('copy'); done(); }); }
      else { b.previousElementSibling.select(); document.execCommand('copy'); done(); }
    });
  });
</script>
