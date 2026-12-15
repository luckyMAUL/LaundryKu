# Skema Koleksi Cloud Firestore — LaundryKu

Project Firebase: `laundryku-f51d4` (Spark Plan / gratis — hanya Firestore & Auth,
tanpa Cloud Functions / Storage).

Aplikasi memakai **Firebase Auth anonim** (`signInAnonymously`) sehingga setiap
perangkat memiliki `uid` sendiri dan hanya bisa mengakses dokumen miliknya
(lihat `firestore.rules`). Aktifkan **Anonymous** di Firebase Console →
Authentication → Sign-in method.

Mode data dipilih saat aplikasi dimulai (`lib/main.dart`):

| Kondisi | Repository |
| --- | --- |
| `--dart-define=USE_FIREBASE=false` | `MockLaundryRepository` |
| Firebase init / sign-in anonim gagal | Otomatis fallback ke `MockLaundryRepository` |
| Selain itu | `FirestoreLaundryRepository` (real-time via `snapshots()`) |

## Koleksi `users/{userId}`

Dokumen profil pelanggan. `userId` = UID Firebase Auth.

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `name` | string | Nama pelanggan, mis. `"Budi"` |
| `email` | string | Email (boleh kosong `""`) |
| `phone` | string | Nomor WhatsApp, mis. `"+62 812-...` |
| `points` | number (int) | Poin pelanggan |
| `address` | map | `{ id: string, label: string, detail: string }` |
| `createdAt` | timestamp | Diisi `serverTimestamp()` saat dokumen dibuat |
| `updatedAt` | timestamp | Diisi `serverTimestamp()` setiap pembaruan |

Jika dokumen belum ada, aplikasi memakai profil contoh default (tanpa menulis)
agar halaman Beranda/Profil tetap bisa dibuka; dokumen baru dibuat saat alamat
diperbarui.

## Koleksi `orders/{orderId}`

Dokumen ID memakai format `LK-<millisEpoch>`, mis. `LK-1734...`.
Nomor pesanan = `"#" + id`.

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `userId` | string | Pemilik pesanan (UID) |
| `orderNumber` | string | `"#LK-..."` |
| `service` | map | `{ id, name, description, pricePerKg (int), isPopular (bool) }` |
| `itemTypes` | array<map> | `[{ id, label }]` |
| `weightKg` | number (double) | Berat hasil timbangan mitra |
| `estimatedPrice` | number (int) | Estimasi awal (3 kg) |
| `finalPrice` | number (int) | Total akhir termasuk ongkir |
| `pickupAddress` | map | `{ id, label, detail }` |
| `pickupSchedule` | string | Mis. `"Hari ini, 14.00 - 16.00 WIB"` |
| `status` | string | Enum `OrderStatus.name`: `awaitingPickup`, `awaitingPayment`, `cashPending`, `paid`, `processing`, `ready`, `delivering`, `received` |
| `note` | string? | Catatan pelanggan (opsional) |
| `partnerName` | string | Mis. `"LaundryKu Express Kemang"` |
| `courierName` | string | Mis. `"Budi Santoso"` |
| `courierVehicle` | string | Mis. `"Honda Vario"` |
| `estimatedReadyLabel` | string | Mis. `"Besok, 12.00 WIB"` |
| `paymentMethod` | string? | Enum `PaymentMethod.name`: `qris`, `virtualAccount`, `eWallet`, `cash` |
| `paidAtLabel` | string? | Label waktu bayar, mis. `"Hari ini, 15.15 WIB"` |
| `proofPhotoCount` | number (int) | Jumlah foto bukti timbangan |
| `isBillAvailable` | bool | Tagihan sudah tersedia |
| `progress` | array<map> | `[{ title, description, timeLabel?, isCompleted, isActive }]` |
| `createdAt` | timestamp | `serverTimestamp()` |
| `updatedAt` | timestamp | `serverTimestamp()` |

Query daftar memakai `where(userId == uid)` lalu **diurutkan di sisi klien**
berdasarkan `createdAt` menurun — sehingga tidak perlu composite index.

## Koleksi `notifications/{notificationId}`

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `userId` | string | Pemilik notifikasi (UID) |
| `title` | string | Mis. `"Cucian selesai"` |
| `message` | string | Isi pesan |
| `timeLabel` | string | Mis. `"17.30 WIB"` |
| `groupLabel` | string | `"HARI INI"` / `"KEMARIN"` |
| `kind` | string | Enum `NotificationKind.name`: `delivering`, `finished`, `billReady`, `orderCreated`, `general` |
| `orderId` | string? | ID pesanan terkait (opsional) |
| `actionLabel` | string? | Mis. `"Lacak"`, `"Bayar Sekarang"` |
| `metaLabel` | string? | Baris meta di kartu notifikasi |
| `isRead` | bool | Sudah dibaca atau belum |
| `createdAt` | timestamp | Urutan tampil (menurun, di-sort di klien) |

## Aturan keamanan (`firestore.rules`)

- Pengguna wajib login (anonim termasuk login) untuk membaca/menulis.
- `users/{userId}`: hanya pemilik (`request.auth.uid == userId`).
- `orders` & `notifications`: baca/ubah hanya milik pemilik; `create` wajib
  `userId == uid`; `delete` ditolak (data pesanan tidak dihapus klien).

Deploy aturan:

```bash
firebase deploy --only firestore:rules --project laundryku-f51d4
```

## Model ↔ Firestore

Pemetaan dilakukan di:

- `lib/data/repositories/firestore_order_repository.dart` — pesanan
  (`toMap`/`fromFirestore` untuk `Order`, `OrderDraft`, pembayaran, penerimaan).
- `lib/data/repositories/firestore_notification_repository.dart` — notifikasi.
- `lib/data/repositories/firestore_laundry_repository.dart` — gabungan
  `LaundryRepository` (profil `users`, katalog layanan statis, delegasi).

Katalog layanan & jenis cucian saat ini masih konstanta aplikasi (sama dengan
mock) dan dapat dipindah ke koleksi `services`/`itemTypes` kelak tanpa mengubah
antarmuka repository.
