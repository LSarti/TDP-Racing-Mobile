from pathlib import Path
import re
import shutil
from PIL import Image

root = Path(__file__).resolve().parents[1]
manifest = root / 'android' / 'app' / 'src' / 'main' / 'AndroidManifest.xml'
if not manifest.exists():
    raise SystemExit('AndroidManifest.xml não encontrado. Rode flutter create --platforms=android . primeiro.')

text = manifest.read_text(encoding='utf-8')
if 'android.permission.INTERNET' not in text:
    text = re.sub(
        r'(<manifest[^>]*>)',
        r'\\1\\n    <uses-permission android:name="android.permission.INTERNET" />',
        text,
        count=1,
    )
text = re.sub(r'android:label="[^"]*"', 'android:label="TDP Racing"', text, count=1)
text = re.sub(r'android:icon="[^"]*"', 'android:icon="@mipmap/ic_launcher"', text, count=1)
if 'android:roundIcon=' in text:
    text = re.sub(r'android:roundIcon="[^"]*"', 'android:roundIcon="@mipmap/ic_launcher"', text, count=1)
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

# Generate density-specific launcher PNGs from the approved TDP Racing artwork.
icon_source = root / 'assets' / 'branding' / 'tdp_racing_app_icon.png'
if not icon_source.exists():
    raise SystemExit(f'Ícone TDP Racing não encontrado: {icon_source}')

density_sizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}
with Image.open(icon_source) as image:
    icon = image.convert('RGBA')
    for folder, size in density_sizes.items():
        destination = root / 'android' / 'app' / 'src' / 'main' / 'res' / folder
        destination.mkdir(parents=True, exist_ok=True)
        resized = icon.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(destination / 'ic_launcher.png', optimize=True)

# Remove Flutter's default adaptive icon XML so Android uses the new PNG asset.
adaptive_dir = root / 'android' / 'app' / 'src' / 'main' / 'res' / 'mipmap-anydpi-v26'
for filename in ('ic_launcher.xml', 'ic_launcher_round.xml'):
    adaptive_file = adaptive_dir / filename
    if adaptive_file.exists():
        adaptive_file.unlink()

print('Android pronto: rede, nome TDP Racing e novo ícone de kart configurados.')
