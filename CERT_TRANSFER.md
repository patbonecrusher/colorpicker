# Transferring Developer ID Certificate to Another Mac

## Step 1: Export from this Mac

### Export the certificate + private key as .p12
1. Open **Keychain Access**
2. Go to **login** keychain → **My Certificates** category
3. Find **"Developer ID Application: Patrick Laplante (VZU8A7CZL3)"**
4. Right-click → **Export...**
5. Save as `.p12` format (this bundles the certificate AND private key together)
6. Set a strong password when prompted — you'll need it on the other Mac

Alternatively, via command line:
```bash
security export -k ~/Library/Keychains/login.keychain-db \
    -t identities \
    -f pkcs12 \
    -P "YOUR_PASSWORD" \
    -o ~/Desktop/DeveloperID.p12
```

### Also export the Apple Development certificate (same steps)
Look for **"Apple Development: Patrick Laplante (76F3Z5DUM7)"** and export it too.

## Step 2: Transfer the .p12 file(s)
- AirDrop, USB drive, or any secure method
- Do NOT email or upload to cloud storage unencrypted

## Step 3: Import on the new Mac

Double-click the `.p12` file, or:
```bash
security import DeveloperID.p12 -k ~/Library/Keychains/login.keychain-db -P "YOUR_PASSWORD" -T /usr/bin/codesign
```

Verify it imported:
```bash
security find-identity -v -p codesigning
```

You should see:
```
"Developer ID Application: Patrick Laplante (VZU8A7CZL3)"
```

## Step 4: Set up notarization on the new Mac

Re-store the notarization credentials (uses your app-specific password):
```bash
xcrun notarytool store-credentials "notarize-profile" \
    --apple-id "laplante.patrick@gmail.com" \
    --team-id "VZU8A7CZL3"
```

## Step 5: Install Apple root certificates (if needed)

If codesigning complains about trust, download and install:
- **Apple Worldwide Developer Relations CA** — from https://www.apple.com/certificateauthority/
- Usually already present if Xcode is installed

## Cleanup

After confirming everything works on the new Mac:
- Delete the `.p12` file from both machines and any transfer medium
- Delete the private key and CSR from the Desktop:
  ```bash
  rm ~/Desktop/DevIDKey.key
  rm ~/Desktop/CertificateSigningRequest.certSigningRequest
  ```
- Delete the `.cer` from Downloads (not needed — the `.p12` contains everything):
  ```bash
  rm ~/Downloads/developerID_application.cer
  ```
