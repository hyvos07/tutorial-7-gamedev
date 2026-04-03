# Latihan Mandiri: Eksplorasi Mechanics 3D

<video src="https://github.com/user-attachments/assets/49eecfc6-b53c-4e7c-baa3-c634b968f3d4"></video>

Project sekarang memiliki mode FPS challenge dalam satu level yang sama, dengan alur utama gameplay seperti berikut:

1. Player mulai di area awal level.
2. Player mengambil senjata (interact dengan tombol `E`).
3. Saat masuk area trigger FPS, challenge dimulai (target box di-spawn).
4. Player menembak semua target.
5. Jika semua target habis, scene berpindah ke Win Screen.

## Fitur Yang Sudah Ditambahkan

### 1. Pick Up Item dan Inventory
- Senjata bisa diambil melalui object pickup (interaksi `E`)
- Item yang diambil masuk ke inventory internal player
- Saat item blaster diambil, senjata langsung di-equip

### 2. Sprinting dan Crouching
- Sprint: tahan `Shift`
- Crouch: tahan `Ctrl`

### 3. FPS Mode dan Trigger Kustom
- Trigger yang sebelumnya langsung pindah scene menang (`Win Screen.tscn`) diubah menjadi trigger aksi yang akan mengubah mode game jadi FPS

### 4. Sistem Menembak (Ammo Infinite)
- Tembak dengan klik kiri dengan infinite ammo
- Hit detection menggunakan raycast (tetap akurat ke crosshair).
- Visual peluru berupa tracer 3D yang:
  - bergerak dari area muzzle ke arah target
  - memiliki efek wander ringan saat melaju

### 5. Target Box Challenge
- Target box di-spawn saat modenya FPS aktif
- Jika ditembak, box menghilang dengan animasi scale + rotasi
- Counter target dipantau oleh level controller
- Jika target habis semua, pindah ke `Win Screen`

### 6. UI/HUD dan Crosshair
- Top-left berisi daftar kontrol
- Crosshair berubah state dalam mode:
  - normal: circle,
  - saat senjata aktif: plus,
  - saat raycast mengarah ke object `Interactable`: circle jadi kuning (mungkin perlu lebih dekat supaya terdeteksi hehe)

## Kontrol

- `W/A/S/D`: Move
- `Shift`: Sprint
- `Ctrl`: Crouch
- `Space`: Jump
- `E`: Interact / Pick up
- `Left Click`: Shoot (infinite) / Capture mouse saat release
- `Esc`: Release mouse