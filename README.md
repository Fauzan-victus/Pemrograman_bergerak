 Judul projek "💻 HardwareCare - Mobile Laptop Maintenance Reminder"

**HardwareCare** adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna menjadwalkan, memantau, dan mendokumentasikan pemeliharaan berkala perangkat laptop secara terorganisir.

📱 Tampilan Aplikasi

| Beranda (Dashboard) | Riwayat | Notifikasi | Profil

✨ Fitur Utama Aplikasi

1. 📊 Manajemen & Pemantauan Perangkat (Dashboard)
- **Daftar Device Dipantau**: Menampilkan daftar laptop aktif lengkap dengan merek, tipe/seri, dan *progress bar* hitung mundur (*countdown*) hari menuju jadwal pemeliharaan.
- **Kustomisasi & Edit Device**: Mengatur interval pemeliharaan berkala (misal 3 bulanan) dan menyesuaikan jadwal pemeliharaan mendatang.
- **Preset Brand**: Mendukung berbagai pilihan merek laptop (HP, Lenovo, Acer, ASUS, MSI) maupun input manual.

2. 📝 Checklist & Dokumentasi Maintenance
- **Checklist Tindakan Perawatan**: Memastikan setiap poin pemeliharaan tercatat dengan baik:
  - Pembersihan debu kipas & heatsink
  - Penggantian *thermal paste* CPU/GPU
  - Pemeriksaan & pembersihan kipas (fan)
  - Pemeriksaan port & keyboard
  - Pengujian suhu operating (*stress test*)
- **Dokumentasi Foto Bukti**: Lampiran foto kondisi fisik perangkat sebelum/sesudah pemeliharaan sebagai catatan histori.

3. 🔔 Sistem Notifikasi & Pengingat Pintar
- **Pengingat H-7 Maintenance**: Notifikasi otomatis hitung mundur harian mulai H-7 sebelum tenggat pemeliharaan tiba.
- **Notifikasi Aktivitas**: Log pemberitahuan otomatis saat penambahan, penyelesaian, atau penghapusan perangkat.
- **Pengaturan Suara & Getaran**: Opsi menyesuaikan efek nada dan getaran pengingat.

4. 📜 Log Riwayat (History Tracking)
- Kartu riwayat interaktif (*collapsible card*) yang mencatat tanggal penyelesaian pemeliharaan, daftar checklist tindakan yang telah selesai dikerjakan, serta foto bukti perawatan.

5. 👤 Profil & Personalutasi Pengguna
- Kustomisasi profil pengguna meliputi foto avatar, banner latar belakang, nama tampilan, nama pengguna, dan bio.

---

🛠️ Teknologi & Tools

- **Framework**: Flutter (Dart)
- **IDE**: Visual Studio Code
- **Version Control**: Git & GitHub

---

## 📁 Struktur Repositori

- 📂 `HardwareCare/` : Source code utama aplikasi Flutter.
- 📂 `Analisis kebutuhan ( git projek )/` : Berkas dokumentasi analisis kebutuhan sistem.
- 📂 `UTS/` : Berkas tugas dan evaluasi Tengah Semester.
- 📂 `Gambar desain perancangan`.
- 📂 `scrcpy-win64-v3.3.4`. : aplikasi gratis dan sumber terbuka (open-source) untuk menampilkan dan mengontrol layar HP Android langsung dari komputer
