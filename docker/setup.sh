#!/bin/sh
# Run by the `setup` service in docker-compose.yml. Idempotent.
set -eu

cd /var/www/html

echo "Waiting for WordPress files..."
i=0
until [ -f wp-config.php ]; do
  i=$((i + 1)); [ "$i" -gt 60 ] && { echo "wp-config.php not found" >&2; exit 1; }
  sleep 2
done

echo "Waiting for the database..."
i=0
until wp db check >/dev/null 2>&1; do
  i=$((i + 1)); [ "$i" -gt 60 ] && { echo "database not reachable" >&2; exit 1; }
  sleep 2
done

if ! wp core is-installed; then
  wp core install \
    --url="$WP_URL" \
    --title="TRANZZO plugin dev" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --skip-email
fi

# Keep the site URL in sync with .env (e.g. after switching to a tunnel URL).
wp option update home "$WP_URL"
wp option update siteurl "$WP_URL"
wp rewrite structure '/%postname%/' --hard

# wordpress.org may reject downloads whose User-Agent carries a localhost site URL ("WordPress/x; http://localhost:8080"),
# so install with a User-Agent without the URL.
wp plugin is-installed woocommerce || wp plugin install woocommerce \
  --exec='WP_CLI::add_wp_hook("http_request_args", function ($args) { $args["user-agent"] = "WordPress/" . $GLOBALS["wp_version"]; return $args; });'
wp plugin activate woocommerce
wp plugin activate tranzzo_gateway

wp option update woocommerce_currency "$WC_CURRENCY"
wp option update woocommerce_default_country "UA"
# Newer WooCommerce versions start the store in "coming soon" mode, hiding it from guests.
wp option update woocommerce_coming_soon "no"
wp wc tool run install_pages --user="$WP_ADMIN_USER" >/dev/null 2>&1 || true

# Test product: 350 per unit; buy several (optionally with a coupon) to check products[].amount.
if [ -z "$(wp post list --post_type=product --name=test-ticket --field=ID)" ]; then
  wp wc product create \
    --user="$WP_ADMIN_USER" \
    --name="Test ticket" \
    --slug="test-ticket" \
    --type=simple \
    --regular_price=350
fi

echo "Done: $WP_URL (admin: $WP_URL/wp-admin)"
echo "Configure the gateway: WooCommerce -> Settings -> Payments -> TRANZZO"
