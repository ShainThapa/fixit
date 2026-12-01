#!/usr/bin/env bash
# Uploads the product illustrations to the product-images bucket as
# seed/<slug>.png (overwriting). Usage:
#   supabase/product-images/upload.sh <supabase-url> <service-role-key>
# Local: values from `supabase status`; hosted: project URL and the
# service_role key (keep it out of the repo and your shell history).
set -euo pipefail
url="${1:?supabase url}"
key="${2:?service role key}"
cd "$(dirname "$0")"
for f in *.png; do
  code=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$url/storage/v1/object/product-images/seed/$f" \
    -H "apikey: $key" -H "Authorization: Bearer $key" -H "Content-Type: image/png" -H "x-upsert: true" \
    --data-binary "@$f")
  echo "$code $f"
done
