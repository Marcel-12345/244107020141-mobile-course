1. Optimasi Mana yang Memberikan Dampak Terbesar dan Mengapa?

- Algoritma, Query, & Batas Data (I/O & Jaringan)
- Mengapa: Menghilangkan N+1 query, memakai pagination/indexing database, atau mengurangi payload JSON sering memangkas latensi dari detik ke milidetik.

- Mengurangi Kerja di Main Thread / UI Thread
- Mengapa: Memindahkan parsing JSON besar, komputasi berat, atau pemrosesan gambar ke isolate/worker mencegah frame drop (jank) yang langsung terasa oleh pengguna.

- Mengecilkan Scope Rebuild & Re-layout
- Mengapa: Membatasi rebuild ke widget/provider yang benar-benar berubah dan menghindari layout pass berulang (misalnya intrinsic sizing berlebihan atau widget tree terlalu dalam) menjaga frame time tetap di bawah anggaran (sekitar 16 ms untuk 60 fps atau ~8 ms untuk 120 fps).

- Caching & Prefetching yang Tepat Sasaran
- Mengapa: Menghindari komputasi atau request berulang untuk data yang sama—selama strategi invalidasinya jelas.

2. Bagaimana Memverifikasi Optimasi Benar-Benar Bekerja (Bukan Placebo)?

- Selalu Pakai Profile Mode & Perangkat Nyata: Debug mode menyertakan assertion dan overhead yang menyesatkan; emulator/simulator sering menyembunyikan throttling CPU/GPU dan memori nyata.
- Bandingkan Baseline vs. Sesudah dengan Metrik yang Sama: Catat angka sebelum dan sesudah pada skenario yang identik (misalnya cold start time, p95/p99 frame build/raster time, dropped frames, puncak RAM, dan jumlah rebuild).
- Uji Ulang & Isolasi Variabel: Ubah satu optimasi per percobaan agar efeknya tidak tertutup noise jaringan atau cache hangat (warm cache setelah cold start).
- Cek Efek Samping: Pastikan frame time turun tidak dibayar dengan lonjakan alokasi memori, GC pause lebih sering, atau baterai yang cepat habis.

3. Trade-Off yang Sering Dihadapi | Dimensi | Keuntungan Optimasi | Biaya / Risiko
Kompleksitas Kode | Eksekusi lebih cepat atau hemat memori | Abstraksi lebih banyak, alur state lebih sulit dibaca dan di-debug
Memori vs. CPU/Jaringan | Cache mempercepat akses berulang | Memory bloat, stale data, atau bug sinkronisasi
Konsistensi vs. Latensi | Optimistic UI / read replica terasa instan | Konflik merge, race condition, atau rollback yang rumit
Waktu Kirim (Delivery) | Performa siap skala sejak awal | Opportunity cost fitur inti tertunda

4. Kapan Optimasi Prematur Sebaiknya Dihindari?
- Belum Ada Bukti Bottleneck: Saat feature masih berupa prototipe atau jalur eksekusinya jarang dilewati.
- Skala Beban Belum Relevan: Misalnya menulis sharding, worker pool rumit, atau micro-caching untuk data yang hanya puluhan baris.
- Mengorbankan Kejelasan Domain: Saat refactor demi "hemat beberapa nanodetik" merusak batas modul, mempersulit testing, atau membuat tim salah paham soal invariant data.
- Aturan praktisnya: Measure first, optimize second—optimalkan dulu arsitektur dan batas I/O, lalu profile sebelum menyentuh optimasi tingkat rendah.