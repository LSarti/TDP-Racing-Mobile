from pathlib import Path
import re
import shutil

root = Path(__file__).resolve().parents[1]
manifest = root / 'android' / 'app' / 'src' / 'main' / 'AndroidManifest.xml'
if not manifest.exists():
    raise SystemExit('AndroidManifest.xml não encontrado. Rode flutter create --platforms=android . primeiro.')

text = manifest.read_text(encoding='utf-8')
if 'android.permission.INTERNET' not in text:
    text = re.sub(
        r'(<manifest[^>]*>)',
        r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
        text,
        count=1,
    )
text = re.sub(r'android:label="[^"]*"', 'android:label="TDP Racing"', text, count=1)
text = re.sub(r'android:icon="[^"]*"', 'android:icon="@mipmap/ic_launcher"', text, count=1)
manifest.write_text(text, encoding='utf-8')

gradle_kts = root / 'android' / 'app' / 'build.gradle.kts'
gradle_groovy = root / 'android' / 'app' / 'build.gradle'
if gradle_kts.exists():
    gradle_text = gradle_kts.read_text(encoding='utf-8')
    gradle_text = gradle_text.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
    gradle_kts.write_text(gradle_text, encoding='utf-8')
elif gradle_groovy.exists():
    gradle_text = gradle_groovy.read_text(encoding='utf-8')
    gradle_text = gradle_text.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 24')
    gradle_groovy.write_text(gradle_text, encoding='utf-8')

res = root / 'android' / 'app' / 'src' / 'main' / 'res'
for source in sorted((root / 'scripts' / 'android-icons').glob('mipmap-*')):
    destination = res / source.name
    destination.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source / 'ic_launcher.png', destination / 'ic_launcher.png')

print('Android pronto: permissão de internet, nome e ícone TDP Racing configurados.')
