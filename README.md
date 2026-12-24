# Program Perbandingan YOLO11s dan YOLO12s untuk Deteksi dan Pengenalan Karakter pada Pelat Nomor Kendaraan

Kode penelitian skripsi *Perbandingan YOLO11s dan YOLO12s untuk Deteksi dan Pengenalan Karakter pada Pelat Nomor Kendaraan*, Rizki Utama Fauzi, Program Studi Informatika, Fakultas Sains dan Matematika, Universitas Diponegoro, 2026. Pembimbing: Dr. Sutikno, S.T., M.Cs. dan Prajanto Wahyu Adi, M.Kom.

Program membagi dataset citra pelat nomor berdasarkan grup, melatih YOLO11s dan YOLO12s dengan 18 konfigurasi, memilih satu konfigurasi per arsitektur pada data validasi, lalu membandingkan keduanya pada data uji.

## Hasil pada 167 citra uji

| Metrik | YOLO11s | YOLO12s |
|---|---|---|
| *Exact match rate* (EMR) | 0,9102 | 0,9042 |
| *Character error rate* (CER) | 0,0123 | 0,0147 |
| mAP50–95 | 0,8634 | 0,8577 |
| Waktu inferensi (ms per citra) | 8,7896 | 12,3186 |
| Latensi *pipeline* detektor (ms per citra) | 10,5509 | 14,1386 |

Uji McNemar eksak menghasilkan *p* = 1,000, sehingga tidak terdapat bukti yang cukup untuk menyatakan perbedaan probabilitas *exact match* pada taraf signifikansi 0,05. Waktu diukur pada NVIDIA GeForce RTX 4060 Laptop GPU.

## Isi repositori

| Urutan | Berkas | Fungsi |
|---|---|---|
| 1 | `1_bagi_dataset.ipynb` | membagi dataset 75:15:10 dengan *string* pelat sebagai grup |
| 2 | `2_latih_model.ps1` | menjalankan 18 pelatihan secara berurutan |
| 3 | `3_evaluasi_model.ipynb` | memilih konfigurasi, menguji, dan membandingkan kedua model |
| 4 | `4_visualisasi_hasil.ipynb` | menampilkan distribusi data, kurva evaluasi, contoh deteksi, dan *confusion matrix* |

`evaluation_results/` memuat ringkasan hasil evaluasi. `runs/detect/` memuat bobot `best.pt`, `args.yaml`, dan `results.csv` dari dua konfigurasi terpilih.

## Instalasi

Diperlukan Windows 11, Python 3.11, dan GPU NVIDIA yang mendukung CUDA.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install torch==2.10.0 torchvision==0.25.0 torchaudio==2.10.0 --index-url https://download.pytorch.org/whl/cu130
pip install -r requirements.txt
```

## Pengujian ulang di perangkat lain

Notebook pembagian, evaluasi (dengan ke-18 bobot hasil pelatihan), dan visualisasi sudah dijalankan ulang di Linux dengan Python 3.11 tanpa GPU. Pembagian data, konfigurasi terpilih, dan *string* prediksi pada 167 citra uji sama dengan hasil penelitian. Nilai mAP50–95 data uji berbeda kurang dari 0,0002.

Notebook evaluasi berhenti jika GPU CUDA tidak ditemukan. Untuk menjalankannya di CPU, hapus baris `assert torch.cuda.is_available()` dan ubah `device` pada `EvalConfig` menjadi `"cpu"`. Waktu komputasi dari CPU tidak dapat dibandingkan dengan tabel di atas.

## Penggunaan

Jalankan semua langkah dari folder utama repositori.

1. Dataset sumber sudah tersedia di `datasets/IDNumberPlate_ori`. Untuk dataset lain, ikuti format di [`datasets/README.md`](datasets/README.md).
2. Jalankan semua sel `1_bagi_dataset.ipynb`. Hasilnya tersimpan di `datasets/IDNumberPlate_split`.
3. Jalankan pelatihan: `powershell -ExecutionPolicy Bypass -File .\2_latih_model.ps1`
4. Jalankan semua sel `3_evaluasi_model.ipynb`. Notebook ini memerlukan ke-18 `best.pt` hasil langkah 3.
5. Jalankan `4_visualisasi_hasil.ipynb` untuk melihat hasilnya dalam bentuk gambar. Notebook ini dapat langsung dijalankan setelah langkah 2 karena hasil evaluasi dan bobot terpilih sudah tersedia.

Model terpilih dapat langsung dipakai pada citra pelat yang sudah dipotong:

```powershell
yolo detect predict model=runs/detect/y11s/yolo11s_640_lr0005_b08/weights/best.pt source=citra_pelat.jpg conf=0.45 iou=0.5 imgsz=640 agnostic_nms=True max_det=15
```

## Dataset

Dataset IDNumberPlate (1.666 citra, 12.140 anotasi karakter, 36 kelas) tersedia di `datasets/IDNumberPlate_ori` dan di [Roboflow Universe](https://universe.roboflow.com/number-plate-1szk8/idnumberplate) dengan lisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Sumber citranya dijelaskan di [`datasets/README.md`](datasets/README.md).

## Pustaka pihak ketiga

Program memakai [Ultralytics](https://github.com/ultralytics/ultralytics) 8.4.21 yang berlisensi AGPL-3.0. Kode pustaka tersebut tidak disalin ke repositori ini.
