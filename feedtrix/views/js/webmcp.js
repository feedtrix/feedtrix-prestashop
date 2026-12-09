/**
 * FeedTrix WebMCP: store tools for AI agents in the browser (document.modelContext).
 * Calls the module controller (module/feedtrix/webmcp) in the customer's own session. Without WebMCP support it does nothing.
 * The agent never pays: go_to_checkout only opens the checkout page, the customer confirms the order.
 */
(function () {
    'use strict';
    var mc = document.modelContext || navigator.modelContext;
    var cfg = window.feedtrixWebMcp;
    if (!mc || !cfg || typeof mc.registerTool !== 'function') {
        return;
    }

    function api(action, params, write) {
        var q = new URLSearchParams(params || {});
        q.set('action', action);
        var url = cfg.api + (cfg.api.indexOf('?') === -1 ? '?' : '&');
        var opts = { credentials: 'same-origin', headers: { Accept: 'application/json' } };
        if (write) {
            q.set('token', (window.prestashop && window.prestashop.static_token) || cfg.token);
            q.set('page', location.pathname);
            opts.method = 'POST';
            opts.body = q;
        } else {
            url += q.toString();
        }
        return fetch(write ? cfg.api : url, opts).then(function (r) {
            return r.json().then(function (data) {
                if (!r.ok || data.error) {
                    throw new Error(data.error || 'HTTP ' + r.status);
                }
                return data;
            });
        });
    }

    // cart changed by the agent: refresh the theme's cart block (classic theme and children)
    function changed(data) {
        try {
            if (window.prestashop && typeof window.prestashop.emit === 'function') {
                window.prestashop.emit('updateCart', { reason: { linkAction: 'add-to-cart' }, resp: {} });
            }
        } catch (e) { /* ignore */ }
        return data;
    }

    function tool(name, description, schema, run, readOnly) {
        return {
            name: name,
            description: description,
            inputSchema: schema,
            annotations: { readOnlyHint: !!readOnly },
            execute: function (args) {
                return Promise.resolve()
                    .then(function () { return run(args || {}); })
                    .then(JSON.stringify, function (e) { return JSON.stringify({ error: String(e && e.message ? e.message : e) }); });
            }
        };
    }

    var store = cfg.store ? ' in the store "' + cfg.store + '"' : '';
    var tools = [
        tool('search_products', 'Search products' + store + ' by keywords, category and price range (in ' + cfg.currency + '). Returns name, price, stock and product URL.', {
            type: 'object',
            properties: {
                query: { type: 'string', description: 'Keywords, e.g. "cotton t-shirt"' },
                category_id: { type: 'integer', description: 'Category id from get_categories' },
                min_price: { type: 'number' },
                max_price: { type: 'number' },
                in_stock_only: { type: 'boolean', default: true },
                order_by: { type: 'string', enum: ['relevance', 'price', 'name'] },
                order: { type: 'string', enum: ['asc', 'desc'] },
                limit: { type: 'integer', minimum: 1, maximum: 20, default: 5 }
            }
        }, function (a) {
            var p = { q: a.query || '', limit: String(a.limit || 5), in_stock_only: a.in_stock_only === false ? '0' : '1' };
            if (a.category_id) { p.category_id = String(a.category_id); }
            if (a.min_price !== undefined) { p.min_price = String(a.min_price); }
            if (a.max_price !== undefined) { p.max_price = String(a.max_price); }
            if (a.order_by) { p.order_by = a.order_by; p.order = a.order || 'asc'; }
            return api('search', p);
        }, true),

        tool('get_product', 'Full details of one product: description, features and variants (size, colour) with their variant_id, price and stock.', {
            type: 'object',
            properties: { id: { type: 'integer', description: 'Product id from search_products' } },
            required: ['id']
        }, function (a) {
            return api('product', { id: String(a.id) });
        }, true),

        tool('get_categories', 'Product categories' + store + ' with the number of products in each. Use a category id in search_products.', {
            type: 'object', properties: {}
        }, function () {
            return api('categories');
        }, true),

        tool('compare_products', 'Compare 2 to 4 products side by side: price, stock, features and variants. Use product ids from search_products.', {
            type: 'object',
            properties: { ids: { type: 'array', items: { type: 'integer' }, minItems: 2, maxItems: 4 } },
            required: ['ids']
        }, function (a) {
            var ids = (a.ids || []).slice(0, 4);
            if (ids.length < 2) {
                throw new Error('Pass 2 to 4 product ids.');
            }
            return Promise.all(ids.map(function (id) { return api('product', { id: String(id) }); })).then(function (list) {
                return {
                    products: list.map(function (p) {
                        return { id: p.id, name: p.name, url: p.url, price: p.price, currency: p.currency, in_stock: p.in_stock, features: p.features, variants: p.variants.length };
                    })
                };
            });
        }, true),

        tool('add_to_cart', 'Add a product to the customer\'s cart. For a product with variants pass variant_id from get_product.', {
            type: 'object',
            properties: {
                id: { type: 'integer', description: 'Product id' },
                variant_id: { type: 'integer', description: 'Variant id (required for products with variants)' },
                quantity: { type: 'integer', minimum: 1, default: 1 }
            },
            required: ['id']
        }, function (a) {
            return api('add', { id: String(a.id), variant_id: String(a.variant_id || 0), quantity: String(a.quantity || 1) }, true).then(changed);
        }),

        tool('get_cart', 'Current cart: items (with item_id), total and discount codes.', { type: 'object', properties: {} }, function () {
            return api('cart');
        }, true),

        tool('update_cart_item', 'Change the quantity of a cart item (0 removes it). Use item_id from get_cart.', {
            type: 'object',
            properties: { item_id: { type: 'string' }, quantity: { type: 'integer', minimum: 0 } },
            required: ['item_id', 'quantity']
        }, function (a) {
            return api('update', { item_id: String(a.item_id), quantity: String(a.quantity) }, true).then(changed);
        }),

        tool('apply_coupon', 'Apply a discount code to the cart.', {
            type: 'object', properties: { code: { type: 'string' } }, required: ['code']
        }, function (a) {
            return api('coupon', { code: a.code }, true).then(changed);
        }),

        tool('store_policies', 'Store information pages (terms, contact) to read.', { type: 'object', properties: {} }, function () {
            return { store: cfg.store, currency: cfg.currency, pages: cfg.pages };
        }, true),

        tool('go_to_checkout', 'Open the checkout page so the customer can review the order and pay. The agent never places or pays for the order.', { type: 'object', properties: {} }, function () {
            setTimeout(function () { location.href = cfg.checkout; }, 50);
            return { checkout_url: cfg.checkout, note: 'The customer confirms and pays on the checkout page.' };
        })
    ];

    tools.forEach(function (t) {
        try {
            Promise.resolve(mc.registerTool(t)).catch(function () {});
        } catch (e) { /* name taken or API changed */ }
    });
})();
