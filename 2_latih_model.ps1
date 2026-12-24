# YOLO sequential training runner for Windows 11 PowerShell
# Jalankan dari folder project yang berisi datasets/IDNumberPlate_split/data.yaml
#
# Contoh:
#   powershell -ExecutionPolicy Bypass -File .\2_latih_model.ps1
#
# Ubah nilai ini jika ingin jeda lebih lama/pendek antar training.
$PauseSeconds = 150

$ErrorActionPreference = "Continue"

$CommonArgs = @(
    "task=detect"
    "mode=train"
    "data=datasets/IDNumberPlate_split/data.yaml"
    "exist_ok=True"
    "device=0"
    "plots=True"
    "rect=True"
    "seed=0"
    "imgsz=640"
    "epochs=50"
    "max_det=15"
    "agnostic_nms=True"
    "optimizer=AdamW"
)

$Trainings = @(
    # YOLO11s
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr00025_b08"; LR="0.00025"; Batch="8"  },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr00025_b16"; LR="0.00025"; Batch="16" },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr00025_b32"; LR="0.00025"; Batch="32" },

    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0001_b08";  LR="0.0001";  Batch="8"  },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0001_b16";  LR="0.0001";  Batch="16" },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0001_b32";  LR="0.0001";  Batch="32" },

    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0005_b08";  LR="0.0005";  Batch="8"  },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0005_b16";  LR="0.0005";  Batch="16" },
    @{ Model="yolo11s.pt"; Project="y11s"; Name="yolo11s_640_lr0005_b32";  LR="0.0005";  Batch="32" },

    # YOLO12s
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr00025_b08"; LR="0.00025"; Batch="8"  },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr00025_b16"; LR="0.00025"; Batch="16" },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr00025_b32"; LR="0.00025"; Batch="32" },

    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0001_b08";  LR="0.0001";  Batch="8"  },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0001_b16";  LR="0.0001";  Batch="16" },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0001_b32";  LR="0.0001";  Batch="32" },

    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0005_b08";  LR="0.0005";  Batch="8"  },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0005_b16";  LR="0.0005";  Batch="16" },
    @{ Model="yolo12s.pt"; Project="y12s"; Name="yolo12s_640_lr0005_b32";  LR="0.0005";  Batch="32" }
)

# Pastikan command YOLO tersedia.
if (-not (Get-Command yolo -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "ERROR: command 'yolo' tidak ditemukan." -ForegroundColor Red
    Write-Host "Aktifkan virtual environment/conda environment yang memiliki Ultralytics terlebih dahulu."
    Write-Host "Contoh: .\.venv\Scripts\Activate.ps1"
    exit 1
}

$Total = $Trainings.Count
$AllStart = Get-Date
$Failed = @()

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " YOLO Sequential Training"
Write-Host " Total training : $Total"
Write-Host " Jeda           : $PauseSeconds detik"
Write-Host " Mulai          : $($AllStart.ToString('yyyy-MM-dd HH:mm:ss'))"
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

for ($i = 0; $i -lt $Total; $i++) {
    $T = $Trainings[$i]
    $Number = $i + 1
    $Start = Get-Date

    Write-Host "============================================================" -ForegroundColor Yellow
    Write-Host "[$Number/$Total] Model=$($T.Model) | lr0=$($T.LR) | batch=$($T.Batch)" -ForegroundColor Yellow
    Write-Host "Run name : $($T.Name)"
    Write-Host "Mulai    : $($Start.ToString('yyyy-MM-dd HH:mm:ss'))"
    Write-Host "============================================================" -ForegroundColor Yellow

    $Args = @()
    $Args += $CommonArgs
    $Args += "model=$($T.Model)"
    $Args += "project=$($T.Project)"
    $Args += "name=$($T.Name)"
    $Args += "lr0=$($T.LR)"
    $Args += "batch=$($T.Batch)"

    # Jalankan YOLO secara synchronous; training berikutnya baru mulai setelah proses ini selesai.
    & yolo @Args
    $ExitCode = $LASTEXITCODE

    $End = Get-Date
    $Duration = $End - $Start

    if ($ExitCode -eq 0) {
        Write-Host ""
        Write-Host "[$Number/$Total] SELESAI: $($T.Name)" -ForegroundColor Green
    }
    else {
        Write-Host ""
        Write-Host "[$Number/$Total] GAGAL (exit code $ExitCode): $($T.Name)" -ForegroundColor Red
        $Failed += $T.Name
    }

    Write-Host ("Durasi: {0:hh\:mm\:ss}" -f $Duration)

    # Jangan jeda setelah training terakhir.
    if ($Number -lt $Total) {
        Write-Host ""
        Write-Host "Jeda $PauseSeconds detik sebelum training berikutnya..." -ForegroundColor DarkCyan
        Start-Sleep -Seconds $PauseSeconds
        Write-Host ""
    }
}

$AllEnd = Get-Date
$AllDuration = $AllEnd - $AllStart

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Semua training selesai"
Write-Host " Selesai       : $($AllEnd.ToString('yyyy-MM-dd HH:mm:ss'))"
Write-Host (" Total durasi   : {0:dd\.hh\:mm\:ss}" -f $AllDuration)

if ($Failed.Count -eq 0) {
    Write-Host " Status         : Semua training berhasil" -ForegroundColor Green
}
else {
    Write-Host " Status         : $($Failed.Count) training gagal" -ForegroundColor Red
    Write-Host " Training gagal :"
    foreach ($Name in $Failed) {
        Write-Host "   - $Name" -ForegroundColor Red
    }
}

Write-Host "============================================================" -ForegroundColor Cyan
