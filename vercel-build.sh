#!/bin/bash
set -e

flutter/bin/flutter build web --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY" \
  --dart-define=SUPABASE_APK_BUCKET="$SUPABASE_APK_BUCKET" \
  --dart-define=SUPABASE_USE_SIGNED_URL="$SUPABASE_USE_SIGNED_URL"