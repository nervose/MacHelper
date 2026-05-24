#!/bin/bash

# --- Configuration ---
PROJECT_NAME="MacHelper"
SCHEME_NAME="MacHelper"
CONFIGURATION="Release"
BUILD_DIR="./Build"
ZIP_NAME="${PROJECT_NAME}_v1.0.zip"

echo "🚀 Starting build (Universal Binary)..."

# 1. Clean previous output
rm -rf "$BUILD_DIR"
rm -f "$ZIP_NAME"

# 2. Build project (arm64 + x86_64)
echo "🏗️  Building universal binary..."
xcodebuild build \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "${SCHEME_NAME}" \
    -configuration "${CONFIGURATION}" \
    -derivedDataPath "${BUILD_DIR}/DerivedData" \
    SYMROOT="$BUILD_DIR" \
    ARCHS="arm64 x86_64" \
    ONLY_ACTIVE_ARCH=NO \
    -quiet

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

# 3. Locate the produced .app
APP_PATH="${BUILD_DIR}/Release/${PROJECT_NAME}.app"

if [ ! -d "$APP_PATH" ]; then
    echo "❌ Build artifact not found: $APP_PATH"
    exit 1
fi

# Verify architecture (optional, for debugging)
# lipo -info "$APP_PATH/Contents/MacOS/${PROJECT_NAME}"

# 4. Strip extended attributes
echo "🛡️  Cleaning extended attributes..."
xattr -cr "$APP_PATH"

# 5. Package into .zip
echo "🤐 Packaging into ZIP..."
cd "${BUILD_DIR}/Release"
zip -r "../../${ZIP_NAME}" "${PROJECT_NAME}.app" > /dev/null
cd ../..

# 6. Clean temporary directory
echo "🧹 Cleaning temporary build files..."
rm -rf "$BUILD_DIR"

echo "✅ Build succeeded! Universal package: ${ZIP_NAME}"
