# Publishing ColorPicker to the Mac App Store

## Technical Requirements

### 1. App Sandbox
App Store apps must be sandboxed. Add an entitlements file:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
</dict>
</plist>
```

`NSColorSampler` is an Apple API that manages screen access itself, so it should work under sandbox — but test thoroughly.

### 2. Signing Certificate
App Store requires a different certificate than Developer ID:
- **"Apple Distribution"** or **"3rd Party Mac Developer Application"**
- Create at https://developer.apple.com/account/resources/certificates/add
- Also need a **"Mac Installer Distribution"** cert for packaging

### 3. Convert to Xcode Project
The current SPM executable uses an `NSApp.setActivationPolicy(.regular)` workaround that isn't ideal for App Store. Consider converting to a proper Xcode project:
- File → New → Project → macOS → App
- Copy the Swift source files in
- This gives you proper app lifecycle, entitlements editor, and asset catalog for the icon

### 4. Provisioning Profile
- Create a Mac App Store provisioning profile at https://developer.apple.com/account/resources/profiles/add
- Select "Mac App Store" distribution
- Link it to your bundle ID (`com.patrick.colorpicker`)

## App Store Connect Setup

### 1. Agreements
- Go to https://appstoreconnect.apple.com → Business (formerly Agreements, Tax, and Banking)
- Accept the **Paid Applications** agreement
- Set up **bank account** for deposits
- Complete **tax forms** (W-9 for US)

### 2. Create App Record
- Go to https://appstoreconnect.apple.com → My Apps → "+"
- Bundle ID: `com.patrick.colorpicker`
- Required assets:
  - App name, subtitle, description
  - Screenshots (at least 1280x800 or 1440x900)
  - App icon (1024x1024, no transparency, no rounded corners — App Store adds those)
  - Privacy policy URL
  - Category: Utilities or Developer Tools

### 3. Pricing
- Set price to $0.99 (Tier 1)
- Apple takes 30% → you receive ~$0.70 per sale
- After first year at 15% if you qualify for App Store Small Business Program (< $1M revenue)

## Upload & Submit

### Build and archive
```bash
xcodebuild archive -scheme ColorPicker -archivePath ColorPicker.xcarchive
xcodebuild -exportArchive -archivePath ColorPicker.xcarchive -exportPath export -exportOptionsPlist ExportOptions.plist
```

### Upload
```bash
xcrun altool --upload-app -f export/ColorPicker.pkg -t macos --apiKey YOUR_KEY --apiIssuer YOUR_ISSUER
```
Or use Transporter.app from the Mac App Store.

### Review
- Apple reviews typically take 1-3 days
- May reject if too similar to built-in macOS Digital Color Meter — emphasize differentiators (palette export/import, recent colors history, hex/RGB/HSL copy)

## Alternative: Direct Distribution
The app is already signed with Developer ID and notarized, so it can be distributed directly (e.g., from a website) without the App Store. Benefits:
- No 30% cut
- No review process
- Faster updates
- Distribute as a `.dmg` or `.zip`
