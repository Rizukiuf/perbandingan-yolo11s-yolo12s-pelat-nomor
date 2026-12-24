# Dataset

`IDNumberPlate_ori` berisi 1.666 citra pelat nomor yang sudah dipotong, dengan 12.140 anotasi karakter dalam 36 kelas. Berkasnya adalah hasil ekspor Roboflow (format YOLO) dengan susunan berikut:

```text
datasets/IDNumberPlate_ori/
├── data.yaml          daftar 36 kelas: 0–9 lalu A–Z
├── metadata.csv       kolom filename dan color (warna dasar pelat, diisi manual)
├── train/
│   ├── images/        citra pelat yang sudah dipotong
│   └── labels/        satu berkas .txt untuk setiap citra
├── valid/             boleh tidak ada
└── test/              boleh tidak ada
```

Setiap baris label berisi `class_id x_center y_center width height`, dengan koordinat dinormalisasi ke rentang 0–1.

Notebook `1_bagi_dataset.ipynb` menggabungkan ketiga folder sumber, lalu menulis hasil pembagian ke `datasets/IDNumberPlate_split/`.

## Sumber dan lisensi

- Dataset: [IDNumberPlate, versi 1](https://universe.roboflow.com/number-plate-1szk8/idnumberplate), Roboflow Universe, 2026, lisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Berkas `metadata.csv` ditambahkan untuk mencatat warna dasar pelat.
- Citra dipotong dari rekaman video lalu lintas yang juga digunakan oleh Sutikno et al. (2025), [doi:10.48084/etasr.9629](https://doi.org/10.48084/etasr.9629).
