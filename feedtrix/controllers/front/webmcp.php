<?php
/**
 * WebMCP tools (views/js/webmcp.js): catalog and cart of the customer's own session as JSON.
 * Read actions are public; cart changes require the shop token (prestashop.static_token) against CSRF.
 * The agent never pays: there is no order action, the customer confirms the order at checkout.
 *
 * @author    FeedTrix
 * @copyright FeedTrix
 * @license   AFL-3.0
 */
if (!defined('_PS_VERSION_')) {
    exit;
}

class FeedtrixWebmcpModuleFrontController extends ModuleFrontController
{
    public $ajax = true;

    public function initContent()
    {
        ini_set('serialize_precision', '-1'); // 79.2, not 79.200000000000003
        if (!FeedTrixSettings::webMcpEnabled()) {
            FeedTrixResponse::json(404, ['error' => 'WebMCP is turned off.']);
        }
        $action = (string) Tools::getValue('action');
        $write = in_array($action, ['add', 'update', 'coupon'], true);
        if ($write && (!Tools::isSubmit('token') || Tools::getValue('token') !== Tools::getToken(false))) {
            FeedTrixResponse::json(403, ['error' => 'Invalid token. Reload the page.']);
        }
        try {
            switch ($action) {
                case 'search':
                    $data = $this->search();
                    break;
                case 'product':
                    $data = $this->product((int) Tools::getValue('id'), true);
                    break;
                case 'categories':
                    $data = $this->categories();
                    break;
                case 'cart':
                    $data = $this->cart();
                    break;
                case 'add':
                    $data = $this->add();
                    break;
                case 'update':
                    $data = $this->update();
                    break;
                case 'coupon':
                    $data = $this->coupon();
                    break;
                default:
                    FeedTrixResponse::json(400, ['error' => 'Unknown action.']);

                    return;
            }
        } catch (Exception $e) {
            FeedTrixResponse::json(422, ['error' => $e->getMessage()]);

            return;
        }
        FeedTrixResponse::json(200, $data);
    }

    private function lang()
    {
        return (int) $this->context->language->id;
    }

    private function search()
    {
        $limit = max(1, min(20, (int) Tools::getValue('limit', 5)));
        $query = trim((string) Tools::getValue('q'));
        $min = Tools::getValue('min_price');
        $max = Tools::getValue('max_price');
        $inStock = '0' !== (string) Tools::getValue('in_stock_only', '1');
        $idCategory = (int) Tools::getValue('category_id');
        if ('' !== $query) {
            $found = Search::find($this->lang(), $query, 1, 100, 'position', 'desc', false, true, $this->context);
            $ids = array_map(function ($row) { return (int) $row['id_product']; }, isset($found['result']) ? $found['result'] : []);
        } elseif ($idCategory > 0) {
            $rows = (new Category($idCategory, $this->lang()))->getProducts($this->lang(), 1, 100);
            $ids = array_map(function ($row) { return (int) $row['id_product']; }, $rows ?: []);
        } else {
            $ids = array_map('intval', array_column(Db::getInstance()->executeS('SELECT p.id_product FROM ' . _DB_PREFIX_ . 'product_shop p WHERE p.active = 1 AND p.visibility IN ("both", "search") AND p.id_shop = ' . (int) $this->context->shop->id . ' ORDER BY p.date_upd DESC LIMIT 100') ?: [], 'id_product'));
        }
        $out = [];
        foreach ($ids as $id) {
            $p = $this->product($id, false);
            if (null === $p || ($inStock && !$p['in_stock']) || ('' !== (string) $min && $p['price'] < (float) $min) || ('' !== (string) $max && $p['price'] > (float) $max)) {
                continue;
            }
            if ($idCategory > 0 && '' !== $query && !in_array($idCategory, Product::getProductCategories($id), true)) {
                continue;
            }
            $out[] = $p;
        }
        $order = (string) Tools::getValue('order_by');
        if ('price' === $order || 'name' === $order) {
            $dir = 'desc' === Tools::getValue('order') ? -1 : 1;
            usort($out, function ($a, $b) use ($order, $dir) { return $dir * ($a[$order] < $b[$order] ? -1 : ($a[$order] > $b[$order] ? 1 : 0)); });
        }

        return ['total' => count($out), 'products' => array_slice($out, 0, $limit)];
    }

    /** @return array<string, mixed>|null */
    private function product($id, $full)
    {
        $p = new Product((int) $id, true, $this->lang(), (int) $this->context->shop->id);
        if (!Validate::isLoadedObject($p) || !$p->active) {
            if ($full) {
                throw new Exception('Product not found: ' . (int) $id);
            }

            return null;
        }
        $link = $this->context->link;
        $cover = Product::getCover($p->id);
        $out = [
            'id' => (int) $p->id,
            'name' => $p->name,
            'url' => $link->getProductLink($p),
            'price' => round((float) Product::getPriceStatic($p->id, true), 2),
            'regular_price' => round((float) Product::getPriceStatic($p->id, true, null, 6, null, false, false), 2),
            'currency' => $this->context->currency->iso_code,
            'in_stock' => Product::getQuantity($p->id) > 0 || Product::isAvailableWhenOutOfStock($p->out_of_stock),
            'has_variants' => (bool) $p->hasAttributes(),
            'image' => $cover ? $link->getImageLink($p->link_rewrite, (int) $cover['id_image'], ImageType::getFormattedName('home')) : null,
            'summary' => Tools::substr(trim(strip_tags((string) $p->description_short)), 0, 160),
        ];
        if ($full) {
            $out['description'] = Tools::substr(trim(preg_replace('/\s+/', ' ', strip_tags((string) $p->description))), 0, 3000);
            $out['reference'] = $p->reference;
            $out['variants'] = [];
            foreach ($p->getAttributeCombinations($this->lang()) ?: [] as $row) {
                $idPa = (int) $row['id_product_attribute'];
                if (!isset($out['variants'][$idPa])) {
                    $out['variants'][$idPa] = [
                        'variant_id' => $idPa,
                        'in_stock' => Product::getQuantity($p->id, $idPa) > 0 || Product::isAvailableWhenOutOfStock($p->out_of_stock),
                        'price' => round((float) Product::getPriceStatic($p->id, true, $idPa), 2),
                        'attributes' => [],
                    ];
                }
                $out['variants'][$idPa]['attributes'][$row['group_name']] = $row['attribute_name'];
            }
            $out['variants'] = array_values($out['variants']);
            $out['features'] = [];
            foreach ($p->getFrontFeatures($this->lang()) ?: [] as $f) {
                $out['features'][$f['name']] = $f['value'];
            }
        }

        return $out;
    }

    private function categories()
    {
        $out = [];
        $root = (int) $this->context->shop->getCategory();
        foreach (Category::getNestedCategories($root, $this->lang(), true) ?: [] as $c) {
            $this->walk($c, null, $out);
        }

        return ['categories' => $out];
    }

    private function walk(array $c, $parent, array &$out)
    {
        $n = (int) Db::getInstance()->getValue('SELECT COUNT(*) FROM ' . _DB_PREFIX_ . 'category_product cp JOIN ' . _DB_PREFIX_ . 'product_shop ps ON ps.id_product = cp.id_product AND ps.active = 1 AND ps.id_shop = ' . (int) $this->context->shop->id . ' WHERE cp.id_category = ' . (int) $c['id_category']);
        if ($n > 0 && (int) $c['id_category'] !== (int) $this->context->shop->getCategory()) {
            $out[] = ['id' => (int) $c['id_category'], 'name' => $c['name'], 'parent' => $parent, 'products' => $n, 'url' => $this->context->link->getCategoryLink((int) $c['id_category'])];
        }
        foreach (isset($c['children']) ? $c['children'] : [] as $child) {
            $this->walk($child, (int) $c['id_category'], $out);
        }
    }

    private function ensureCart()
    {
        $cart = $this->context->cart;
        if (!Validate::isLoadedObject($cart)) {
            $cart = new Cart();
            $cart->id_lang = $this->lang();
            $cart->id_currency = (int) $this->context->currency->id;
            $cart->id_shop = (int) $this->context->shop->id;
            $cart->id_shop_group = (int) $this->context->shop->id_shop_group;
            $cart->id_customer = (int) $this->context->customer->id;
            $cart->id_guest = (int) $this->context->cookie->id_guest;
            $cart->add();
            $this->context->cart = $cart;
            $this->context->cookie->id_cart = (int) $cart->id;
            $this->context->cookie->write();
        }

        return $cart;
    }

    private function cart()
    {
        $cart = $this->context->cart;
        $items = [];
        if (Validate::isLoadedObject($cart)) {
            foreach ($cart->getProducts() as $p) {
                $items[] = [
                    'item_id' => (int) $p['id_product'] . '-' . (int) $p['id_product_attribute'],
                    'id' => (int) $p['id_product'],
                    'variant_id' => (int) $p['id_product_attribute'],
                    'name' => $p['name'],
                    'variant' => isset($p['attributes']) ? $p['attributes'] : null,
                    'quantity' => (int) $p['cart_quantity'],
                    'total' => round((float) $p['total_wt'], 2),
                ];
            }
        }
        $link = $this->context->link;

        return [
            'items' => $items,
            'items_count' => array_sum(array_column($items, 'quantity')),
            'coupons' => Validate::isLoadedObject($cart) ? array_column($cart->getCartRules(), 'code') : [],
            'total' => Validate::isLoadedObject($cart) ? round((float) $cart->getOrderTotal(true), 2) : 0,
            'currency' => $this->context->currency->iso_code,
            'cart_url' => $link->getPageLink('cart', null, null, ['action' => 'show']),
            'checkout_url' => $link->getPageLink('order'),
        ];
    }

    private function add()
    {
        $id = (int) Tools::getValue('id');
        $idPa = (int) Tools::getValue('variant_id');
        $qty = max(1, (int) Tools::getValue('quantity', 1));
        $p = new Product($id, false, $this->lang());
        if (!Validate::isLoadedObject($p) || !$p->active || !$p->available_for_order) {
            throw new Exception('This product cannot be ordered.');
        }
        if ($p->hasAttributes()) {
            if ($idPa <= 0) {
                throw new Exception('This product has variants: pass variant_id from get_product.');
            }
            if ((int) Db::getInstance()->getValue('SELECT id_product FROM ' . _DB_PREFIX_ . 'product_attribute WHERE id_product_attribute = ' . $idPa) !== $id) {
                throw new Exception('Unknown variant_id for this product.');
            }
        } else {
            $idPa = 0;
        }
        $result = $this->ensureCart()->updateQty($qty, $id, $idPa ?: null);
        if (true !== $result && 1 !== $result) {
            throw new Exception(-1 === $result ? 'Below the minimum quantity.' : 'Not enough stock.');
        }
        $this->mark();

        return $this->cart();
    }

    private function update()
    {
        list($id, $idPa) = array_map('intval', explode('-', (string) Tools::getValue('item_id') . '-0'));
        $qty = max(0, (int) Tools::getValue('quantity'));
        $cart = $this->ensureCart();
        $current = 0;
        foreach ($cart->getProducts() as $p) {
            if ((int) $p['id_product'] === $id && (int) $p['id_product_attribute'] === $idPa) {
                $current = (int) $p['cart_quantity'];
            }
        }
        if (0 === $current) {
            throw new Exception('Item not in the cart. Use item_id from get_cart.');
        }
        if (0 === $qty) {
            $cart->deleteProduct($id, $idPa);
        } elseif ($qty !== $current) {
            $result = $cart->updateQty(abs($qty - $current), $id, $idPa ?: null, false, $qty > $current ? 'up' : 'down');
            if (true !== $result && 1 !== $result) {
                throw new Exception('Not enough stock.');
            }
        }
        $this->mark();

        return $this->cart();
    }

    private function coupon()
    {
        $code = trim((string) Tools::getValue('code'));
        $id = (int) CartRule::getIdByCode($code);
        if (!$id) {
            throw new Exception('This discount code does not exist.');
        }
        $cart = $this->ensureCart();
        $this->context->cart = $cart;
        $rule = new CartRule($id, $this->lang());
        $error = $rule->checkValidity($this->context, false, true);
        if ($error) {
            throw new Exception(is_string($error) ? $error : 'This discount code cannot be used.');
        }
        $cart->addCartRule($id);
        $this->mark();

        return $this->cart();
    }

    /** Cart changed by an agent: the visit counts as a sale from AI (webmcp medium), unless already marked. */
    private function mark()
    {
        if (FeedTrixSettings::attributionEnabled() && !isset($_COOKIE[FeedTrixAttribution::COOKIE])) {
            $value = json_encode(['source' => 'feedtrix', 'medium' => 'webmcp', 'landing_page' => Tools::substr((string) parse_url((string) Tools::getValue('page', '/'), PHP_URL_PATH), 0, 200), 'timestamp' => time()]);
            setcookie(FeedTrixAttribution::COOKIE, $value, time() + 30 * 86400, '/', '', Tools::usingSecureMode(), false);
        }
    }
}
