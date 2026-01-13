#!/bin/bash

# Script to prepare FlutterApp for FlutLab upload
# This creates a clean ZIP file excluding build artifacts

echo "🚀 Preparing FlutterApp for FlutLab upload..."

# Navigate to FlutterApp directory
cd "$(dirname "$0")"

# Create ZIP file excluding unnecessary files
echo "📦 Creating ZIP file..."

zip -r eve_cfo_app.zip . \
  -x "*.git*" \
  -x "*.dart_tool*" \
  -x "build/*" \
  -x ".flutter-plugins*" \
  -x ".flutter-plugins-dependencies*" \
  -x ".packages*" \
  -x ".pub-cache*" \
  -x "*.zip" \
  -x "*.log" \
  -x ".DS_Store"

# Check if ZIP was created successfully
if [ -f "eve_cfo_app.zip" ]; then
    SIZE=$(du -h eve_cfo_app.zip | cut -f1)
    echo "✅ ZIP file created successfully!"
    echo "📁 File: eve_cfo_app.zip"
    echo "📊 Size: $SIZE"
    echo ""
    echo "📤 Next steps:"
    echo "1. Go to https://flutlab.io"
    echo "2. Sign up/Login"
    echo "3. Click 'New Project' → 'Upload ZIP'"
    echo "4. Upload eve_cfo_app.zip"
    echo "5. Click 'Get Dependencies'"
    echo ""
else
    echo "❌ Failed to create ZIP file"
    exit 1
fi
