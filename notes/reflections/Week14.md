1. Bukti Apa yang Diperlukan Sebelum Memperluas Distribusi Beta?

- Jangan memperluas cohort beta (misalnya dari internal/tim kecil ke puluhan atau ratusan pengguna) hanya karena build berhasil dikompilasi. Bukti minimal yang perlu ada:

- Stabilitas Crash & ANR/Freeze yang Terukur: Crash-free sessions berada pada ambang aman (misalnya >= 99,5% untuk beta awal, dengan prioritas nol crash di jalur onboarding, autentikasi, atau core flow), serta stack trace sudah tersimbolisasi (symbolicated/d-SYM/ProGuard mapping terunggah).

- Validasi Kontrak API, Auth, & Sync: Tidak ada kegagalan berulang pada refresh token, migration skema lokal, atau antrean outbox/sync (misalnya duplikasi data atau silent drop saat koneksi terputus-nyambung).

- Telemetri Performa Dasar di Perangkat Nyata: Cold start, p95/p99 latensi endpoint utama, dan frame drop pada layar berat sudah terekam tanpa lonjakan memori/baterai yang tidak wajar.

- Kesiapan Operasional & Rollback: Feature flag / kill switch berfungsi, release notes jelas, dan jalur pelaporan bug (termasuk versi build & device OS) sudah terhubung ke issue tracker.

- Kelengkapan Kepatuhan Minimum: Kebijakan privasi, izin perangkat yang benar-benar dipakai, serta fallback saat layanan eksternal (misalnya tunnel sementara atau backend staging) sedang down.

2. Bagaimana Memutuskan untuk Menahan atau Melanjutkan Rilis?

Gunakan go/no-go gate berbasis severity dan tren—bukan sekadar jumlah tiket terbuka:

Wajib Tahan / Rollback (No-Go):

- Muncul blocker atau crash yang memengaruhi banyak sesi atau menghentikan alur utama.

- Regresi keamanan/privasi (kebocoran token, auth bypass, eksposur data lintas akun).

- Kerusakan integritas data (korupsi DB lokal, salah hitung/klasifikasi yang berdampak fatal, sync menimpa data valid).

- Lonjakan error rate API/5xx atau latensi melewati batas SLO tanpa mitigation aktif.

Lanjutkan dengan Syarat (Conditional Go / Phased Rollout):

- Bug hanya berdampak pada edge case spesifik atau perangkat lama dengan pangsa kecil, dan sudah ada workaround atau feature flag untuk menonaktifkan subfitur bermasalah.

- Error non-kritis terpantau stabil/menurun setelah hotfix dan canary berjalan cukup lama.

Lanjutkan (Go):

- Seluruh gate hijau selama jendela observasi yang disepakati, alert tidak berbunyi berulang, dan tim on-call siap memantau gelombang berikutnya.

3. Data Apa yang Tidak Perlu Dikirim ke Layanan Monitoring?

Prinsipnya: kirim sinyal diagnostik, bukan muatan sensitif atau mentah. Hindari mengirim:

- Kredensial & K Material: Password, PIN, OTP, access/refresh token, API key, session cookie, atau private key.

- PII & Data Sensitif: Nama lengkap/NIM/NIK, email/nomor telepon, alamat presisi/GPS mentah, foto/rekaman kamera, data kesehatan, atau dokumen pengguna.

- Payload Request/Response Mentah: Seluruh body JSON, header Authorization, atau query string yang bisa memuat data pribadi atau rahasia bisnis.

- Dump Memori/DB Penuh & Log Berisik: Full heap/SQLite dump di produksi, debug log verbose yang berulang tanpa sampling, atau event analitik berfrekuensi tinggi yang hanya menambah biaya dan noise.

- Konteks yang Bisa Diderivasi Aman: Jika butuh korelasi, gunakan anonymized/hashed ID atau trace ID berumur pendek dengan scrubbing di client maupun ingestion pipeline.