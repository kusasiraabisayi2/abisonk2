#!/usr/bin/env bash
# Applies Duka's display name and Android permissions to the generated
# platform folders. Idempotent — safe to run repeatedly.
set -euo pipefail

cd "$(dirname "$0")/.."

# ---- Android -----------------------------------------------------------
manifest=android/app/src/main/AndroidManifest.xml
if [ -f "$manifest" ]; then
  sed -i 's/android:label="duka"/android:label="Duka"/' "$manifest"
  if ! grep -q 'android.permission.INTERNET' "$manifest"; then
    sed -i '0,/<application/s//    <uses-permission android:name="android.permission.INTERNET" \/>\n\n    <application/' "$manifest"
  fi
fi

# ---- iOS / macOS -------------------------------------------------------
if [ -f ios/Runner/Info.plist ]; then
  sed -i 's#<string>duka</string>#<string>Duka</string>#g' ios/Runner/Info.plist
fi
if [ -f macos/Runner/Configs/AppInfo.xcconfig ]; then
  sed -i 's/^PRODUCT_NAME = duka$/PRODUCT_NAME = Duka/' macos/Runner/Configs/AppInfo.xcconfig
fi

# ---- Web ---------------------------------------------------------------
if [ -f web/manifest.json ]; then
  sed -i 's/"name": "duka"/"name": "Duka"/; s/"short_name": "duka"/"short_name": "Duka"/' web/manifest.json
fi
if [ -f web/index.html ]; then
  sed -i 's#<title>duka</title>#<title>Duka</title>#; s/content="duka"/content="Duka"/' web/index.html
fi

# ---- Linux / Windows ---------------------------------------------------
if [ -f linux/runner/my_application.cc ]; then
  sed -i 's/gtk_header_bar_set_title(header_bar, "duka")/gtk_header_bar_set_title(header_bar, "Duka")/; s/gtk_window_set_title(window, "duka")/gtk_window_set_title(window, "Duka")/' linux/runner/my_application.cc
fi
if [ -f windows/runner/main.cpp ]; then
  sed -i 's/window.Create(L"duka"/window.Create(L"Duka"/' windows/runner/main.cpp
fi
if [ -f windows/runner/Runner.rc ]; then
  sed -i 's/"duka"/"Duka"/g' windows/runner/Runner.rc
fi

echo "Platform folders customised."
