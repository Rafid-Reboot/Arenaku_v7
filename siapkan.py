# Jalankan sekali setelah "flutter create": menambah izin Android
p = 'android/app/src/main/AndroidManifest.xml'
s = open(p, encoding='utf-8').read()
izin = ''.join(f'    <uses-permission android:name="android.permission.{n}"/>\n'
               for n in ('INTERNET', 'ACCESS_FINE_LOCATION', 'ACCESS_COARSE_LOCATION'))
if 'ACCESS_FINE_LOCATION' not in s:
    s = s.replace('    <application', izin + '    <application', 1)
s = s.replace('android:label="arenaku"', 'android:label="ArenaKu"')
open(p, 'w', encoding='utf-8').write(s)
print('Izin Android sudah ditambahkan.')
