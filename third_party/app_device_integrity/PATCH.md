# Patch lokal: app_device_integrity 1.1.0

Vendored copy dari `app_device_integrity: 1.1.0` (pub.dev), dipakai lewat
`dependency_overrides` di `pubspec.yaml` proyek ini.

## Kenapa di-vendor

Versi upstream 1.1.0 punya bug fatal di sisi Android:
`AppDeviceIntegrityPlugin.kt` mengisi tiga callback `ActivityAware` dengan
`TODO("Not yet implemented")`:

- `onDetachedFromActivity()`
- `onReattachedToActivityForConfigChanges()`
- `onDetachedFromActivityForConfigChanges()`

`TODO()` di Kotlin melempar `kotlin.NotImplementedError` saat dipanggil.
Callback-callback ini dipanggil oleh Flutter engine setiap kali Activity
di-detach — termasuk pada aksi paling umum sekalipun seperti menekan tombol
back sistem, rotasi layar, atau app masuk background di beberapa kondisi.
Exception ini tidak tertangani (uncaught) di level native, sehingga
`FATAL EXCEPTION: main` dan seluruh proses aplikasi mati.

## Fix

Diganti jadi no-op (`onDetachedFromActivity` /
`onDetachedFromActivityForConfigChanges`) dan re-assign `activity` yang
benar (`onReattachedToActivityForConfigChanges`). Plugin ini tidak
menyimpan state lain yang bergantung pada siklus attach/detach — `activity`
hanya dibaca saat method channel `app_attestation` dipanggil selagi
ter-attach — jadi no-op aman dan tidak mengubah perilaku fitur attestation
itu sendiri.

Lihat diff di `android/src/main/kotlin/co/bubotech/app_device_integrity/AppDeviceIntegrityPlugin.kt`.

## Cara melepas patch ini

Cek changelog upstream `app_device_integrity` di pub.dev. Begitu versi baru
memperbaiki bug ini, hapus `third_party/app_device_integrity/` dan blok
`dependency_overrides` di `pubspec.yaml`, lalu naikkan versi di bagian
`dependencies:` seperti biasa.
