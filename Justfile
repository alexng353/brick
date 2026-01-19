# Brick iOS App - Development Recipes
# Usage: just <recipe>

# Load .env.local if it exists
set dotenv-load := true
set dotenv-filename := ".env.local"

# Default recipe - show available commands
default:
    @just --list

# Configuration
# Device ID is read from BRICK_DEVICE_ID environment variable
# Setup: Run `just setup-device` to configure
device_id := env_var_or_default("BRICK_DEVICE_ID", "")
bundle_id := "dev.alexng.brick"
project := "Brick.xcodeproj"
scheme := "Brick"
derived_data := "~/Library/Developer/Xcode/DerivedData/Brick-fwipefevxbdlagdbtqtkbrhanwox"

# ─────────────────────────────────────────────────────────────
# Project Setup
# ─────────────────────────────────────────────────────────────

# Generate Xcode project from project.yml
generate:
    xcodegen generate
    @echo "✅ Xcode project generated"

# Open project in Xcode
open:
    open {{project}}

# Clean build artifacts
clean:
    xcodebuild -project {{project}} -scheme {{scheme}} clean
    rm -rf ~/Library/Developer/Xcode/DerivedData/Brick-*
    @echo "✅ Build artifacts cleaned"

# ─────────────────────────────────────────────────────────────
# Building
# ─────────────────────────────────────────────────────────────

# Check device ID is set
_check-device:
    #!/usr/bin/env bash
    if [ -z "{{device_id}}" ]; then
        echo "❌ BRICK_DEVICE_ID not set!"
        echo "   Run: just devices"
        echo "   Then: export BRICK_DEVICE_ID=\"your-device-id\""
        exit 1
    fi

# Build for connected device
build: _check-device
    xcodebuild -project {{project}} \
        -scheme {{scheme}} \
        -destination 'id={{device_id}}' \
        -allowProvisioningUpdates \
        build
    @echo "✅ Build succeeded"

# Build for simulator
build-sim:
    xcodebuild -project {{project}} \
        -scheme {{scheme}} \
        -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
        build
    @echo "✅ Simulator build succeeded"

# Build release configuration
build-release:
    xcodebuild -project {{project}} \
        -scheme {{scheme}} \
        -destination 'id={{device_id}}' \
        -configuration Release \
        -allowProvisioningUpdates \
        build
    @echo "✅ Release build succeeded"

# ─────────────────────────────────────────────────────────────
# Device Management
# ─────────────────────────────────────────────────────────────

# List connected devices
devices:
    xcrun devicectl list devices

# Install app to device
install:
    xcrun devicectl device install app \
        --device {{device_id}} \
        {{derived_data}}/Build/Products/Debug-iphoneos/Brick.app
    @echo "✅ App installed"

# Launch app on device
launch:
    xcrun devicectl device process launch \
        --device {{device_id}} \
        {{bundle_id}}
    @echo "✅ App launched"

# Build, install, and launch in one command
run: build install launch

# Uninstall app from device
uninstall:
    xcrun devicectl device uninstall app \
        --device {{device_id}} \
        {{bundle_id}}
    @echo "✅ App uninstalled"

# ─────────────────────────────────────────────────────────────
# Development Helpers
# ─────────────────────────────────────────────────────────────

# Watch for changes and rebuild (requires fswatch)
watch:
    @echo "Watching for changes... (Ctrl+C to stop)"
    fswatch -o Brick/ | xargs -n1 -I{} just build

# Show build logs
logs:
    cat {{derived_data}}/Logs/Build/*.xcactivitylog 2>/dev/null | gunzip | tail -100

# Open DerivedData folder
derived:
    open {{derived_data}}

# ─────────────────────────────────────────────────────────────
# Code Quality
# ─────────────────────────────────────────────────────────────

# Format Swift code (requires swift-format)
format:
    swift-format --in-place --recursive Brick/
    @echo "✅ Code formatted"

# Lint Swift code (requires SwiftLint)
lint:
    swiftlint Brick/

# ─────────────────────────────────────────────────────────────
# Xcode Utilities
# ─────────────────────────────────────────────────────────────

# Show Xcode version
xcode-version:
    xcodebuild -version

# Kill Xcode (useful when it hangs)
kill-xcode:
    killall Xcode || true
    @echo "✅ Xcode killed"

# Reset Xcode derived data (nuclear option)
reset-derived:
    rm -rf ~/Library/Developer/Xcode/DerivedData/*
    @echo "✅ All DerivedData cleared"

# ─────────────────────────────────────────────────────────────
# Assets
# ─────────────────────────────────────────────────────────────

# Generate app icon (phone + brick emojis)
icon:
    swift scripts/generate_icon.swift
    @echo "✅ App icon generated"

# ─────────────────────────────────────────────────────────────
# Help
# ─────────────────────────────────────────────────────────────

# Interactive setup for device ID
setup-device:
    #!/usr/bin/env bash
    echo "📱 Connected devices:"
    xcrun devicectl list devices 2>/dev/null | grep -E "identifier|name:" | head -10
    echo ""
    read -p "Enter your device ID: " device_id
    echo "BRICK_DEVICE_ID=$device_id" > .env.local
    echo "✅ Saved to .env.local"

# Show device ID instructions
help-device:
    @echo "To configure your device:"
    @echo "  1. Connect your iPhone"
    @echo "  2. Run: just setup-device"
    @echo "  3. Enter your device ID when prompted"
    @echo ""
    @echo "Or manually create .env.local with:"
    @echo "  BRICK_DEVICE_ID=your-device-id"

