#!/usr/bin/env python3
"""Customise the ios/ folder that `flutter create --platforms=ios` generates in CI:
bundle ID, Arabic name, iOS 15, export compliance and the فانوسي icon."""
import json, plistlib, re, shutil
from pathlib import Path

BUNDLE = "com.rawdah.kids"
pbx = Path("ios/Runner.xcodeproj/project.pbxproj")
s = pbx.read_text()
s = re.sub(r"PRODUCT_BUNDLE_IDENTIFIER = com\.rawdah\.rawdah;", f"PRODUCT_BUNDLE_IDENTIFIER = {BUNDLE};", s)
s = re.sub(r"PRODUCT_BUNDLE_IDENTIFIER = com\.rawdah\.rawdah\.RunnerTests;", f"PRODUCT_BUNDLE_IDENTIFIER = {BUNDLE}.RunnerTests;", s)
s = re.sub(r"IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;", "IPHONEOS_DEPLOYMENT_TARGET = 15.0;", s)
# iPhone only for the first release (runs on iPad in iPhone mode).
s = re.sub(r'TARGETED_DEVICE_FAMILY = "1,2";', "TARGETED_DEVICE_FAMILY = 1;", s)
pbx.write_text(s)
assert BUNDLE in s

pod = Path("ios/Podfile")
if pod.exists():
    p = pod.read_text()
    p = re.sub(r"^#?\s*platform :ios, '[0-9.]+'", "platform :ios, '15.0'", p, flags=re.M)
    pod.write_text(p)

info = Path("ios/Runner/Info.plist")
d = plistlib.loads(info.read_bytes())
d.update({
    "CFBundleDisplayName": "فانوسي",
    "CFBundleName": "فانوسي",
    "CFBundleDevelopmentRegion": "ar",
    "ITSAppUsesNonExemptEncryption": False,
    "UIRequiresFullScreen": True,
})
info.write_bytes(plistlib.dumps(d))

icon_dir = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
shutil.rmtree(icon_dir, ignore_errors=True)
icon_dir.mkdir(parents=True)
shutil.copy("branding/ios/icon-1024.png", icon_dir / "icon-1024.png")
(icon_dir / "Contents.json").write_text(json.dumps({
    "images": [{"filename": "icon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
    "info": {"author": "xcode", "version": 1}}, indent=1))
print("ios patched:", BUNDLE)
