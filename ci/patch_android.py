"""يضبط مجلد android المولّد: المعرّف واسم التطبيق والأيقونة وصلاحيات النطق، ويزيل أي صلاحية غير لازمة."""
import pathlib
import re
import shutil

root = pathlib.Path(__file__).resolve().parent.parent
app = root / "android" / "app"

# 1) معرّف التطبيق في Google Play
for name in ("build.gradle.kts", "build.gradle"):
    f = app / name
    if f.exists():
        s = f.read_text(encoding="utf-8")
        s = re.sub(r'applicationId\s*=?\s*"[^"]+"',
                   'applicationId = "com.rawdah.kids"' if name.endswith(".kts") else 'applicationId "com.rawdah.kids"', s)
        # مكتبات Firebase تحتاج أندرويد 6 فأحدث
        s = re.sub(r'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 23', s)
        s = re.sub(r'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 23', s)
        f.write_text(s, encoding="utf-8")
        print("applicationId and minSdk patched in", name)

# 1ب) R8: تصغير الكود والموارد وإخفاء الأسماء في نسخة الإصدار
shutil.copy(root / "ci" / "android" / "proguard-rules.pro", app / "proguard-rules.pro")
for name in ("build.gradle.kts", "build.gradle"):
    f = app / name
    if not f.exists():
        continue
    s = f.read_text(encoding="utf-8")
    if "proguard-rules.pro" not in s:
        if name.endswith(".kts"):
            block = ('isMinifyEnabled = true\n            isShrinkResources = true\n'
                     '            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")\n'
                     '            signingConfig = signingConfigs.getByName("debug")')
            s = s.replace('signingConfig = signingConfigs.getByName("debug")', block, 1)
        else:
            block = ("minifyEnabled true\n            shrinkResources true\n"
                     "            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'\n"
                     "            signingConfig signingConfigs.debug")
            s = s.replace("signingConfig signingConfigs.debug", block, 1)
        f.write_text(s, encoding="utf-8")
        print("R8 enabled in", name, "proguard-rules.pro" in s)

# 2) الاسم الظاهر وصلاحية محرك النطق، دون إنترنت
manifest = app / "src" / "main" / "AndroidManifest.xml"
m = manifest.read_text(encoding="utf-8")
m = re.sub(r'android:label="[^"]*"', 'android:label="فانوسي"', m, count=1)
if "TTS_SERVICE" not in m:
    q = ('    <queries>\n        <intent>\n            <action android:name="android.intent.action.TTS_SERVICE" />\n'
         '        </intent>\n    </queries>\n')
    if "<queries>" in m:
        intent = ('\n        <intent>\n            <action android:name="android.intent.action.TTS_SERVICE" />\n'
                  '        </intent>')
        m = m.replace("<queries>", "<queries>" + intent, 1)
    else:
        m = m.replace("</manifest>", q + "</manifest>", 1)
# منع أي مكتبة من إضافة معرّف الإعلانات
if "com.google.android.gms.permission.AD_ID" not in m:
    if "xmlns:tools" not in m:
        m = m.replace("<manifest ", '<manifest xmlns:tools="http://schemas.android.com/tools" ', 1)
    m = m.replace("<application", '<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove" />\n    <application', 1)
# الإنترنت لازم للمنافسة أون لاين فقط
if "android.permission.INTERNET" not in m:
    m = m.replace("<application", '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
manifest.write_text(m, encoding="utf-8")
print("manifest patched")

# 3) الأيقونة
src = root / "branding" / "android" / "res"
for d in src.iterdir():
    dst = app / "src" / "main" / "res" / d.name
    dst.mkdir(parents=True, exist_ok=True)
    # الأيقونة بصيغة WebP (أصغر حجمًا)، ونحذف نسخة PNG الافتراضية حتى لا يتكرر المورد
    for old in dst.glob("ic_launcher*"):
        old.unlink()
    for f in d.glob("ic_launcher*"):
        shutil.copy(f, dst / f.name)
print("icons copied")

# 4) شاشة الإقلاع بهوية فانوسي: خلفية خضراء وحرف الفاء في الوسط
res = app / "src" / "main" / "res"
splash = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item><shape><solid android:color="#0F6B4F"/></shape></item>
    <item android:width="160dp" android:height="160dp" android:gravity="center" android:drawable="@mipmap/ic_launcher_foreground"/>
</layer-list>
"""
for dn in ("drawable", "drawable-v21"):
    (res / dn).mkdir(parents=True, exist_ok=True)
    (res / dn / "launch_background.xml").write_text(splash, encoding="utf-8")
(res / "values-v31").mkdir(parents=True, exist_ok=True)
(res / "values-v31" / "styles.xml").write_text("""<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">#0F6B4F</item>
        <item name="android:windowSplashScreenAnimatedIcon">@mipmap/ic_launcher_foreground</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
""", encoding="utf-8")
print("splash patched")

# 5) قناة تثبيت الشاشة: نستبدل MainActivity بالنسخة التي تحمل القناة، بالحزمة نفسها
import re as _re
for f in (app / "src" / "main").rglob("MainActivity.kt"):
    pkg = _re.search(r"^package\s+([\w.]+)", f.read_text(encoding="utf-8"), _re.M).group(1)
    tpl = (root / "ci" / "android" / "MainActivity.kt.template").read_text(encoding="utf-8")
    f.write_text(tpl.replace("__PACKAGE__", pkg), encoding="utf-8")
    print("MainActivity patched:", pkg)

# 6) توقيع الإصدار: إن وُجد android/key.properties (مفتاح رفع Google Play من الأسرار) يُستخدم،
#    وإلا يبقى توقيع النسخ التجريبية. لا مفاتيح داخل المستودع.
kts = app / "build.gradle.kts"
if kts.exists():
    s = kts.read_text(encoding="utf-8")
    if "key.properties" not in s:
        loader = (
            'val keystoreProperties = Properties()\n'
            'val keystoreFile = rootProject.file("key.properties")\n'
            'if (keystoreFile.exists()) {\n'
            '    FileInputStream(keystoreFile).use { stream -> keystoreProperties.load(stream) }\n'
            '}\n\n'
        )
        s = s.replace("android {", loader + "android {", 1)
        s = "import java.io.FileInputStream\nimport java.util.Properties\n\n" + s
        signing = (
            '    signingConfigs {\n'
            '        create("upload") {\n'
            '            if (keystoreProperties.getProperty("storeFile") != null) {\n'
            '                storeFile = file(keystoreProperties.getProperty("storeFile"))\n'
            '                storePassword = keystoreProperties.getProperty("storePassword")\n'
            '                keyAlias = keystoreProperties.getProperty("keyAlias")\n'
            '                keyPassword = keystoreProperties.getProperty("keyPassword")\n'
            '            }\n'
            '        }\n'
            '    }\n\n'
            '    buildTypes {'
        )
        s = s.replace("    buildTypes {", signing, 1)
        s = s.replace(
            'signingConfig = signingConfigs.getByName("debug")',
            'signingConfig = if (keystoreProperties.getProperty("storeFile") != null) '
            'signingConfigs.getByName("upload") else signingConfigs.getByName("debug")',
            1,
        )
        kts.write_text(s, encoding="utf-8")
        print("release signing wired (key.properties optional)")


# 7) التنبيهات اليومية: desugaring تحتاجه مكتبة flutter_local_notifications، ومستقبلات الجدولة في المانيفست
if kts.exists():
    s = kts.read_text(encoding="utf-8")
    if "isCoreLibraryDesugaringEnabled" not in s:
        s = s.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", 1)
        if "\ndependencies {" in s:
            s = s.replace("\ndependencies {", '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")', 1)
        else:
            s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
        kts.write_text(s, encoding="utf-8")
        print("desugaring enabled")
m = manifest.read_text(encoding="utf-8")
if "POST_NOTIFICATIONS" not in m:
    perms = ('<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />\n'
             '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />\n    <application')
    m = m.replace("<application", perms, 1)
    recv = ('    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
            '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
            '            <intent-filter>\n'
            '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
            '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
            '            </intent-filter>\n'
            '        </receiver>\n    </application>')
    m = m.replace("</application>", recv, 1)
    manifest.write_text(m, encoding="utf-8")
    print("notification manifest patched")
