#!/usr/bin/env python3
"""Adds deep linking (narxoz://store/product/<id>), INTERNET permission and the
app name to the platform folders created by `flutter create`.
Safe to run several times."""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent

ANDROID_BLOCK = """            <!-- Deep linking: narxoz://store/product/<id> -->
            <meta-data android:name="flutter_deeplinking_enabled" android:value="true" />
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="narxoz" android:host="store" />
            </intent-filter>
"""

IOS_BLOCK = """	<key>CFBundleURLTypes</key>
	<array>
		<dict>
			<key>CFBundleURLName</key>
			<string>kz.narxoz.nocturne</string>
			<key>CFBundleURLSchemes</key>
			<array>
				<string>narxoz</string>
			</array>
		</dict>
	</array>
	<key>FlutterDeepLinkingEnabled</key>
	<true/>
"""


def patch_android() -> None:
    manifest = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    if not manifest.exists():
        print("skip android: no manifest")
        return
    text = manifest.read_text(encoding="utf-8")
    if "android.permission.INTERNET" not in text:
        text = text.replace(
            "<application",
            '<uses-permission android:name="android.permission.INTERNET" />\n    <application',
            1,
        )
    if 'android:scheme="narxoz"' not in text:
        text = text.replace("</activity>", ANDROID_BLOCK.lstrip() + "        </activity>", 1)
    text = re.sub(r'android:label="[^"]*"', 'android:label="Nocturne"', text, count=1)
    manifest.write_text(text, encoding="utf-8")
    print("android: patched", manifest)


def patch_ios() -> None:
    plist = ROOT / "ios" / "Runner" / "Info.plist"
    if not plist.exists():
        print("skip ios: no Info.plist")
        return
    text = plist.read_text(encoding="utf-8")
    if "CFBundleURLSchemes" not in text:
        idx = text.rfind("</dict>")
        text = text[:idx] + IOS_BLOCK + text[idx:]
    text = re.sub(
        r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)",
        r"\1Nocturne\2",
        text,
    )
    plist.write_text(text, encoding="utf-8")
    print("ios: patched", plist)


if __name__ == "__main__":
    patch_android()
    patch_ios()
