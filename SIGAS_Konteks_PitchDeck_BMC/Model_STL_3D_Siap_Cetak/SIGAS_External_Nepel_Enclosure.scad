// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - STEAMPreneur SMK 2026
// BERKAS: SIGAS_External_Nepel_Enclosure.scad (Varian Hex Sejajar & Leluasa Diputar)
// VARIAN: Solenoid 2W-025-08 dengan Dinding Ruang Gas Bertingkat Sejajar Muka Hex Kuningan
// FITUR REKAYASA INDUSTRIAL VARIAN INI:
// 1. Dinding Ruang Gas Bertingkat (Y = 19.0 .. 69.0 mm):
//    - Muka dinding luar depan & belakang SEJAJAR (flush ±0.08 mm) dengan muka luar hex kuningan!
//    - Bebas lorong saku dalam: nepel & hex TIDAK lagi terbenam di dalam terowongan sempit
// 2. Zona Kunci Pas Terbuka Lebar (Wrench Bay 38.0 mm: X = 9.2 .. 47.2 mm):
//    - Kunci pas 16 mm leluasa menjepit seluruh bidang hex & berputar bebas tanpa mentok
//    - Tutup Atas dilengkapi Visor Pelindung Atas ber-arch rapi di atas hex (Z >= 25.5 mm)
// 3. Antarmuka Industrial V3 Terbaru: OLED 0.96" (No-Screw Snap Clamp), Jendela DHT22 Flush Rata Atas,
//    Rotary Timer EC11 Bare (12.3x12.3x4.0 mm) sebaris OLED & DHT22, Buzzer SFM-27 di Atas (Wall 9.5 mm),
//    Tombol Override di Dinding Belakang (+Y seberang GX12-3), Soket 12V DC di Samping Kanan (+X),
//    & 1 Braket Tunggal Quick-Release Suction Cup / Dinding!
// ==============================================================================

$fn = 60; // Resolusi silinder halus

// ==============================================================================
// 1. PARAMETER DIMENSI UTAMA (Satuan: mm)
// ==============================================================================
box_w       = 165.0;  // Lebar total boks (Kiri: Ruang Gas 48mm, Kanan: Ruang PCB 108mm)
box_d       = 88.0;   // Kedalaman total boks (Sumbu Y: Arah Aliran Gas)
base_h      = 66.5;   // Tinggi bodi bawah (menampung solenoid di atas lantai dipertebal 4.5mm + koil + mur kubah = 80.0mm)
lid_h       = 18.5;   // Tinggi tutup atas (total boks 85.0 mm -> plafon dalam Z=82.0 mm, tetap bebas 2.0 mm di atas mur kubah 80.0mm!)
wall_t      = 3.0;    // Ketebalan dinding solid industrial (3.0 mm seragam)
floor_t     = 3.0;    // Ketebalan lantai dasar ruang elektronik (3.0 mm)
sol_floor_t = 4.50;   // Ketebalan lantai KHUSUS ruang katup solenoid diperkuat (4.50 mm solid!)
lid_top_t   = 3.0;    // Ketebalan plafon tutup atas (3.0 mm seragam)
partition_t = 3.0;    // Ketebalan sekat pemisah solid (3.0 mm seragam)
corner_r    = 5.0;    // Radius sudut luar

// Sekat Pemisah Ruang Gas & Ruang Elektronik (Sepanjang Sumbu Y)
gas_bay_w   = 48.0;   // Lebar bersih ruang solenoid gas = 48.0 mm
partition_x = wall_t + gas_bay_w; // Sekat mulai di X = 3.0 + 48.0 = 51.0 mm (tebal 3mm -> X = 51.0 .. 54.0 mm)
elec_bay_w  = box_w - partition_x - partition_t - wall_t; // Lebar rongga elektronik = 165 - 51 - 3 - 3 = 108.0 mm

// ==============================================================================
// 2. PARAMETER KATUP SOLENOID 2W-025-08 & NOZLE KUNINGAN 13.5MM (DATA FOTO & JANGKA SORONG)
// ==============================================================================
sol_total_h     = 75.50; // Tinggi total solenoid dari dasar kaki house mur ke puncak mur kubah atas (75.5 mm)
sol_washer_t    = 1.00;  // Tebal ring atas di bawah mur kubah (*tebal ring 1mm an)
sol_block_x     = 28.55; // Lebar balok kuningan (Sumbu X)
sol_block_y     = 37.10; // Panjang balok kuningan searah aliran (Sumbu Y: 37.1 mm)
sol_block_body_z= 18.10; // Tinggi bodi samping balok kuningan (18.1 mm)
sol_boss_foot_z = 1.00;  // Tonjolan kaki house mur di bawah balok (19.1 - 18.1 = 1.0 mm)
sol_block_z     = 19.10; // Tinggi total balok kuningan termasuk kaki house mur bawah (19.1 mm)
sol_neck_h      = 3.00;  // Tinggi leher kuningan di antara balok 19.1mm & koil hitam 36mm
sol_coil_dia    = 41.80; // Diameter silinder koil hitam (41.79 mm)
sol_coil_h      = 36.00; // Tinggi koil hitam (36.0 mm)
sol_coil_nut_h  = 16.40; // Tinggi mur pengunci kubah (acorn nut) di atas ring 1mm (19.1+3.0+36.0+1.0+16.4 = 75.5 mm)
sol_cable_from_top = 26.50; // Jarak dari permukaan atas tabung hitam koil ke titik tengah kabel (26.5 mm)
sol_cable_dia   = 8.50;  // Diameter karet grommet kabel keluar dari tabung koil hitam (8.5 mm)
sol_slot_w      = 9.20;  // Lebar celah lubang kabel di sekat pemisah (9.2 mm sesuai permintaan)

// Titik Pusat Katup Solenoid di Ruang Kiri
sol_cx = wall_t + gas_bay_w / 2 + 1.2; // X = 28.2 mm (simetris di tengah bukaan kunci pas 9.2..47.2)
sol_cy = box_d / 2;                    // Y = 44.0 mm (tengah sumbu Y)

// Lubang Baut L M5 Pengikat Bawah Balok (dK = 8.5 mm, k = 5.0 mm; Diagonal = 30.8 mm, dY = 23.1, dX = 20.37 mm)
// Baut L M5 (k=5.0mm): menjorok ke dalam lantai 4.5mm boks utama 2.0mm (menyisakan bibir jepit 2.5mm solid!),
// mengambang 1.5mm di celah braket, dan masuk ke ceruk dasar braket 1.5mm (+0.15mm clearance)!
sol_hole_diag    = 30.80; // Jarak diagonal antar titik pusat lubang baut bawah (30.8 mm)
sol_hole_dy      = 23.10; // Bentang baut searah aliran sumbu Y (23.1 mm)
sol_hole_dx      = 20.37; // Bentang baut melintang sumbu X (sqrt(30.8^2 - 23.1^2) = 20.372 mm)
sol_boss_od      = 7.85;  // Diameter luar dudukan / house mur kuningan
sol_hole_dia     = 5.40;  // Lubang tembus baut L M5 (Ø 5.40 mm clearance ulir M5)
sol_shcs_dk      = 9.40;  // Diameter ceruk kepala silindris baut L M5 (dK = 8.5 mm + 0.90 mm clearance cetak)
sol_shcs_k       = 5.00;  // Tinggi total kepala baut L M5 sesuai spek (k = 5.0 mm)
sol_shcs_box_rec = 2.00;  // Menjorok masuk ke lantai 4.50mm box utama (2.00 mm -> sisa dinding jepit solid 2.50 mm!)

// Nepel / Nozle Kuningan Selang Gas (Drat G1/4" = 12mm ke Nozle Duri Ø 13.5 mm)
nepel_hex_af  = 16.00; // Ukuran kunci pas heksagonal (16 mm)
nepel_hex_diag= nepel_hex_af / cos(30); // Diagonal ujung sudut hex = 18.48 mm
nepel_hex_len = 6.45;  // Tebal bahu hex di luar balok 37.1mm (37.1 + 2*6.45 = 50.0mm sejajar dinding Y=19..69!)
nepel_barb_od = 13.50; // Diameter luar duri nozle kuningan (13.5 mm)
nepel_ext_len = 23.10; // Panjang duri nozle kuningan yang menonjol dari muka hex ke ujung (23.1 mm)
nepel_center_z= sol_floor_t + sol_boss_foot_z + sol_block_body_z/2; // Ketinggian as G1/4" (4.50 + 1.0 + 9.05 = 14.55 mm)

// Dinding Ruang Gas Bertingkat Sejajar Muka Hex & Bukaan Rapat 24.0 mm (Kanan-Kiri Pipi 7.0 mm + Visor Diturunkan 3.45 mm!)
gas_y0        = 19.0;  // Dinding luar depan Ruang Gas SEJAJAR muka luar hex (44.0 - 25.0 = 19.0 mm)
gas_y1        = 69.0;  // Dinding luar belakang Ruang Gas SEJAJAR muka luar hex (44.0 + 25.0 = 69.0 mm)
wrench_x0     = 9.2;   // Batas kiri pangkal rel & pipi penutup 7 mm (bebas boss kiri X=0.8..9.2)
wrench_x1     = 47.2;  // Batas kanan pangkal rel & pipi penutup 7 mm (bentang total 38.0 mm)
cheek_ext_w   = 7.00;  // Dinding penutup kanan & kiri 7.0 mm (-1.0 mm/sisi dari 8.0 mm -> bukaan lebih lega +2.0 mm!)
sol_win_x0    = wrench_x0 + cheek_ext_w; // Batas kiri bukaan sempit pas hex 16 mm (9.2 + 7.0 = 16.20 mm)
sol_win_x1    = wrench_x1 - cheek_ext_w; // Batas kanan bukaan sempit pas hex 16 mm (47.2 - 7.0 = 40.20 mm -> lebar 24.0 mm!)
floor_relief_y= 22.8;  // Batas takik lantai di bawah hex (hanya di bukaan tengah X=17.2..39.2 agar pipi 7mm tetap solid!)
rail_z0       = 22.35; // Dasar alur celah rel & celah ngetrep tutup (-3.45 mm dari 25.80 mm!)
cheek_top_z   = 24.35; // Puncak muka luar pipi penutup 7.0 mm (-3.45 mm dari 27.80 mm -> celah ngetrep Z=22.35..24.35!)
visor_arch_z  = 24.35; // Tepi bawah visor Tutup Atas (puncak arch Z_asm=26.35 mm -> rapat ~2.56 mm di atas puncak hex 23.79 mm!)

// Parameter Rel Slide Halus Tanpa Lock-Lockan (Smooth Lip-Guided Slide Channel + Horizontal Cheek Lap-Seat)
rail_front_lip_t = 1.40;  // Bibir pengapit luar rel & celah ngetrep dipertebal solid 1.40 mm
rail_slot_w      = 2.00;  // Lebar alur saluran slide & celah ngetrep atas (2.00 mm)
rail_back_lip_t  = 1.50;  // Tebal bibir dalam rel & bibir penahan dalam ngetrep (aman >1.5 mm di depan balok 25.45 & koil!)
rail_lip_in_x    = 3.20;  // Panjang bibir saluran vertikal (X=9.2..12.4 & 44.0..47.2)
rail_slot_in_x   = 0.30;  // Kedalaman alur ekstra masuk ke pilar dasar (ujung alur X=8.9 & 47.5)

// ==============================================================================
// 3. PARAMETER PCB UTAMA (DATA JANGKA SORONG 72.10 x 93.00 mm) & KONTROL
// ==============================================================================
// Tiang Baut Sudut Boks (M3 - Konsentris dengan Sudut Bertingkat Gas & Elektronik)
boss_od        = 8.4;    // Diameter tiang sudut pengunci tutup (radius 4.2 mm -> sisi dalam X=9.2 mm)
cx1 = corner_r;          // X tiang kiri = 5.0 mm
cx2 = box_w - corner_r;  // X tiang kanan = 160.0 mm
cy1 = corner_r;          // Y tiang kanan depan = 5.0 mm
cy2 = box_d - corner_r;  // Y tiang kanan belakang = 83.0 mm
cy1_gas = gas_y0 + corner_r; // Y tiang kiri depan = 24.0 mm (konsentris sudut ruang gas!)
cy2_gas = gas_y1 - corner_r; // Y tiang kiri belakang = 64.0 mm
box_bosses = [[cx1, cy1_gas], [cx2, cy1], [cx1, cy2_gas], [cx2, cy2]];
screw_m3_pilot = 2.8;
screw_m3_clear = 3.4;
screw_m3_head  = 6.2;

// Sistem Interlocking Tiang Sudut (Pin Pemandu Tutup Masuk ke Bodi Bawah)
interlock_h        = 2.8; // Ketinggian pin menjorok masuk ke bawah (2.8 mm)
interlock_pin_d    = 5.2; // Diameter luar pin penuntun di tutup atas (5.2 mm)
interlock_socket_d = 5.8; // Diameter lubang soket penerima di bodi bawah (clearance 0.3mm/sisi)

// Parameter PCB Bolong Pertinak Single-Side 9.2 x 7.0 cm (Potongan 1/2 dari 18.4 x 7.0 cm)
pcb_w          = 92.00;  // Lebar PCB (Sumbu X: 3.35mm potong + 68.0mm pitch + 20.65mm kaki pin emas)
pcb_d          = 70.00;  // Kedalaman PCB (Sumbu Y: 6.10mm tepi + 57.8mm pitch + 6.10mm tepi -> simetris!)
pcb_t          = 1.60;   // Ketebalan plat PCB pertinak
pcb_post_h     = 15.00;  // Ketinggian tiang spacer PCB (1.5 cm / 15.0 mm untuk sekrup M3)

// Posisi PCB & 4 Tiang Spacer M3 (Pitch as-ke-as presisi 68.00 x 57.80 mm, tepi potong 3.35mm di kiri X)
pcb_x0         = 58.65;  // Tepi kiri potongan 3.35mm berada 4.65mm aman dari sekat (X=54.0)
pcb_y0         = (box_d - pcb_d) / 2;              // Y = 9.00 mm (simetris 6.10mm tepi -> Y = 15.10 & 72.90 mm)
pcb_mount_dx   = 68.00;  // Pitch antar titik tengah lubang sekrup M3 sumbu X (X = 62.00 & 130.00 mm)
pcb_mount_dy   = 57.80;  // Pitch antar titik tengah lubang sekrup M3 sumbu Y (Y = 15.10 & 72.90 mm)
pcb_hole_off_x = 3.35;                             // Jarak tepi potong ke pusat lubang kiri
pcb_hole_off_y = (pcb_d - pcb_mount_dy) / 2;       // 6.10 mm simetris depan & belakang pada bentang 57.80 mm
pcb_hole_dia   = 3.00;   // Diameter keempat lingkaran sekrup PCB (3.0 mm)

// Parameter Soket Barel DC 12V (Dinding Samping Kanan +X = 165.0) & Aviation Plug GX12-3 (Dinding Depan -Y = 0)
// Ditempatkan di Z = 45.0 mm (bebas di atas komponen PCB & Terminal Block Hijau)
dc_jack_y      = 44.0;   // Posisi Y soket 12V DC di dinding kanan (lokasi bekas tombol Override lama)
dc_jack_z      = 45.0;   // Ketinggian Z=45.0 mm (bebas >14 mm di atas Terminal Block Hijau!)
dc_jack_dia    = 8.35;   // Diameter lubang ulir M8x1 (8.0 mm + 0.35 mm clearance)
dc_jack_flat   = 7.45;   // Jarak antar bidang rata anti-putar (7.0 mm + 0.45 mm clearance, bebas support!)
dc_flange_dia  = 10.0;   // Diameter kepala luar soket DC (10.0 mm x tebal 3.8 mm)

gx12_x         = 88.0;   // Posisi X soket Aviation Plug GX12-3 di dinding depan (-Y = 0, digeser +8 mm ke kanan)
gx12_z         = 45.0;   // Ketinggian Z=45.0 mm (sejajar horizontal dengan soket 12V DC & tombol Override)
gx12_dia       = 12.35;  // Diameter lubang ulir M12 GX12-3 (12.0 mm + 0.35 mm clearance)
gx12_flat      = 11.45;  // Bidang rata D-flat anti-putar GX12-3 (11.0 mm + 0.45 mm clearance, jembatan atas bebas support!)
gx12_flange_dia= 15.2;   // Diameter cincin bahu luar GX12-3 (15.0 mm)

// ==============================================================================
// 4. PARAMETER ANTARMUKA TUTUP ATAS (BUZZER ATAS; DHT22, OLED 0.96", ENCODER SEBARIS)
// ==============================================================================
// Layout V3: Buzzer dipindah ke baris ATAS (+Y); DHT22 + OLED 0.96" + Rotary Encoder EC11 SEBARIS di tengah (Y = 38.0)!
ui_row_cy      = 38.0;   // Garis sumbu horizontal bersama: DHT22 + Jendela OLED + Poros Encoder

// Layar OLED 0.96" GME12864-10 (Drawing Teknis: PCB 28.80±0.50 x 27.00±0.50 x 1.2 mm, Kaca+COF 26.70 x 19.26 mm, Total Tebal 2.80 MAX)
// Pusat Active Area (21.74 x 10.86) berada +1.90 mm di atas pusat PCB; Kaca+COF 19.26 mm tepat di pusat PCB (Y = 0.00)!
oled_pcb_w     = 28.80;  // Lebar fisik PCB OLED GME12864-10 (28.80 ± 0.50 mm -> maks 29.30 mm)
oled_pcb_h     = 27.00;  // Tinggi fisik PCB OLED GME12864-10 (27.00 ± 0.50 mm -> maks 27.50 mm)
oled_pcb_t     = 1.20;   // Tebal PCB FR4 OLED (1.20 mm sesuai drawing)
oled_glass_w   = 26.70;  // Lebar kaca panel OLED
oled_glass_h   = 19.26;  // Tinggi total kaca + COF bawah sesuai drawing (19.26 mm tepat simetris Y=0)
oled_glass_t   = 1.60;   // Tinggi kaca depan di atas PCB (total 2.80 MAX - 1.20 PCB = 1.60 mm MAX)
oled_active_w  = 21.74;  // Lebar area aktif layar (A.A 21.74 mm; V.A 23.74 mm)
oled_active_h  = 10.86;  // Tinggi area aktif layar (A.A 10.86 mm; V.A 12.86 mm)
oled_active_off_y = 1.90; // Offset vertikal pusat Active Area/VA dari pusat PCB GME12864-10 menuju sisi 4-pin (+Y)
oled_glass_off_y  = 0.00; // Pusat rentang Kaca+COF 19.26 mm tepat berada di tengah PCB Y=0!
oled_cx        = 108.0;  // Tengah ruang elektronik (X = 108.0 mm)
oled_win_cy    = ui_row_cy; // Y tengah jendela aktif OLED sejajar DHT22 & Encoder (Y = 38.0 mm)
oled_cy        = oled_win_cy - oled_active_off_y; // Pusat PCB OLED = 36.10 mm agar jendela aktif tepat di Y = 38.0!
oled_win_w     = 23.60;  // Lebar jendela aktif (dalam V.A 23.74 mm, bebas 0.93mm/sisi di luar A.A 21.74 mm)
oled_win_h     = 12.40;  // Tinggi jendela aktif (dalam V.A 12.86 mm, bebas 0.77mm/sisi di luar A.A 10.86 mm)
oled_pocket_w  = 29.70;  // Lebar rongga kantong PCB OLED (28.80 + 0.90 mm -> tetap muat +0.40 mm walau PCB maks 29.30 mm!)
oled_pocket_h  = 27.90;  // Tinggi rongga kantong PCB OLED (27.00 + 0.90 mm -> tetap muat +0.40 mm walau PCB maks 27.50 mm!)
oled_glass_pkt_w = 27.30; // Lebar ceruk relief kaca (bebas 0.30mm/sisi dari 26.70 mm, tepi kiri-kanan PCB 28.80 mm tetap tertumpu!)
oled_glass_pkt_h = 19.90; // Tinggi ceruk relief kaca+COF (19.26 + 0.64 mm, menyisakan rak FR4 atas-bawah)
oled_glass_rel_z = 1.75;  // Kedalaman ceruk relief kaca masuk ke plafon (1.60 mm MAX kaca + 0.15 mm gap aman!)
oled_cradle_h  = 4.90;   // Tinggi dinding cradle bawah OLED (mencakup PCB 1.2mm + Back Clamp 2.6mm + kait 0.9mm)

// Sensor Suhu/Kelembaban DHT22 (AM2302: 15.30 x 25.20 x 7.80 mm) - Pemasangan RATA / FLUSH Tutup Atas (Z = lid_h)!
dht_cx         = 72.0;   // Tengah X di kiri OLED (celah >10 mm ke OLED & 8.3 mm ke sekat)
dht_cy         = ui_row_cy; // Sebaris rapi dengan jendela aktif OLED & Encoder (Y = 38.0 mm)
dht_win_w      = 15.70;  // Tembus rata atas selebar bodi (15.30 + 0.40 mm) agar kisi rata permukaan tutup!
dht_win_h      = 20.40;  // Tembus rata atas setinggi bodi (20.00 + 0.40 mm) agar tak menjorok ke dalam!
dht_pocket_w   = 15.70;  // Lebar rongga bodi DHT22 (15.30 + 0.40 mm clearance cetak)
dht_pocket_h   = 20.40;  // Tinggi rongga kisi bodi DHT22 (20.00 + 0.40 mm clearance)
dht_tab_l      = 5.60;   // Panjang ruang kuping baut atas +Y (5.20 + 0.40 mm clearance)
dht_depth      = 7.80;   // Ketebalan bodi DHT22 (7.80 mm spesifik datasheet)
dht_front_step = 5.80;   // Jarak muka kisi rata luar (Z = lid_h) ke bahu depan kuping baut (Z = lid_h - 5.80 = 12.70 mm)

// Modul Rotary Encoder Bare Non-PCB (EC11 Jangka Sorong 12.25 x 12.25 mm) - Dipindah Sebaris OLED & DHT22!
ky_cx          = 143.0;  // Posisi X di kanan OLED (ergonomis untuk tangan kanan & bebas tabrakan)
ky_cy          = ui_row_cy; // Sebaris dengan DHT22 & jendela aktif OLED (Y = 38.0 mm)
ky_bush_dia    = 7.30;   // Lubang tembus drat M7 x 0.75 mm (OD 6.8-7.0 mm + clearance)
ky_body_sq     = 12.30;  // Kotakan penahan dalam pas presisi bodi encoder non-PCB (12.25 -> 12.30 x 12.30 mm!)
ky_wall_h      = 4.00;   // Tinggi dinding dalam penahan encoder (4.00 mm spesifik)

// Parameter Tombol Sakelar Override / Mute di Dinding Belakang (+Y = 88.0 mm, Berseberangan Dinding GX12-3!)
btn_hole_dia   = 12.30;  // Diameter lubang sakelar push button logam (12.30 mm spesifik)
btn_rear_x     = 120.0;  // 45.0 mm dari ujung kiri tampilan belakang (+X = 165.0), lega menjauhi modul RTC DS3231 & JST!
btn_rear_z     = 45.0;   // Tinggi Z=45.0 mm (sejajar GX12-3 & 12V DC, bebas >12 mm di atas soket JST PCB!)

// Parameter Buzzer Sirine Industri (SFM-27 Piezo Buzzer Ø 22.7 mm) - Dipindah ke ATAS Tutup Main Box (+Y)!
buzzer_body_dia  = 22.7;  // Diameter silinder bodi buzzer (22.7 mm)
buzzer_body_h    = 12.1;  // Tinggi/kedalaman bodi buzzer (12.1 mm)
buzzer_ear_pitch = 29.8;  // Jarak bentang sumbu lubang baut kuping (29.8 mm, sejajar sumbu X agar ringkas di +Y)
buzzer_ear_span  = 34.6;  // Panjang total ujung-ke-ujung kuping (34.6 mm)
buzzer_cx        = 108.0; // Pusat horizontal di bagian ATAS tutup ruang elektronik
buzzer_cy        = 69.5;  // Posisi atas (+Y = 69.5 mm -> aman jarak 2.4 mm dari dinding belakang & lega di atas OLED/DHT22)
buzzer_cradle_id = 23.2;  // Diameter dalam kerah dudukan buzzer (clearance 0.25mm/sisi)
buzzer_cradle_od = 26.2;  // Diameter luar kerah dudukan buzzer (dinding 1.5mm)
buzzer_cradle_h  = 9.50;  // Tinggi dinding dalam kerah dudukan buzzer (9.50 mm spesifik!)
buzzer_dia       = 2.8;   // Diameter lubang akustik melingkar kisi buzzer

// ==============================================================================
// 5. PARAMETER BRAKET TUNGGAL UNIVERSAL (SUCTION CUP LANTAI & DINDING / KAYU)
// ==============================================================================
// Spesifikasi Suction Cup Pengguna (Ø 40 mm Karet + Drat M4 + Mur Knurling Ø 13 mm)
suction_cup_dia  = 40.0; // Diameter karet hisap lantai keramik/marmer
suction_nut_dia  = 13.0; // Diameter luar mur knurling pengunci atas
suction_stud_dia = 4.5;  // Lubang tembus baut M4 (Suction cup M4 ATAU sekrup dinding/fischer)

// Braket Cradle Kokoh Tunggal (Dasar Bawah Selenoid 3.5 mm + Ruang Mengambang 1.5 mm + Ceruk Kepala M5 1.5 mm!)
cradle_tol       = 0.35; // Clearance bodi boks masuk ke cradle
cradle_wall      = 4.5;  // Ketebalan dinding penahan cradle dipertebal (anti patah!)
cradle_base_t    = 3.50; // Tebal plat dasar braket di zona parit selenoid (3.50 mm sesuai spek baut L M5)
cradle_float_t   = 1.50; // Ruang mengambang / ketinggian dek penopang boks di atas plat 3.50 mm (1.50 mm!)
cradle_floor_t   = cradle_base_t + cradle_float_t; // Total elevasi alas duduk boks = 3.50 + 1.50 = 5.00 mm!
sol_shcs_brk_rec = 1.65; // Kedalaman ceruk dK baut L M5 ke plat braket 3.50 mm (1.50mm + 0.15mm toleransi -> sisa dasar 1.85mm)
cradle_wall_h    = 16.5; // Ketinggian dinding sudut & stopper bawah (Z = 5..16.5 mm mencengkeram boks mantap)
wing_t           = 3.50; // Tebal kuping sayap rata dengan plat dasar 3.50 mm + 8 rusuk penopang segitiga di kedua sisi
wing_stud_offset = 13.5; // Jarak sumbu M4 ke luar sisi kiri/kanan boks (mur 13 mm bebas jari!)
wing_pad_r       = 10.5; // Radius kuping luar (lebar total braket = 213.0 mm < 220 mm bed)
wing_y_L         = [23.5, 64.5]; // Pitch sayap kiri 41.0 mm (> Ø 40 mm karet, pas dinding Y=19..69)
wing_y_R         = [21.5, 66.5]; // Pitch sayap kanan 45.0 mm (dinding penuh Y=0..88)
gusset_y_L       = [14.2, 30.7, 54.8, 71.3]; // 4 rusuk kiri mengapit kuping kiri & rata tepi celah Y=33.2 / Y=54.8
gusset_y_R       = [10.0, 30.2, 54.8, 75.0]; // 4 rusuk kanan mengapit kuping kanan & rata tepi celah Y=33.2 / Y=54.8

// Sistem Lepas-Pasang Ramah (Straight Drop-In / Lift-Out, Pembagi Beban 6 Titik, 0 Lubang Tembus)
// Tekan lurus turun (-Z) otomatis mengklik; tarik ringan tuas samping & angkat lurus (+Z) anti-nyangkut!
shear_pins       = [[7.8, 35.5], [7.8, 52.5], [156.5, 26.0], [156.5, 62.0]]; // 4 pin tirus bebas saku & balok (gap ~1.0mm ke kuningan)
shear_pin_h      = 5.0;           // Tinggi pin pengepas tirus menonjol dari alas braket (Z=5..10 mm)
side_klep_y0     = 35.8;          // Ceruk klep ngetrep dinding kiri & kanan (Y = 35.8..49.2)
side_klep_y1     = 49.2;
side_klep_z0     = 3.5;           // Dasar datar 90° pengunci positif (+Z) dari alas boks (Z_rakit = 8.5 mm)
side_klep_z1     = 10.3;          // Puncak atap miring 45° ceruk di dinding boks (Z_rakit = 15.3 mm)

// ==============================================================================
// 6. HELPER PRIMITIVES
// ==============================================================================
module rounded_box(w, d, h, r) {
    hull() {
        translate([r, r, 0]) cylinder(r=r, h=h);
        translate([w-r, r, 0]) cylinder(r=r, h=h);
        translate([r, d-r, 0]) cylinder(r=r, h=h);
        translate([w-r, d-r, 0]) cylinder(r=r, h=h);
    }
}

// Cangkang Boks Bertingkat (Ruang Gas Y = gas_y0..gas_y1 sejajar hex, Ruang PCB Y = 0..box_d)
module stepped_enclosure_shell(h, expand = 0) {
    r = corner_r + expand;
    union() {
        translate([-expand, gas_y0 - expand, 0])
            rounded_box(partition_x + partition_t + 2*expand, (gas_y1 - gas_y0) + 2*expand, h, r);
        translate([partition_x - expand, -expand, 0])
            rounded_box((box_w - partition_x) + 2*expand, box_d + 2*expand, h, r);
    }
}

module hex_pocket(af, h) {
    cylinder(d = af / cos(30), h = h, $fn = 6);
}

// Menara/Pin Pengepas Tirus Halus Tanpa Kait Bawah (Anti-Nyangkut saat dicopot lurus ke atas +Z!)
module tapered_shear_lug(bw, bd, tw, td, h) {
    hull() {
        translate([-bw/2 + 1.5, -bd/2 + 1.5, 0]) {
            cylinder(r=1.5, h=0.2);
            translate([bw-3.0, 0, 0]) cylinder(r=1.5, h=0.2);
            translate([0, bd-3.0, 0]) cylinder(r=1.5, h=0.2);
            translate([bw-3.0, bd-3.0, 0]) cylinder(r=1.5, h=0.2);
        }
        translate([-tw/2 + 1.0, -td/2 + 1.0, h - 0.2]) {
            cylinder(r=1.0, h=0.2);
            translate([tw-2.0, 0, 0]) cylinder(r=1.0, h=0.2);
            translate([0, td-2.0, 0]) cylinder(r=1.0, h=0.2);
            translate([tw-2.0, td-2.0, 0]) cylinder(r=1.0, h=0.2);
        }
    }
}

// Ikon Panah Putar Geometris 2D (cw=false: ↺ Putar Kiri, cw=true: ↻ Putar Kanan) Tebal >= 0.75 mm Aman Nozzle 0.4 mm
module rot_arrow_2d(cw = false, r_in = 0.90, r_out = 1.65) {
    n_seg = 28;
    a_start = -45;
    a_end   = 195;
    r_mid   = (r_in + r_out) / 2;
    mirror([cw ? 1 : 0, 0, 0]) {
        union() {
            // Busur 240 derajat searah berlawanan jarum jam (CCW) menuju ujung kiri bawah
            polygon(concat(
                [for (i = [0 : n_seg]) let(a = a_start + i * (a_end - a_start) / n_seg) [r_out * cos(a), r_out * sin(a)]],
                [for (i = [n_seg : -1 : 0]) let(a = a_start + i * (a_end - a_start) / n_seg) [r_in * cos(a), r_in * sin(a)]]
            ));
            // Kepala panah segitiga tegas di ujung busur
            polygon([
                [(r_in  - 0.55) * cos(a_end - 8), (r_in  - 0.55) * sin(a_end - 8)],
                [(r_out + 0.55) * cos(a_end - 8), (r_out + 0.55) * sin(a_end - 8)],
                [r_mid * cos(a_end) + 1.15 * (-sin(a_end)), r_mid * sin(a_end) + 1.15 * cos(a_end)]
            ]);
        }
    }
}

// ==============================================================================
// 7. MODUL: BODI BAWAH (MAIN BASE ENCLOSURE)
// ==============================================================================
module sigas_base_y_nepel() {
    difference() {
        union() {
            // A. Cangkang Dinding & Lantai Utama (Ruang Gas Bertingkat Y = 19..69, PCB Y = 0..88)
            difference() {
                stepped_enclosure_shell(base_h, 0);
                
                // Rongga Ruang Kiri: Ruang Solenoid 2W-025-08 (Lebar Bersih 48.0 mm, Y = 22.0..66.0, Lantai Diperkuat 4.50 mm!)
                translate([wall_t, gas_y0 + wall_t, sol_floor_t])
                    cube([gas_bay_w, (gas_y1 - gas_y0) - 2*wall_t, base_h + 2]);
                    
                // Rongga Ruang Kanan: Ruang Elektronik (Lebar Bersih 108.0 mm)
                translate([partition_x + partition_t, wall_t, floor_t])
                    rounded_box(elec_bay_w, box_d - 2*wall_t, base_h + 2, corner_r - 1.5);
            }
            
            // B. 4 Tiang Sudut Solid Pengunci Tutup M3 (Konsentris Sudut Bertingkat)
            for (p = box_bosses) {
                translate([p[0], p[1], floor_t - 0.5])
                    cylinder(d=boss_od, h=base_h - floor_t + 0.5);
            }
            
            // C. Sepasang Rel / Plint Penahan Struktur Menerus Ruang Gas (Ujung Depan Y=22.0 ke Ujung Belakang Y=66.0)
            // Menggantikan 4 dinding kotak kecil serta tonjolan terputus kubah bayonet & klep sisi kiri menjadi
            // struktur tepi simetris penuh yang membungkus kedap soket bayonet kiri, menopang klep samping,
            // menguatkan dinding kiri & sekat kanan, serta menuntun posisi lateral balok solenoid (X=12.8..43.6).
            gas_rail_y0 = gas_y0 + wall_t - 0.5;
            gas_rail_len = (gas_y1 - gas_y0) - 2*wall_t + 1.0;
            gas_rail_x_L = sol_cx - (sol_block_x/2 + 1.125); // 12.80 mm (gap ~1.12mm ke balok, nutup rapat soket 11.5mm)
            gas_rail_x_R = sol_cx + (sol_block_x/2 + 1.125); // 43.60 mm (simetris sebrang di sisi sekat X=51, bebas M5 & koil!)
            // 1. Sisi Kiri (Menempel Dinding Luar X = 3.0)
            hull() {
                translate([wall_t - 0.5, gas_rail_y0, sol_floor_t - 0.5])
                    cube([gas_rail_x_L - (wall_t - 0.5), gas_rail_len, 7.80 - (sol_floor_t - 0.5)]);
                translate([wall_t - 0.5, gas_rail_y0, 7.80])
                    cube([gas_rail_x_L - 3.30 - (wall_t - 0.5), gas_rail_len, 0.2]);
            }
            hull() {
                translate([wall_t - 0.5, gas_rail_y0, 7.70])
                    cube([6.20 - (wall_t - 0.5), gas_rail_len, 11.20 - 7.70]);
                translate([wall_t - 0.5, gas_rail_y0, 12.80])
                    cube([4.80 - (wall_t - 0.5), gas_rail_len, 0.2]);
            }
            // 2. Sisi Kanan / Sebrangnya (Menempel Sekat Pemisah X = 51.0, Simetris Depan-Belakang)
            hull() {
                translate([gas_rail_x_R, gas_rail_y0, sol_floor_t - 0.5])
                    cube([(partition_x + 0.5) - gas_rail_x_R, gas_rail_len, 7.80 - (sol_floor_t - 0.5)]);
                translate([gas_rail_x_R + 3.30, gas_rail_y0, 7.80])
                    cube([(partition_x + 0.5) - (gas_rail_x_R + 3.30), gas_rail_len, 0.2]);
            }
            hull() {
                translate([47.80, gas_rail_y0, 7.70])
                    cube([(partition_x + 0.5) - 47.80, gas_rail_len, 11.20 - 7.70]);
                translate([49.20, gas_rail_y0, 12.80])
                    cube([(partition_x + 0.5) - 49.20, gas_rail_len, 0.2]);
            }
                
            // D. 4 Tiang Spacer M3 PCB Pertinak 9.2 x 7.0 cm (Tinggi 15.0 mm / 1.5 cm, Pitch 68.00 x 57.80 mm)
            // Posisi aktual lubang: X = 62.00 & 130.00 mm (tepi 3.35mm di kiri), Y = 15.10 & 72.90 mm (tepi 6.10mm simetris)
            for (sx = [0, pcb_mount_dx]) {
                for (sy = [0, pcb_mount_dy]) {
                    translate([pcb_x0 + pcb_hole_off_x + sx, pcb_y0 + pcb_hole_off_y + sy, floor_t - 0.5]) {
                        cylinder(d=8.0, h=pcb_post_h + 0.5);
                        cylinder(d1=11.0, d2=8.0, h=4.0); // Kaki penyangga anti-patah di lantai
                    }
                }
            }

            // E. Kubah Pelindung 2 Soket Pengepas Tirus Ruang Elektronik (Kiri ruang gas sudah menyatu dalam rel C. menerus!)
            for (i = [2, 3]) {
                p = shear_pins[i];
                translate([p[0] - 5.5, p[1] - 6.8, floor_t - 0.5])
                    cube([11.0, 13.6, 7.2 - floor_t + 0.5]);
            }

            // F. Bantalan Penguat Dinding Kanan di Belakang Ceruk Klep Ngetrep (Sisi kiri sudah menyatu dalam rel C. menerus!)
            translate([box_w - wall_t - 1.6, side_klep_y0 - 1.5, floor_t - 0.5])
                cube([2.0, (side_klep_y1 - side_klep_y0) + 3.0, 10.0]);

            // G. 4 Pilar Rel Penjepit Vertikal + Bibir Dalam Celah Ngetrep di Atas Pipi 8.0 mm (Depan-Belakang, Support-Free 45°)
            for (end_sign = [-1, 1]) {
                y_out  = (end_sign == -1) ? gas_y0 : (gas_y1 - rail_front_lip_t);
                y_in   = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + rail_slot_w) : (gas_y1 - rail_front_lip_t - rail_slot_w - rail_back_lip_t);
                y_cheek_wall = (end_sign == -1) ? (gas_y0 + wall_t - 0.5) : (gas_y1 - wall_t);
                // Jembatan solid menyambung bibir dalam rel ke dinding luar / sekat X=51 (mencegah pulau terpisah!)
                y_bridge = (end_sign == -1) ? (gas_y0 + wall_t - 0.5) : (gas_y1 - rail_front_lip_t - rail_slot_w - rail_back_lip_t);
                for (lr = [-1, 1]) {
                    rx_wall = (lr == -1) ? (wrench_x0 - 0.5) : (wrench_x1 - rail_lip_in_x);
                    // 1. Bibir Pengapit Luar Vertikal Rel (sejajar dinding luar Y=19.0 & 69.0) + Kaki 45°
                    hull() {
                        translate([rx_wall, y_out, rail_z0])
                            cube([rail_lip_in_x + 0.5, rail_front_lip_t, base_h - rail_z0]);
                        translate([lr == -1 ? (wrench_x0 - 0.5) : wrench_x1 - 0.2, y_out, rail_z0 - rail_lip_in_x])
                            cube([0.7, rail_front_lip_t, 0.2]);
                    }
                    // 2. Bibir Pengapit Dalam Vertikal Rel + Kaki 45°
                    in_x0 = (lr == -1) ? wall_t : (wrench_x1 - rail_lip_in_x);
                    in_w  = (lr == -1) ? (wrench_x0 + rail_lip_in_x - wall_t) : (partition_x + 1.0 - (wrench_x1 - rail_lip_in_x));
                    in_foot_x0 = (lr == -1) ? wall_t : wrench_x1;
                    in_foot_w  = (lr == -1) ? (wrench_x0 - wall_t + 0.2) : (partition_x + 1.0 - wrench_x1);
                    hull() {
                        translate([in_x0, y_in, rail_z0])
                            cube([in_w, rail_back_lip_t, base_h - rail_z0]);
                        translate([in_foot_x0, y_in, rail_z0 - rail_lip_in_x])
                            cube([in_foot_w, rail_back_lip_t, 0.2]);
                    }
                    // 3. Jembatan sambung di ujung rel sebelah dinding pilar
                    bx0 = (lr == -1) ? wall_t : (wrench_x1 + rail_slot_in_x);
                    bw  = (lr == -1) ? (wrench_x0 - rail_slot_in_x - wall_t) : (partition_x + 1.0 - (wrench_x1 + rail_slot_in_x));
                    translate([bx0, y_bridge, rail_z0 - 0.5])
                        cube([bw, rail_back_lip_t + 1.0, base_h - rail_z0 + 0.5]);

                    // 4. Bibir Penahan Dalam untuk Celah Ngetrep di Sisi Atas Pipi Penutup 8.0 mm (X = 9.2..17.2 & 39.2..47.2)
                    // Menopang dinding dalam celah (Z = 24.3 .. 27.8) dengan kaki miring 45° agar cetak 100% bebas support!
                    chk_x0 = (lr == -1) ? wrench_x0 : sol_win_x1;
                    hull() {
                        translate([chk_x0, y_in, rail_z0 - 1.5])
                            cube([cheek_ext_w, rail_back_lip_t, (cheek_top_z + 0.5) - (rail_z0 - 1.5)]);
                        translate([chk_x0, y_cheek_wall, rail_z0 - 3.6])
                            cube([cheek_ext_w, 0.6, 0.2]);
                    }
                }
            }
        }
        
        // --- PROSES PEMOTONGAN LUBANG & BUKAAN KUNCI PAS ---
        
        // 1. Lubang Pilot Baut M3 di 4 Tiang Sudut + Soket Interlocking Pin Tutup
        for (p = box_bosses) {
            // Lubang ulir pilot M3 ke bawah
            translate([p[0], p[1], base_h - 24])
                cylinder(d=screw_m3_pilot, h=26);
            // Lubang soket penerima pin penuntun tutup atas (Interlocking Female Socket)
            translate([p[0], p[1], base_h - interlock_h - 0.4])
                cylinder(d=interlock_socket_d, h=interlock_h + 1.0);
        }
        
        // 2. BUKAAN SEMPIT SOLENOID 22.0 mm (X = 17.2..39.2) + CELAH NGETREP DI ATAS PIPI 8.0 mm + ALUR SLIDE HALUS
        // a. Bukaan bawah sempit khusus pas muka hex 16mm (X = 17.2..39.2, Z = sol_floor_t .. cheek_top_z)
        // Menyisakan pipi dinding 8.0 mm kanan & kiri (X = 9.2..17.2 & 39.2..47.2) utuh naik hingga Z = 27.8 mm!
        translate([sol_win_x0, gas_y0 - 1, sol_floor_t])
            cube([sol_win_x1 - sol_win_x0, wall_t + 1.3, cheek_top_z - sol_floor_t + 0.5]);
        translate([sol_win_x0, gas_y1 - wall_t - 0.3, sol_floor_t])
            cube([sol_win_x1 - sol_win_x0, wall_t + 1.3, cheek_top_z - sol_floor_t + 0.5]);
        // b. Bukaan visor atas antar ujung bibir rel vertikal (Z = cheek_top_z .. base_h+2, X = 12.4 .. 44.0)
        translate([wrench_x0 + rail_lip_in_x, gas_y0 - 1, cheek_top_z])
            cube([(wrench_x1 - wrench_x0) - 2*rail_lip_in_x, wall_t + 3.5, base_h - cheek_top_z + 3]);
        translate([wrench_x0 + rail_lip_in_x, gas_y1 - wall_t - 2.5, cheek_top_z])
            cube([(wrench_x1 - wrench_x0) - 2*rail_lip_in_x, wall_t + 3.5, base_h - cheek_top_z + 3]);

        // c. Potong celah alur slide vertikal + celah horizontal "ngetrep" di sisi atas masing-masing pipi 8.0 mm!
        for (end_sign = [-1, 1]) {
            y_slot_c = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + rail_slot_w/2) : (gas_y1 - rail_front_lip_t - rail_slot_w/2);
            for (lr = [-1, 1]) {
                sx0 = (lr == -1) ? (wrench_x0 - rail_slot_in_x) : (wrench_x1 - rail_lip_in_x - 0.2);
                sx_w = rail_lip_in_x + rail_slot_in_x + 0.2;
                // Saluran slide vertikal utama (Z = rail_z0 .. base_h+2)
                translate([sx0, y_slot_c - rail_slot_w/2, rail_z0])
                    cube([sx_w, rail_slot_w, base_h - rail_z0 + 2]);
                // Celah ngetrep horizontal di sisi atas dinding 8.0 mm baru (dilebihkan 0.5 mm ke jendela agar bebas z-fighting F5)
                lap_x0 = (lr == -1) ? (wrench_x0 + rail_lip_in_x - 0.3) : (sol_win_x1 - 0.5);
                lap_w  = (cheek_ext_w - rail_lip_in_x) + 0.8;
                translate([lap_x0, y_slot_c - rail_slot_w/2, rail_z0])
                    cube([lap_w, rail_slot_w, cheek_top_z - rail_z0 + 1.0]);
                // Corong lead-in miring di mulut atas Z=64.5..66.7 agar visor masuk super mulus
                translate([sx0, y_slot_c, base_h - 1.8])
                    hull() {
                        translate([0, -rail_slot_w/2, 0]) cube([sx_w, rail_slot_w, 0.2]);
                        translate([0, -rail_slot_w/2 - 0.65, 2.0]) cube([sx_w, rail_slot_w + 1.3, 0.2]);
                    }
            }
        }

        // 3. TAKIK LANTAI RAPI DI BAWAH HEX (Hanya di Bukaan Tengah X = 18.2..38.2 agar Bawah Pipi 8mm Solid!)
        translate([sol_win_x0 + 1.0, gas_y0 - 1, -1])
            rounded_box((sol_win_x1 - sol_win_x0) - 2.0, (floor_relief_y - gas_y0) + 1, sol_floor_t + 2, 2.5);
        translate([sol_win_x0 + 1.0, box_d - floor_relief_y, -1])
            rounded_box((sol_win_x1 - sol_win_x0) - 2.0, (floor_relief_y - gas_y0) + 1, sol_floor_t + 2, 2.5);
        
        // 4. Lubang 2 Baut L M5 Solenoid Diagonal (Ø 5.40 mm Slot + Ceruk Kepala Silindris dK 9.40 mm x 2.00 mm!)
        // Lantai solenoid dipertebal 4.50 mm -> ceruk 2.00 mm menyisakan 2.50 mm dinding jepit solid,
        // sisa tinggi kepala k=5.0 mm menonjol 3.0 mm (1.5 mm mengambang + 1.5 mm ceruk pada braket!)
        translate([sol_cx, sol_cy, 0]) {
            // Lubang 1: Kiri Belakang (-X, +Y)
            translate([-sol_hole_dx/2, sol_hole_dy/2, 0]) {
                hull() {
                    translate([0, 0, -1]) cylinder(d=sol_hole_dia, h=sol_floor_t + 8);
                    translate([0, 1.0, -1]) cylinder(d=sol_hole_dia, h=sol_floor_t + 8);
                }
                hull() {
                    translate([0, 0, -0.5]) cylinder(d=sol_shcs_dk, h=sol_shcs_box_rec + 0.5);
                    translate([0, 1.0, -0.5]) cylinder(d=sol_shcs_dk, h=sol_shcs_box_rec + 0.5);
                }
            }
            // Lubang 2: Kanan Depan (+X, -Y)
            translate([sol_hole_dx/2, -sol_hole_dy/2, 0]) {
                hull() {
                    translate([0, 0, -1]) cylinder(d=sol_hole_dia, h=sol_floor_t + 8);
                    translate([0, -1.0, -1]) cylinder(d=sol_hole_dia, h=sol_floor_t + 8);
                }
                hull() {
                    translate([0, 0, -0.5]) cylinder(d=sol_shcs_dk, h=sol_shcs_box_rec + 0.5);
                    translate([0, -1.0, -0.5]) cylinder(d=sol_shcs_dk, h=sol_shcs_box_rec + 0.5);
                }
            }
        }
        
        // 5. Lubang Pilot Sekrup M3 (Ø 2.8 mm x Dalam 12.5 mm) di 4 Tiang Spacer PCB (X=62.0/130.0, Y=15.10/72.90 mm)
        for (sx = [0, pcb_mount_dx]) {
            for (sy = [0, pcb_mount_dy]) {
                translate([pcb_x0 + pcb_hole_off_x + sx, pcb_y0 + pcb_hole_off_y + sy, floor_t + pcb_post_h - 12.5]) {
                    cylinder(d=screw_m3_pilot, h=13.5);
                    // Chamfer pemandu mulut sekrup di pucuk spacer
                    translate([0, 0, 11.8])
                        cylinder(d1=screw_m3_pilot, d2=3.6, h=1.0);
                }
            }
        }

        // 6. Lubang Soket Barel DC 12V (M8x1 Double-Flat Anti-Putar) di Dinding Samping Kanan (+X = 165.0 mm, eks lokasi Override lama)
        translate([box_w - wall_t, dc_jack_y, dc_jack_z]) {
            rotate([0, 90, 0]) {
                // Lubang tembus M8x1 dengan 2 bidang rata atas-bawah (7.45 mm) anti-putar & bebas support
                intersection() {
                    translate([0, 0, -1.5])
                        cylinder(d=dc_jack_dia, h=wall_t + 3.0);
                    translate([0, 0, wall_t/2])
                        cube([dc_jack_flat, dc_jack_dia + 2.0, wall_t + 4.0], center=true);
                }
                // Ceruk tipis penuntun kepala soket Ø 10.0 mm di permukaan luar +X = 165.0 (sedalam 0.35 mm)
                translate([0, 0, wall_t - 0.35])
                    cylinder(d=dc_flange_dia + 0.5, h=1.35);
            }
        }
        // Label "12V DC" Debossed 0.6 mm di Atas Soket Barel pada Dinding Samping Kanan (+X = 165.0)
        translate([box_w - 0.6, dc_jack_y, dc_jack_z + 9.2])
            rotate([90, 0, 90])
            linear_extrude(height = 1.0)
            text("12V DC", size=2.5, font="Arial:style=Bold", halign="center", valign="center");

        // 7. Lubang Soket Aviation Plug 3-Pin 12mm (GX12-3 PnP Sensor Gas) di Kiri Soket 12V DC Dinding Depan (-Y)
        // Dilengkapi bidang rata D-flat anti-putar (12.35 x 11.45 mm) yang presisi & 100% bebas support!
        translate([gx12_x, 0, gx12_z]) {
            rotate([-90, 0, 0]) {
                intersection() {
                    translate([0, 0, -1.5])
                        cylinder(d=gx12_dia, h=wall_t + 3.0);
                    translate([0, 0, wall_t/2])
                        cube([gx12_dia + 2.0, gx12_flat, wall_t + 4.0], center=true);
                }
                // Ceruk tipis penuntun bahu heksagonal/flange GX12-3 (Ø 15.5 mm sedalam 0.35 mm)
                translate([0, 0, -1.0])
                    cylinder(d=gx12_flange_dia + 0.4, h=1.35);
            }
        }
        // Label "SENSOR" Debossed di Atas Soket Aviation Plug GX12-3 (Sejajar Z dengan "12V DC")
        translate([gx12_x, 0.6, gx12_z + 9.2])
            rotate([90, 0, 0])
            linear_extrude(height = 1.0)
            text("SENSOR", size=2.5, font="Arial:style=Bold", halign="center", valign="center");

        // 8. Celah Kabel Koil Solenoid di Sekat Pemisah (mengikuti lantai selenoid 4.50 mm -> pusat grommet Z = 36.10 mm!)
        sol_cable_cz = sol_floor_t + sol_block_z + sol_neck_h + sol_coil_h - sol_cable_from_top; // Z = 36.10 mm
        translate([partition_x - 1, sol_cy, 0]) {
            hull() {
                translate([0, 0, sol_cable_cz])
                    rotate([0, 90, 0])
                    cylinder(d=sol_slot_w, h=partition_t + 2);
                translate([0, -sol_slot_w/2, base_h + 1])
                    cube([partition_t + 2, sol_slot_w, 1.0]);
            }
        }
            
        // 9. Ventilasi Drain Gas Lantai di Bawah Solenoid (menembus lantai 4.50 mm)
        for (vy = [-15.0, 15.0]) {
            translate([sol_cx, sol_cy + vy, -1])
                cylinder(d=6.5, h=sol_floor_t + 3);
        }
        
        // 10. 4 Soket Pengepas Tirus Tertutup di Alas Bawah (Pembagi Beban Geser, Anti-Nyangkut!)
        // Boks cukup diangkat/ditaruh lurus (±Z), tidak ada kait bawah yang menyangkut saat dicopot!
        for (p = shear_pins) {
            translate([p[0], p[1], -0.3])
                tapered_shear_lug(bw=7.4, bd=11.2, tw=5.0, td=8.8, h=shear_pin_h + 0.7);
        }

        // 11. 2 Ceruk Klep Ngetrep di Dinding Samping Kiri & Kanan (Dasar 90° Positif + Atap 45° Zero-Support)
        for (side = [-1, 1]) {
            sx_outer = (side == -1) ? 0 : box_w;
            sx_inner = (side == -1) ? 1.3 : (box_w - 1.3);
            hull() {
                // Dasar 90° horizontal pada Z=3.5mm menahan tarikan keluar secara mekanis positif!
                translate([side == -1 ? -0.5 : sx_inner, side_klep_y0, side_klep_z0])
                    cube([1.8, side_klep_y1 - side_klep_y0, (side_klep_z1 - side_klep_z0) - 1.3]);
                // Atap miring 45° ke tepi luar pada Z=10.3mm (cetak tanpa support)
                translate([side == -1 ? -0.5 : sx_outer - 0.1, side_klep_y0, side_klep_z1 - 0.05])
                    cube([0.6, side_klep_y1 - side_klep_y0, 0.05]);
            }
        }

        // 12. Lubang Sakelar Push Button 12.30 mm ("OVERRIDE / MUTE") di Dinding Belakang (+Y = 88.0 mm, Berseberangan Dinding GX12-3!)
        // Dilengkapi puncak teardrop 45° anti-support & chamfer bibir luar rapi (bebas dari RTC DS3231 & soket JST PCB!)
        translate([btn_rear_x, box_d - wall_t - 1.5, btn_rear_z]) {
            rotate([-90, 0, 0]) {
                cylinder(d=btn_hole_dia, h=wall_t + 3.0);
                // Puncak teardrop 45° di titik atas (-Y pada sistem rotasi = +Z dunia) agar cetak 100% bebas support
                hull() {
                    cylinder(d=btn_hole_dia, h=wall_t + 3.0);
                    translate([0, -btn_hole_dia/2 - 0.5, 0])
                        cylinder(d=1.2, h=wall_t + 3.0);
                }
                // Chamfer bibir luar dinding belakang (Y = 87.0 .. 88.4)
                translate([0, 0, wall_t + 0.5])
                    cylinder(d1=btn_hole_dia, d2=btn_hole_dia + 3.2, h=1.4);
            }
        }
        // Label "OVERRIDE" Debossed 0.6 mm di Dinding Belakang (+Y = 88.0) di Atas Tombol (Z = 55.2 mm)
        translate([btn_rear_x, box_d - 0.6, btn_rear_z + 10.2])
            rotate([90, 0, 180])
            linear_extrude(height = 1.0)
            text("OVERRIDE", size=2.5, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// ==============================================================================
// 8. MODUL: TUTUP ATAS (TOP LID ENCLOSURE - INTEGRATED OLED CRADLE)
// ==============================================================================
module sigas_lid_y_nepel() {
    ceiling_z = lid_h - lid_top_t; // Z = 18.5 - 3 = 15.5 mm
    cradle_wall_t = 1.8;
    cradle_h = 4.2;
    visor_leg_drop   = base_h - (rail_z0 + 0.3);    // Bilah slide & lidah ngetrep turun ke Z_asm = 26.1 mm (masuk celah Z=25.8..27.8!)
    visor_outer_drop = base_h - (cheek_top_z + 0.2); // Muka luar visor turun rapat ke Z_asm = 28.0 mm (0.2 mm gap aman atas pipi 8mm!)
    visor_clr        = 0.22; // Celah slip-fit mulus pada saluran rel & jendela
    tongue_t         = rail_slot_w - 0.40; // 1.60 mm meluncur & ngetrep mulus di celah 2.00 mm tanpa lock!
    
    difference() {
        union() {
            // A. Cangkang Dinding & Plafon Tutup Atas (Mengikuti profil bertingkat Bodi Bawah!)
            difference() {
                stepped_enclosure_shell(lid_h, 0);
                
                // Rongga Ruang Kiri (Koil Solenoid 41.8mm, Y = 22.0..66.0)
                translate([wall_t, gas_y0 + wall_t, -2])
                    cube([gas_bay_w, (gas_y1 - gas_y0) - 2*wall_t, ceiling_z + 2]);
                    
                // Rongga Ruang Kanan (Elektronik)
                translate([partition_x + partition_t, wall_t, -2])
                    rounded_box(elec_bay_w, box_d - 2*wall_t, ceiling_z + 2, corner_r - 1.5);
            }
            
            // B. 4 Tiang Sudut Solid di Tutup (Lid Bosses)
            for (p = box_bosses) {
                translate([p[0], p[1], 0])
                    cylinder(d=boss_od, h=lid_h);
                // Pin Pemandu Menonjol Masuk ke Bodi Bawah
                translate([p[0], p[1], -interlock_h])
                    cylinder(d=interlock_pin_d, h=interlock_h + 0.1);
            }
            
            // C. Visor Pelindung Koil Slide Mulus + Lidah Ngetrep pada Sisi Atas Pipi 8.0 mm (Bebas Lock!)
            // Bagian bahu kiri/kanan (X=12.4..17.2 & 39.2..44.0) menurunkan lidah 1.60 mm ke dalam celah ngetrep pipi 8mm!
            for (end_sign = [-1, 1]) {
                y_face_out = (end_sign == -1) ? gas_y0 : (gas_y1 - wall_t + 0.22);
                y_tongue   = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + 0.20) : (gas_y1 - rail_front_lip_t - 0.20 - tongue_t);
                center_x0  = wrench_x0 + rail_lip_in_x + visor_clr; // 12.62 mm
                center_w   = (wrench_x1 - wrench_x0) - 2*(rail_lip_in_x + visor_clr); // 31.16 mm

                union() {
                    // 1. Badan Utama Visor Tengah (Sejajar muka luar Y=19.0 / Y=69.0 turun hingga Z_asm = 28.0 mm)
                    difference() {
                        translate([center_x0, y_face_out, -visor_outer_drop])
                            cube([center_w, wall_t - 0.22, visor_outer_drop + 0.5]);
                        // Potongan Arch Trapesium 45° pas bukaan 24.0 mm & turun 3.45 mm (Z_asm = 24.55 .. 26.35 mm, aman di atas hex 23.79 mm!)
                        translate([sol_cx, y_face_out + wall_t/2, -visor_outer_drop - 0.1])
                            hull() {
                                translate([0, 0, 1.9]) cube([20.4, wall_t + 2, 0.2], center=true);
                                translate([0, 0, -0.5]) cube([24.0, wall_t + 2, 0.2], center=true);
                            }
                    }
                    // 2. Bilah Lidah Slide Vertikal Kiri & Kanan (masuk penuh saluran C-channel X = 9.3..12.6 & 43.8..47.1)
                    for (lr = [-1, 1]) {
                        tx0 = (lr == -1) ? (wrench_x0 + 0.10) : (wrench_x1 - rail_lip_in_x - 1.5);
                        tw  = rail_lip_in_x + 1.40;
                        // Batang utama bilah pemandu solid
                        translate([tx0, y_tongue, -visor_leg_drop + 2.2])
                            cube([tw, tongue_t, visor_leg_drop - 1.7]);
                        // Ujung pemandu tirus 45° di dasar bilah (-visor_leg_drop .. +2.2) agar mudah masuk saluran C-channel
                        hull() {
                            translate([tx0, y_tongue, -visor_leg_drop + 2.2])
                                cube([tw, tongue_t, 0.2]);
                            translate([tx0 + 0.4, y_tongue + 0.35, -visor_leg_drop])
                                cube([tw - 0.8, tongue_t - 0.70, 0.2]);
                        }
                        // 3. Lidah Ngetrep Horizontal (Z_asm = 26.1..28.2 mm) masuk mengunci ke celah di atas pipi 8.0 mm baru!
                        lap_tx0 = (lr == -1) ? (wrench_x0 + rail_lip_in_x - 0.1) : (sol_win_x1 + 0.15);
                        lap_tw  = (cheek_ext_w - rail_lip_in_x) - 0.05;
                        translate([lap_tx0, y_tongue, -visor_leg_drop + 0.6])
                            cube([lap_tw, tongue_t, (visor_leg_drop - visor_outer_drop) + 0.3]);
                        // Ujung chamfer 0.6 mm anti-nyangkut saat ngetrep masuk celah
                        hull() {
                            translate([lap_tx0, y_tongue, -visor_leg_drop + 0.6])
                                cube([lap_tw, tongue_t, 0.15]);
                            translate([lap_tx0 + 0.15, y_tongue + 0.25, -visor_leg_drop])
                                cube([lap_tw - 0.30, tongue_t - 0.50, 0.15]);
                        }
                    }
                }
            }
            
            // D. Dinding Penahan Kantong OLED 0.96" (No-Screw Snap-Fit Under-Lid Cradle)
            // Mengelilingi rongga PCB OLED 28.20 x 28.70 mm (untuk fisik PCB 27.30 x 27.80 mm sesuai drawing teknis)
            translate([oled_cx, oled_cy, ceiling_z - oled_cradle_h]) {
                difference() {
                    // Blok luar cradle (tinggi oled_cradle_h = 4.80 mm)
                    translate([-(oled_pocket_w/2 + cradle_wall_t), -(oled_pocket_h/2 + cradle_wall_t), 0])
                        rounded_box(oled_pocket_w + 2*cradle_wall_t, oled_pocket_h + 2*cradle_wall_t, oled_cradle_h + 0.5, 2.0);
                        
                    // Rongga dalam tempat masuk PCB OLED dari bawah
                    translate([-oled_pocket_w/2, -oled_pocket_h/2, -0.5])
                        cube([oled_pocket_w, oled_pocket_h, oled_cradle_h + 1.0]);
                }
            }
            
            // E. Dudukan Ngetrep Buzzer Sirine Industrial di ATAS Tutup (Ø 22.7 mm, Dinding Dalam 9.50 mm, Kuping ±X)
            translate([buzzer_cx, buzzer_cy, ceiling_z - buzzer_cradle_h]) {
                difference() {
                    union() {
                        // Kerah silinder luar penampung bodi buzzer (tinggi 9.50 mm)
                        cylinder(d=buzzer_cradle_od, h=buzzer_cradle_h + 0.1);
                        // 2 Tiang Baut Kuping Buzzer orientasi horizontal ±X (Pitch 29.8 mm)
                        for (ex = [-buzzer_ear_pitch/2, buzzer_ear_pitch/2]) {
                            translate([ex, 0, 0])
                                cylinder(d=6.5, h=buzzer_cradle_h + 0.1);
                        }
                    }
                    // Rongga silinder bodi buzzer (Dia 23.2 mm ngetrep pas)
                    translate([0, 0, -0.5])
                        cylinder(d=buzzer_cradle_id, h=buzzer_cradle_h + 1.0);
                        
                    // Celah jalur kabel buzzer (Wire exit notch mengarah -Y menuju ke ruang PCB)
                    translate([-3.5, -buzzer_cradle_od/2 - 1.0, -0.5])
                        cube([7.0, buzzer_cradle_od/2 + 2.0, buzzer_cradle_h + 1.0]);
                }
            }

            // F. Kotakan Penahan Anti-Putar Rotary Encoder Non-PCB EC11 (Dalam 12.30 x 12.30 mm, Tinggi 4.00 mm)
            // Dinding ke-2 (ky_pcb_w) dihapus total sesuai ukuran jangka sorong bodi bare encoder 12.25 x 12.25 mm
            translate([ky_cx, ky_cy, ceiling_z - ky_wall_h]) {
                difference() {
                    translate([-ky_body_sq/2 - 1.8, -ky_body_sq/2 - 1.8, 0])
                        rounded_box(ky_body_sq + 3.6, ky_body_sq + 3.6, ky_wall_h + 0.1, 1.5);
                    translate([-ky_body_sq/2, -ky_body_sq/2, -0.5])
                        cube([ky_body_sq, ky_body_sq, ky_wall_h + 1.5]);
                }
            }

            // G. Dudukan & Pengunci Sensor Suhu DHT22 Rata Atas / Flush (Integrated Under-Lid DHT22 Cradle)
            // Kisi depan duduk FLUSH rata permukaan luar Z = lid_h (18.50 mm)!
            // Dibangun langsung sebagai U-cradle konstruktif (dinding kiri, kanan & atas saja; sisi bawah -Y 100% kosongan blong
            // tanpa operasi potong koplanar sehingga bebas artefak z-fighting di preview F5 maupun hasil cetak STL!).
            translate([dht_cx, dht_cy, 0]) {
                dht_wall_t = 1.8;
                dht_cradle_bot = lid_h - dht_depth - 1.10;   // Z = 18.50 - 7.80 - 1.10 = 9.60 mm
                dht_tab_seat_z = lid_h - dht_front_step;     // Z = 18.50 - 5.80 = 12.70 mm
                dht_wall_h     = (ceiling_z + 0.5) - dht_cradle_bot;
                // 1. Dinding Kiri (-X) & Kanan (+X) tepat sepanjang tepi bodi hingga kuping atas (Y = -10.20 .. +15.85)
                translate([-(dht_pocket_w/2 + dht_wall_t), -dht_pocket_h/2, dht_cradle_bot])
                    cube([dht_wall_t, dht_pocket_h + dht_tab_l + 0.05, dht_wall_h]);
                translate([dht_pocket_w/2, -dht_pocket_h/2, dht_cradle_bot])
                    cube([dht_wall_t, dht_pocket_h + dht_tab_l + 0.05, dht_wall_h]);
                // 2. Dinding Atas (+Y = +15.80 .. +17.60 mm) bersudut luar membulat R1.5
                hull() {
                    translate([-(dht_pocket_w/2 + dht_wall_t), dht_pocket_h/2 + dht_tab_l, dht_cradle_bot])
                        cube([dht_pocket_w + 2*dht_wall_t, 0.3, dht_wall_h]);
                    for (sx = [-1, 1]) {
                        translate([sx * (dht_pocket_w/2 + dht_wall_t - 1.5), dht_pocket_h/2 + dht_tab_l + dht_wall_t - 1.5, dht_cradle_bot])
                            cylinder(r=1.5, h=dht_wall_h);
                    }
                }
                // 3. Shelf penyangga kuping baut (+Y = +10.2 .. +15.8 mm) turun dari plafon ke Z = 12.70 mm
                translate([-dht_pocket_w/2 - 0.1, dht_pocket_h/2, dht_tab_seat_z])
                    cube([dht_pocket_w + 0.2, dht_tab_l + 0.1, (ceiling_z + 0.2) - dht_tab_seat_z]);
                // 4. Dua tonjolan snap-fit 45° di dinding kiri-kanan mengunci belakang bodi (tepat di bawah Z = 10.70 mm)
                for (side = [-1, 1]) {
                    for (py = [-5.0, 5.0]) {
                        translate([side * dht_pocket_w/2, py, lid_h - dht_depth - 0.55])
                            rotate([90, 0, 0])
                            linear_extrude(height = 5.0, center = true)
                            polygon([[0, -0.45], [-side * 0.40, 0], [0, 0.45]]);
                    }
                }
            }
        }
        
        // --- PROSES PEMOTONGAN LUBANG PADA TUTUP ---
        
        // 1. 4 Lubang Baut Tembus Sudut M3 Countersunk (Konsentris Sudut Bertingkat)
        for (p = box_bosses) {
            translate([p[0], p[1], -interlock_h - 2])
                cylinder(d=screw_m3_clear, h=lid_h + interlock_h + 6);
            translate([p[0], p[1], lid_h - 3.0])
                cylinder(d=screw_m3_head, h=4.0);
        }
        
        // 3. Jendela Layar Aktif OLED 0.96" GME12864-10 + Ceruk Kaca + Relief 4-Pin & Ekor FPC Bawah
        // a. Bukaan jendela aktif layar (23.60 x 12.40 mm) sejajar tepat di Y = oled_win_cy (38.0 mm, sebaris DHT22 & Encoder!)
        translate([oled_cx, oled_win_cy, lid_h/2])
            cube([oled_win_w, oled_win_h, lid_h * 3], center=true);
        // b. Ceruk relief panel kaca + COF OLED (27.30 x 19.90 x 1.75 mm masuk plafon agar kaca tak tertekan!)
        translate([oled_cx, oled_cy + oled_glass_off_y, ceiling_z + oled_glass_rel_z/2 - 0.1])
            cube([oled_glass_pkt_w, oled_glass_pkt_h, oled_glass_rel_z + 0.2], center=true);
        // c. Alur relief tonjolan solder 4-pin header di sisi +Y (pusat 2.00 mm dari tepi atas PCB -> +11.50 mm)
        translate([oled_cx, oled_cy + oled_pcb_h/2 - 2.00, ceiling_z + 0.85])
            cube([13.00, 3.80, 1.90], center=true);
        // d. Ceruk relief ekor pita flex/FPC terlipat di tepi bawah -Y (menjorok hingga -12.41 mm dari pusat PCB)
        translate([oled_cx, oled_cy - oled_pcb_h/2 + 2.00, ceiling_z + 0.55])
            cube([15.00, 3.20, 1.30], center=true);
            
        // 4. Jendela Snap-Fit Tembus di Dinding Kiri & Kanan Cradle untuk Mengunci Back Clamp OLED (Tanpa Baut!)
        translate([oled_cx, oled_cy, ceiling_z - 4.00]) {
            for (sx = [-oled_pocket_w/2 - cradle_wall_t/2, oled_pocket_w/2 + cradle_wall_t/2]) {
                translate([sx, 0, 1.15])
                    cube([cradle_wall_t + 1.2, 15.0, 2.30], center=true);
            }
        }
        
        // 5. Lubang Poros Drat M7 Modul Rotary Encoder Bare EC11 (Ø 7.30 mm)
        translate([ky_cx, ky_cy, 0]) {
            translate([0, 0, -2])
                cylinder(d=ky_bush_dia, h=lid_h + 10);
            // Ceruk tipis 0.5 mm di plafon dalam (Ø 10.5 mm -> aman di dalam kotakan 12.30 x 12.30 mm!)
            translate([0, 0, ceiling_z - 0.5])
                cylinder(d=10.5, h=1.0);
        }
        
        // 6. Kisi Akustik Buzzer Sirine Industri (Ø 22.7 mm pada X = buzzer_cx, Y = buzzer_cy)
        translate([buzzer_cx, buzzer_cy, -2]) {
            // Lubang suara utama tengah (Dia 6.0 mm)
            cylinder(d=6.0, h=lid_h + 10);
            // 6 Lubang suara melingkar konsentris (Dia 2.8 mm pada radius 6.5 mm)
            for (a = [0:60:300]) {
                rotate([0, 0, a])
                translate([6.5, 0, 0])
                    cylinder(d=buzzer_dia, h=lid_h + 10);
            }
        }
        
        // Lubang Pilot 2 Baut M2/M2.5 Kuping Buzzer (Pitch 29.8 mm sejajar sumbu ±X, berhenti aman 2.0 mm di bawah top lid!)
        for (ex = [-buzzer_ear_pitch/2, buzzer_ear_pitch/2]) {
            translate([buzzer_cx + ex, buzzer_cy, ceiling_z - buzzer_cradle_h - 1])
                cylinder(d=2.0, h=buzzer_cradle_h + 2.0);
        }
        
        // 7. Kisi Konveksi Panas Koil Solenoid di Bagian Atas Kiri (Di atas koil 41.8mm)
        for (lx = [-16 : 8 : 16]) {
            translate([sol_cx + lx, sol_cy - 12, -2])
                cube([3.0, 24.0, lid_h + 10]);
        }
        
        // 8. Teks "SIGAS" Debossed 0.8mm di Bawah Jendela OLED
        translate([oled_cx, 10.5, lid_h - 0.8])
            linear_extrude(height = 1.0)
            text("SIGAS", size=6.2, font="Arial:style=Bold", halign="center", valign="center");
            
        // 9. Label Kenop Kontrol UI Universal: "CONTROL" di Atas Kenop (Y=54.5 bebas bayangan kenop 16.5mm) & "↺  OK  ↻" di Bawah (sejajar DHT22 Y=23.0!)
        translate([ky_cx, ky_cy + 16.5, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("CONTROL", size=2.4, font="Arial:style=Bold", halign="center", valign="center");
        translate([ky_cx, ky_cy - 15.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("OK", size=2.5, font="Arial:style=Bold", halign="center", valign="center");
        translate([ky_cx - 6.6, ky_cy - 15.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            rot_arrow_2d(cw = false);
        translate([ky_cx + 6.6, ky_cy - 15.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            rot_arrow_2d(cw = true);

        // 10. Jendela Tembus Penuh Rata Atas (Flush Z=lid_h) & Kantong Dudukan Sensor Suhu DHT22
        translate([dht_cx, dht_cy, 0]) {
            // a. Potongan tembus penuh 15.70 x 20.40 mm sampai permukaan luar Z = lid_h (kisi DHT22 RATA tutup!)
            translate([0, 0, lid_h/2])
                cube([dht_win_w, dht_win_h, lid_h * 3], center=true);
            // b. Lubang baut pilot M2.5/M3 pada shelf kuping DHT22 (kedalaman berhenti di Z = 17.0 mm, aman 1.5 mm di bawah atap!)
            translate([0, dht_pocket_h/2 + 2.27, (lid_h - dht_front_step) - 0.5])
                cylinder(d=2.2, h=(lid_h - 1.50) - ((lid_h - dht_front_step) - 0.5));
        }

        // 11. Label Teks "DHT22" Debossed 0.6mm di Bawah Jendela DHT22 (sejajar baseline TIMER MASAK)
        translate([dht_cx, dht_cy - 15.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("DHT22", size=2.4, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// ==============================================================================
// 9. MODUL: TUTUP BELAKANG PENAHAN OLED (OLED BACK CLAMP COVER - SNAP-FIT NO SCREWS)
// ==============================================================================
module sigas_oled_back_cover() {
    clamp_w = oled_pocket_w - 0.50; // 27.70 mm (clearance 0.25mm per sisi)
    clamp_h = oled_pocket_h - 0.50; // 28.20 mm
    clamp_t = 2.20;                 // Tebal plat utama penutup
    pad_h   = 0.40;                 // Bantalan penekan bingkai tepi FR4 PCB (aman bebas komponen SMD belakang!)
    
    difference() {
        union() {
            // 1. Plat Utama Penekan PCB OLED (halus rata pada alas cetak Z = 0)
            rounded_box(clamp_w, clamp_h, clamp_t, 1.5);
            
            // 2. Rel Bantalan Tepi Penekan (+Z = clamp_t .. clamp_t + pad_h) — Hanya menekan bingkai sudut/tepi FR4 PCB!
            // Bantalan sudut bawah (-Y) kiri & kanan (bebas area solder pita flex FPC bawah tengah!)
            translate([3.2, 0.8, clamp_t - 0.1])
                cube([5.5, 2.4, pad_h + 0.1]);
            translate([clamp_w - 8.7, 0.8, clamp_t - 0.1])
                cube([5.5, 2.4, pad_h + 0.1]);
            // Tepi kiri & kanan (bebas dari celah pegas snap clip)
            translate([3.2, 3.0, clamp_t - 0.1])
                cube([2.2, clamp_h - 4.2, pad_h + 0.1]);
            translate([clamp_w - 5.4, 3.0, clamp_t - 0.1])
                cube([2.2, clamp_h - 4.2, pad_h + 0.1]);
            // Bantalan sudut atas (+Y) kiri & kanan celah pin header 4-pin
            translate([3.2, clamp_h - 3.0, clamp_t - 0.1])
                cube([3.0, 2.2, pad_h + 0.1]);
            translate([clamp_w - 6.2, clamp_h - 3.0, clamp_t - 0.1])
                cube([3.0, 2.2, pad_h + 0.1]);

            // 3. Sepasang Gigi Kait Snap-Fit Elastis Simetris di Kiri (-X) & Kanan (+X) dengan Chamfer Masuk
            for (side = [-1, 1]) {
                x_in  = (side == -1) ? 0.0 : (clamp_w - 0.30);
                x_tip = (side == -1) ? -0.75 : (clamp_w + 0.10);
                translate([0, clamp_h/2 - 6.0, 0])
                    hull() {
                        translate([x_in, 0.5, 0.30])
                            cube([0.30, 11.0, 1.50]);
                        translate([x_tip, 1.0, 0.55])
                            cube([0.65, 10.0, 0.90]);
                    }
            }
        }
        
        // 1. JENDELA CELAH PIN HEADER 4-PIN OLED (VCC, GND, SCL, SDA) — Terbuka Penuh di Sisi +Y
        translate([clamp_w/2 - 7.5, clamp_h - 8.5, -1])
            cube([15.0, 10.0, clamp_t + pad_h + 3]);
            
        // 2. Celah Pegas Lentur Snap Clip di Kiri & Kanan (Membentuk Lengan Pegas 1.25 mm x 16.0 mm Elastis)
        for (sx = [1.25, clamp_w - 2.40]) {
            translate([sx, clamp_h/2 - 8.0, -1])
                cube([1.15, 16.0, clamp_t + pad_h + 3]);
        }
        
        // 3. Alur Grip Jari Tipis di Sisi Bawah Luar (Debossed 0.4 mm bebas support)
        for (gy = [5.5 : 3.5 : clamp_h - 11.5]) {
            translate([5.0, gy, -0.2])
                cube([clamp_w - 10.0, 1.2, 0.6]);
        }
    }
}

// ==============================================================================
// 10. MODUL: BRAKET TUNGGAL UNIVERSAL (LANTAI SUCTION CUP & DINDING / KAYU)
// ==============================================================================
module sigas_universal_bracket() {
    // Panjang pelat lantai mengikuti kontur bertingkat boks (Ruang Gas Y=19..69, PCB Y=0..88)
    x_outer_L = -cradle_tol - cradle_wall;
    x_outer_R = box_w + cradle_tol + cradle_wall;

    union() {
        difference() {
            union() {
                // A & B. Pelat Punggung 5.0 mm + Dinding Cradle Keliling Bertingkat 4.5 mm x Tinggi 16.5 mm
                stepped_enclosure_shell(cradle_wall_h, cradle_tol + cradle_wall);

                // C. 4 Kuping Sayap Outrigger Tebal 3.5 mm (Pasang Suction Cup Lantai ATAU Sekrup Dinding)
                for (side = [-1, 1]) {
                    wx_stud = (side == -1) ? -wing_stud_offset : (box_w + wing_stud_offset);
                    wx_join = (side == -1) ? (x_outer_L + cradle_wall/2) : (x_outer_R - cradle_wall/2);
                    wy_list = (side == -1) ? wing_y_L : wing_y_R;
                    hub_dia = (side == -1) ? 18.4 : 26.0;
                    for (wy = wy_list) {
                        hull() {
                            translate([wx_stud, wy, 0]) cylinder(r=wing_pad_r, h=wing_t);
                            translate([wx_join, wy, 0]) cylinder(d=hub_dia, h=wing_t);
                        }
                    }
                }

                // D. 8 Rusuk Segitiga Penopang Sayap (Flanking Buttress Gussets) Anti-Patah / Anti-Lentur
                // Masuk penuh ke dinding cradle lalu dipotong bersih mengikuti kontur rongga dalam agar nol ujung menggantung!
                for (side = [-1, 1]) {
                    gx_in   = (side == -1) ? -2.0 : (box_w - 0.5);
                    gx_in_w = (side == -1) ? 7.5 : 5.0;
                    gx_out  = (side == -1) ? (-wing_stud_offset - 2.0) : (box_w + wing_stud_offset - 1.0);
                    gy_list = (side == -1) ? gusset_y_L : gusset_y_R;
                    gw      = (side == -1) ? 2.5 : 3.0;
                    for (gy = gy_list) {
                        hull() {
                            // Tumpuan tinggi menyatu ke dinding cradle 16.5 mm (akan dirapikan rata rongga oleh difference utama)
                            translate([gx_in, gy, wing_t - 0.5])
                                cube([gx_in_w, gw, cradle_wall_h - wing_t + 0.5]);
                            // Landasan miring lebar ke sayap 3.5 mm
                            translate([gx_out, gy, 0])
                                cube([3.0, gw, wing_t]);
                        }
                    }
                }
            }

            // --- PEMOTONGAN RONGGA BOKS, BUKAAN SELANG/HEX, CELAH JARI MULUS, & LUBANG BAUT ---

            // 0. Rongga Dalam Cradle Pas Kontur Bertingkat Boks (Sekaligus Merapikan Sisi Dalam Semua Rusuk Gusset)
            translate([0, 0, cradle_floor_t])
                stepped_enclosure_shell(cradle_wall_h + 6, cradle_tol);

        // 1. Bukaan Zona Hex & Selang Gas Depan (-Y) & Belakang (+Y) Mengikuti Bukaan Rapat 24.0 mm (X = 15.7 .. 40.7 mm)
        // Di atas elevasi parit solenoid (Z >= 3.5 mm), potongan dilebihkan 0.5 mm melewati 22.8/65.2 agar 100% bebas artefak coplanar F5!
        translate([sol_win_x0 - 0.5, -cradle_tol - cradle_wall - 1, -1]) {
            cube([(sol_win_x1 - sol_win_x0) + 1.0, floor_relief_y + cradle_tol + cradle_wall + 1, cradle_base_t + 1.0]);
            translate([0, 0, cradle_base_t + 0.99])
                cube([(sol_win_x1 - sol_win_x0) + 1.0, floor_relief_y + cradle_tol + cradle_wall + 1.5, cradle_wall_h + 8]);
        }
        translate([sol_win_x0 - 0.5, box_d - floor_relief_y, -1]) {
            cube([(sol_win_x1 - sol_win_x0) + 1.0, floor_relief_y + cradle_tol + cradle_wall + 1, cradle_base_t + 1.0]);
            translate([0, -0.5, cradle_base_t + 0.99])
                cube([(sol_win_x1 - sol_win_x0) + 1.0, floor_relief_y + cradle_tol + cradle_wall + 1.5, cradle_wall_h + 8]);
        }

        // 3. Rendahkan Dinding Samping Lurus di Antara Rusuk & Sudut Radius agar Jari Bebas Memutar Mur Ø 13 mm
        // Berhenti tepat di batas tangen sudut (Y=24 & Y=64 kiri) dan tepat menyentuh tepi rusuk kanan -> NOL sirip tipis / gigitan sudut!
        for (side = [-1, 1]) {
            cx_cut   = (side == -1) ? (x_outer_L - 1) : (box_w + cradle_tol - 0.5);
            y_ranges = (side == -1) ? [[24.0, 30.7], [57.3, 64.0]] : [[13.0, 30.2], [57.8, 75.0]];
            for (yr = y_ranges) {
                translate([cx_cut, yr[0], wing_t + 2.8])
                    cube([cradle_wall + 2.0, yr[1] - yr[0], cradle_wall_h + 6]);
            }
        }

        // 4. Bentuk Jendela & Celah Lengan Cantilever Klep Pengunci Samping (Y = 33.2 .. 54.8)
        // Desain anti-patah (stress-relieved): fillet elips R_y=4.00 mm mencapai dinding penuh 4.50 mm di Y=53.60,
        // lalu celah bawah U-radius R0.8 mm berakhir penuh di dalam zona solid Y=53.80..54.60 -> NOL irisan lancip & bebas siku 90°!
        for (side = [-1, 1]) {
            x_in_face = (side == -1) ? -cradle_tol : (box_w + cradle_tol);
            translate([x_in_face, 0, 0]) scale([side, 1, 1]) {
                // A. Celah bawah pemisah dari lantai 5.0 mm (Z = 5.0 .. 6.6 mm) dengan ujung pangkal U-radius R0.8 mm di zona solid Y=53.80..54.60
                hull() {
                    translate([-0.8, 33.2, cradle_floor_t])
                        cube([cradle_wall + 1.8, 20.60, 1.6]); // Datar hingga Y = 53.80
                    translate([-0.8, 53.80, cradle_floor_t + 0.8])
                        rotate([0, 90, 0]) cylinder(r=0.8, h=cradle_wall + 1.8, $fn=28); // Busur penuh di Y=53.80..54.60 (bebas fillet XY!)
                }
                // B. Penipisan lengan pegas tirus (2.05 mm ujung -> 2.75 mm pra-pangkal) + fillet elips R_y=4.00 mm tangen penuh ke 4.50 mm di Y=53.60
                union() {
                    // Bentang lurus tirus (Y = 33.2 .. 49.60)
                    hull() {
                        translate([2.05, 33.2, cradle_floor_t])
                            cube([4.45, 0.2, cradle_wall_h + 6]);
                        translate([2.75, 49.60, cradle_floor_t])
                            cube([3.75, 0.2, cradle_wall_h + 6]);
                    }
                    // Fillet melengkung elips dari tebal 2.75 mm (Y = 49.60) menyapu tangen mulus ke dinding penuh 4.50 mm (Y = 53.60)
                    hull() {
                        translate([2.75, 49.60, cradle_floor_t])
                            cube([3.75, 0.2, cradle_wall_h + 6]);
                        translate([4.50, 49.60, cradle_floor_t])
                            scale([1.75, 4.00, 1]) cylinder(r=1.0, h=cradle_wall_h + 6, $fn=48);
                    }
                }
                // C. Celah vertikal pemisah ujung depan lengan (Y = 33.2 .. 34.6)
                translate([-0.8, 33.2, cradle_floor_t])
                    cube([cradle_wall + 1.8, 1.4, cradle_wall_h + 6]);
            }
        }

            // 5. Parit Ruang Mengambang 1.50 mm (Z = 3.50 .. 5.00 mm) & Ceruk 2 Baut L M5 (Z = 1.85 .. 3.50 mm) di Zona Solenoid
            // Bentang X = 12.2 .. 44.2 mm (simetris di sol_cx=28.2 ± 16.0 mm): lega >1.1 mm dari kepala M5 (13.3..43.1) & menyisakan bahu 1.0 mm di samping pin kiri!
            translate([12.2, floor_relief_y, cradle_base_t])
                cube([32.0, box_d - 2*floor_relief_y, cradle_float_t + 0.5]);
            translate([sol_cx, sol_cy, 0]) {
                translate([-sol_hole_dx/2, sol_hole_dy/2, 0]) {
                    hull() {
                        translate([0, 0, cradle_base_t - sol_shcs_brk_rec])
                            cylinder(d=sol_shcs_dk, h=sol_shcs_brk_rec + 0.6);
                        translate([0, 1.0, cradle_base_t - sol_shcs_brk_rec])
                            cylinder(d=sol_shcs_dk, h=sol_shcs_brk_rec + 0.6);
                    }
                }
                translate([sol_hole_dx/2, -sol_hole_dy/2, 0]) {
                    hull() {
                        translate([0, 0, cradle_base_t - sol_shcs_brk_rec])
                            cylinder(d=sol_shcs_dk, h=sol_shcs_brk_rec + 0.6);
                        translate([0, -1.0, cradle_base_t - sol_shcs_brk_rec])
                            cylinder(d=sol_shcs_dk, h=sol_shcs_brk_rec + 0.6);
                    }
                }
            }

            // 5b. Lubang Terusan Ventilasi Drain Gas di Bawah Solenoid (Ø 6.5 mm menembus plat 3.50 mm parit solenoid)
            for (vy = [-15.0, 15.0]) {
                translate([sol_cx, sol_cy + vy, -1])
                    cylinder(d=6.5, h=cradle_base_t + 2);
            }

            // 6. 4 Lubang Baut M4 Serbaguna pada Kuping Sayap
            // (Untuk 4x Suction Cup Ø 40 mm di Lantai ATAU copot kop & pasang 4x sekrup M4 ke Dinding!)
            for (side = [-1, 1]) {
                wx_stud = (side == -1) ? -wing_stud_offset : (box_w + wing_stud_offset);
                wy_list = (side == -1) ? wing_y_L : wing_y_R;
                for (wy = wy_list) {
                    translate([wx_stud, wy, -1])
                        cylinder(d=suction_stud_dia, h=wing_t + 2);
                }
            }

            // 7. 2 Lubang Sekrup Dinding Tersembunyi Tambahan di Punggung Tengah Braket (Countersunk Rata!)
            for (hx = [72.0, 132.0]) {
                translate([hx, box_d/2, -1])
                    cylinder(d=4.8, h=cradle_floor_t + 2);
                translate([hx, box_d/2, cradle_floor_t - 2.4])
                    cylinder(d1=4.8, d2=9.2, h=2.6);
            }
        }

        // E. 4 Menara Pin Pengepas Tirus Halus dari Lantai Braket (Diletakkan di Luar Rongga #0 agar Tidak Terpotong!)
        // Membagi beban geser X/Y secara merata ke 4 soket tirus alas boks tanpa kait bawah (Straight Drop-In / Lift-Out)!
        for (p = shear_pins) {
            translate([p[0], p[1], cradle_floor_t - 0.4])
                tapered_shear_lug(bw=6.8, bd=10.6, tw=4.4, td=8.2, h=shear_pin_h + 0.4);
        }

        // F. Gigi Klep Pengunci Cepat (45° Ramah Masuk + 65° Kunci Kuat Bawah) & Tuas Tarik Lebar Ber-Fillet Anti-Support
        // Posisi Z mengikuti boks yang duduk pada Z = cradle_floor_t (5.0 mm)!
        for (side = [-1, 1]) {
            x_in_face = (side == -1) ? -cradle_tol : (box_w + cradle_tol);
            translate([x_in_face, 0, 0]) scale([side, 1, 1]) {
                // Ceruk boks berada pada Z_rakit = 5.0 + 3.5 .. 5.0 + 10.3 = 8.5 .. 15.3 mm; arah gigi ke dalam (-t lokal)
                translate([1.0, 36.5, 0])
                    hull() {
                        // Pangkal tertanam solid di dalam lengan pegas (t=1.0 -> aman dalam tirus >=2.05mm): Z = 8.5 .. 14.8 mm
                        translate([0, 0, cradle_floor_t + side_klep_z0])
                            cube([0.2, 12.0, 6.3]);
                        // Puncak gigi masuk 1.25 mm ke ceruk boks: bawah curam ~65° (anti jatuh!), atas landai 45° (auto-klik!)
                        translate([-1.0 - 1.25, 0.8, cradle_floor_t + side_klep_z0 + 0.6])
                            cube([0.2, 10.4, 4.3]);
                    }

                // Tuas Kuping Tarik Jempol Siku-Siku Tegas + Talang Datar 45° Bawah (Y = 35.4 .. 43.4, Opsi 1: Bebas Support & Tajam Bersih!)
                hull() {
                    // Pangkal tertanam solid di dalam lengan pegas (t=1.2..2.2, Y=35.4..43.4, Z=6.7..16.0)
                    translate([1.2, 35.4, cradle_floor_t + 1.7])
                        cube([1.0, 8.0, cradle_wall_h - cradle_floor_t - 2.2]);
                    // Bibir tarik siku-siku tegas (menonjol ke t = 7.50 mm -> 3.0 mm di luar dinding, talang datar 45° bebas support!)
                    translate([7.3, 35.8, cradle_floor_t + 7.1])
                        cube([0.2, 7.2, cradle_wall_h - cradle_floor_t - 7.6]);
                }
            }
        }
    }
}

// ==============================================================================
// 10B. MODUL: KLEM PENGIKAT BELAKANG BUZZER (STANDALONE BUZZER CLAMP BRACKET)
// ==============================================================================
module sigas_buzzer_back_bracket() {
    bracket_t = 2.4;
    difference() {
        union() {
            // Palang pengikat belakang kuping ke kuping
            hull() {
                translate([0, -buzzer_ear_pitch/2, 0]) cylinder(d=7.0, h=bracket_t);
                translate([0,  buzzer_ear_pitch/2, 0]) cylinder(d=7.0, h=bracket_t);
            }
            // Ring penekan bodi buzzer
            cylinder(d=buzzer_body_dia + 1.2, h=bracket_t);
        }
        // Lubang akustik tengah / relief kabel
        translate([0, 0, -1]) cylinder(d=12.0, h=bracket_t + 2);
        
        // 2 Lubang baut M2.5
        for (ey = [-buzzer_ear_pitch/2, buzzer_ear_pitch/2]) {
            translate([0, ey, -1])
                cylinder(d=2.8, h=bracket_t + 2);
        }
    }
}

// ==============================================================================
// 11. VISUALISASI REALISTIS KOMPONEN (MODE = 0)
// ==============================================================================
module solenoid_2w025_assembly_y() {
    coil_z0 = sol_block_z + sol_neck_h; // 19.1 + 3.0 = 22.1 mm dari alas kaki house mur
    // 1. Balok Kuningan 37.1 x 28.55 x 18.1 mm + 2 House Mur Diagonal Menonjol 1.0 mm ke Bawah (Total 19.1 mm)
    color([0.85, 0.72, 0.25]) {
        translate([-sol_block_x/2, -sol_block_y/2, sol_boss_foot_z])
            cube([sol_block_x, sol_block_y, sol_block_body_z]);
        // 2 House Mur Diagonal Bawah (Diagonal 30.8 mm: dY = 23.1 mm, dX = 20.37 mm)
        for (s_sign = [-1, 1]) {
            translate([s_sign * sol_hole_dx/2, -s_sign * sol_hole_dy/2, 0])
                cylinder(d=sol_boss_od, h=sol_block_z);
        }
        // Leher kuningan di bawah koil (3.0 mm)
        translate([0, 0, sol_block_z])
            cylinder(d1=29.0, d2=26.0, h=sol_neck_h + 0.5);
    }
    // 2. Koil Hitam Ø 41.80 x 36.0 mm + Grommet Kabel Bulat Ø 8.5 mm (26.5 mm dari atas tabung koil!)
    cable_cz_local = coil_z0 + sol_coil_h - sol_cable_from_top; // 22.1 + 36.0 - 26.5 = 31.60 mm (Z_world = 34.60 mm)
    color([0.14, 0.14, 0.17]) {
        translate([0, 0, coil_z0])
            cylinder(d=sol_coil_dia, h=sol_coil_h);
        // Karet Grommet Bulat Ø 8.5 mm menonjol dari dinding tabung koil hitam menuju celah sekat 9.2 mm
        translate([sol_coil_dia/2 - 2.5, 0, cable_cz_local])
            rotate([0, 90, 0])
            cylinder(d=sol_cable_dia, h=6.5);
        translate([sol_coil_dia/2 + 2.2, 0, cable_cz_local])
            rotate([0, 90, 0])
            cylinder(d1=sol_cable_dia, d2=6.8, h=2.5);
    }
    // 3. Kabel Merah & Hitam Koil (Keluar dari titik tengah grommet Z_lokal = 31.60 mm)
    color([0.85, 0.15, 0.15])
        translate([sol_coil_dia/2 + 6.5, -1.6, cable_cz_local])
        rotate([0, 90, 0]) cylinder(d=2.0, h=9.0, center=true);
    color([0.12, 0.12, 0.14])
        translate([sol_coil_dia/2 + 6.5, 1.6, cable_cz_local])
        rotate([0, 90, 0]) cylinder(d=2.0, h=9.0, center=true);
    // 4. Ring Atas (~1.0 mm) + Mur Hex & Kubah Bulat Mulus Acorn Nut (Puncak Z_lokal = 75.50 mm!)
    color([0.78, 0.80, 0.84]) {
        translate([0, 0, coil_z0 + sol_coil_h])
            cylinder(d=20.0, h=sol_washer_t);
        translate([0, 0, coil_z0 + sol_coil_h + sol_washer_t]) {
            cylinder(d=14.0, h=6.4, $fn=6);
            translate([0, 0, 6.4]) cylinder(d=11.0, h=4.5, $fn=64);
            translate([0, 0, 10.9]) sphere(d=11.0, $fn=64);
        }
    }
    // 5. Sepasang Nozle Kuningan Ø 13.5 mm x Panjang Duri 23.1 mm (Terpasang pada Drat G1/4" = 12mm)
    for (side = [-1, 1]) {
        translate([0, side * (sol_block_y/2), nepel_center_z - sol_floor_t])
        rotate([side == 1 ? -90 : 90, 0, 0]) {
            color([0.85, 0.72, 0.25]) cylinder(d=nepel_hex_diag, h=nepel_hex_len, $fn=6);
            color([0.90, 0.76, 0.28]) {
                translate([0, 0, nepel_hex_len]) {
                    difference() {
                        union() {
                            cylinder(d=11.5, h=nepel_ext_len);
                            for (rz = [3.5, 9.8, 16.1]) {
                                translate([0, 0, rz]) cylinder(d1=nepel_barb_od, d2=11.4, h=4.2);
                            }
                        }
                        translate([0, 0, -1]) cylinder(d=8.0, h=nepel_ext_len + 3);
                    }
                }
            }
        }
    }
    // 6. 2 Baut L M5 Pengencang Bawah (dK = 8.5 mm, k = 5.0 mm -> 2.0 mm di lantai 4.5 mm + 3.0 mm di bawah box!)
    color([0.22, 0.24, 0.28])
    for (s_sign = [-1, 1]) {
        translate([s_sign * sol_hole_dx/2, -s_sign * sol_hole_dy/2, 0]) {
            // Batang M5 masuk ke house mur kuningan (Z_lokal = -2.5 .. +7.5 mm)
            translate([0, 0, -(sol_floor_t - sol_shcs_box_rec)])
                cylinder(d=5.0, h=10.0, $fn=24);
            // Kepala Silindris Baut L M5 (dK 8.5 x k 5.0 -> Z_lokal = -7.5 .. -2.5 = Z_box -3.0 .. +2.0 mm!)
            translate([0, 0, -sol_floor_t - (sol_shcs_k - sol_shcs_box_rec)])
                cylinder(d=8.5, h=sol_shcs_k, $fn=32);
        }
    }
}

module sigas_assembled_pcb_realistic() {
    // 1. Papan PCB Bolong Pertinak 92.0 x 70.0 x 1.6 mm (Profil Bertingkat Asli + 4 Lubang M3 68.00 x 57.80 mm)
    difference() {
        color([0.64, 0.40, 0.20])
        union() {
            // Area matriks utama (X = 0 .. 75.5 mm, Y = 0 .. 70.0 mm)
            cube([75.5, pcb_d, pcb_t]);
            // Lidah tab kanan bertingkat (X = 75.0 .. 92.0 mm, Y = 5.5 .. 64.5 mm sesuai foto asli)
            translate([75.0, 5.5, 0])
                cube([pcb_w - 75.0, pcb_d - 11.0, pcb_t]);
        }
        // 4 Lubang sekrup M3 (Ø 3.0 mm pada X = 3.35 & 71.35 mm, Y = 6.10 & 63.90 mm)
        for (sx = [0, pcb_mount_dx]) {
            for (sy = [0, pcb_mount_dy]) {
                translate([pcb_hole_off_x + sx, pcb_hole_off_y + sy, -0.5])
                    cylinder(d=pcb_hole_dia, h=pcb_t + 1.0);
            }
        }
        // Gerigi setengah-lubang di sepanjang tepi potong kiri (X = 0) sesuai foto
        for (py = [9.5 : 2.54 : 60.5]) {
            translate([0, py, -0.5])
                cylinder(d=1.3, h=pcb_t + 1.0, $fn=16);
        }
    }

    // 2. 4 Baut Pengunci M3 Perak di Keempat Sudut Spacer PCB
    color([0.82, 0.84, 0.88])
    for (sx = [0, pcb_mount_dx]) {
        for (sy = [0, pcb_mount_dy]) {
            translate([pcb_hole_off_x + sx, pcb_hole_off_y + sy, pcb_t])
                cylinder(d=5.4, h=2.0, $fn=24);
        }
    }

    // 3. ESP32 DevKit V1 30-Pin (Kiri: X = 5.5 .. 33.5 mm, Y = 5.5 .. 57.0 mm, di atas Soket Header)
    translate([5.5, 5.5, pcb_t]) {
        // 2 Baris Soket Header Female Hitam 15-Pin
        color([0.10, 0.10, 0.12]) {
            translate([1.2, 5.0, 0]) cube([2.5, 39.0, 8.5]);
            translate([24.3, 5.0, 0]) cube([2.5, 39.0, 8.5]);
        }
        // Papan PCB Hitam ESP32 DevKit V1 (28.0 x 51.5 x 1.6 mm)
        translate([0, 0, 8.5]) {
            color([0.08, 0.09, 0.11])
                rounded_box(28.0, 51.5, 1.6, 1.5);
            // Baris Pin Emas Solder (2 x 15 pin)
            color([0.90, 0.76, 0.25])
            for (i = [0 : 14]) {
                for (px = [2.0, 26.0]) {
                    translate([px, 6.2 + i * 2.54, 1.6])
                        cylinder(d=1.1, h=0.8, $fn=12);
                }
            }
            // Kaleng Pelindung RF Perak ESP-WROOM-32 (18.0 x 19.2 x 3.2 mm) + Antena PCB
            color([0.82, 0.84, 0.87])
                translate([5.0, 25.0, 1.6])
                cube([18.0, 19.2, 3.2]);
            color([0.75, 0.62, 0.22])
                translate([6.0, 45.0, 1.6])
                cube([16.0, 5.2, 0.2]);
            // Konektor Micro-USB Perak di Ujung Depan (-Y)
            color([0.80, 0.82, 0.86])
                translate([10.2, -1.2, 1.6])
                cube([7.6, 5.6, 2.8]);
            // 2 Tombol Taktil EN & BOOT (Kiri & Kanan Micro-USB)
            for (bx = [3.6, 20.4]) {
                color([0.75, 0.77, 0.80]) translate([bx, 1.2, 1.6]) cube([4.0, 3.2, 1.4]);
                color([0.12, 0.12, 0.14]) translate([bx + 2.0, 2.8, 3.0]) cylinder(d=2.0, h=0.8, $fn=16);
            }
            // Chip UART CP2102, Regulator AMS1117 & Kapasitor SMD Kuning
            color([0.14, 0.15, 0.18]) {
                translate([11.5, 8.0, 1.6]) cube([5.0, 5.0, 0.9]);
                translate([5.5, 15.0, 1.6]) cube([6.5, 3.6, 1.5]);
            }
            color([0.92, 0.72, 0.18])
                translate([19.0, 10.5, 1.6]) cube([3.2, 2.0, 1.4]);
        }
    }

    // 4. Modul Relay 2-Channel 5V SONGLE (Tengah: X = 35.0 .. 73.5 mm, Y = 6.5 .. 57.5 mm, di atas 4 Standoff)
    translate([35.0, 6.5, pcb_t]) {
        // 4 Tiang Standoff Hex Perak (Tinggi 5.5 mm) + 4 Sekrup Sudut Perak
        color([0.80, 0.82, 0.86])
        for (rx = [2.8, 35.7]) {
            for (ry = [2.8, 48.2]) {
                translate([rx, ry, 0]) cylinder(d=5.8, h=5.5, $fn=6);
                translate([rx, ry, 5.5 + 1.6]) cylinder(d=5.2, h=1.8, $fn=24);
            }
        }
        // Papan PCB Hitam Modul Relay 2-Ch (38.5 x 51.0 x 1.6 mm)
        translate([0, 0, 5.5]) {
            color([0.09, 0.10, 0.12])
                rounded_box(38.5, 51.0, 1.6, 1.5);
            // 2 Kotak Relay Biru SONGLE SRD-05VDC-SL-C (15.6 x 19.0 x 15.8 mm)
            color([0.10, 0.50, 0.88]) {
                translate([2.2, 18.0, 1.6]) cube([15.8, 19.5, 15.8]);
                translate([20.5, 18.0, 1.6]) cube([15.8, 19.5, 15.8]);
            }
            // Terminal Block Sekrup 6-Pin Biru di Belakang (+Y = 38.2 .. 46.2 mm) + 6 Kepala Sekrup Perak
            color([0.08, 0.42, 0.78])
                translate([3.2, 38.2, 1.6])
                cube([32.0, 8.0, 10.5]);
            color([0.82, 0.84, 0.88])
            for (i = [0 : 5]) {
                translate([6.0 + i * 5.3, 42.2, 12.1])
                    cylinder(d=3.8, h=0.8, $fn=20);
            }
            // 2 Optocoupler PC817 Hitam + 2 Dioda Merah + Jumper JD-VCC + Soket JST-XH Putih 4-Pin di Depan (-Y)
            color([0.14, 0.15, 0.18]) {
                translate([11.0, 7.5, 1.6]) cube([6.5, 4.6, 2.2]);
                translate([21.0, 7.5, 1.6]) cube([6.5, 4.6, 2.2]);
                translate([8.0, 1.5, 1.6]) cube([5.2, 2.6, 6.0]); // Jumper JD-VCC
            }
            color([0.85, 0.22, 0.15]) {
                translate([6.5, 13.5, 1.6]) cube([3.2, 1.6, 1.4]);
                translate([28.5, 13.5, 1.6]) cube([3.2, 1.6, 1.4]);
            }
            // Konektor JST-XH Putih 4-Pin Input Relay
            color([0.94, 0.94, 0.92])
                translate([17.5, 1.2, 1.6])
                cube([12.5, 5.8, 6.5]);
        }
    }

    // 5. Terminal Block Hijau 4-Pin di Lidah Kanan (X = 75.2 .. 85.2 mm, Y = 33.0 .. 53.5 mm) + Label "G|12|G|12"
    translate([75.2, 33.0, pcb_t]) {
        color([0.18, 0.62, 0.28])
            cube([10.0, 20.5, 10.8]);
        // 4 Sekrup Perak Terminal Hijau
        color([0.82, 0.84, 0.88])
        for (ti = [0 : 3]) {
            translate([5.0, 2.8 + ti * 5.0, 10.8])
                cylinder(d=3.8, h=0.7, $fn=20);
        }
        // Stiker Label Putih "G | 12 | G | 12" di Tepi Kanan
        color([0.95, 0.95, 0.93])
            translate([10.2, 0.5, 0.1])
            cube([4.8, 19.5, 0.4]);
    }

    // 6. Modul RTC DS3231 Tegak + Dudukan Baterai Koin CR2032 Hitam/Perak & 3 Soket JST-XH Putih di Sisi Belakang (+Y)
    // Soket JST-XH Putih 1 (OLED 4-Pin), 2 (MQ-6), 3 (DHT22) beserta Label Kertas Putih
    color([0.94, 0.94, 0.92]) {
        translate([8.0, 58.2, pcb_t]) cube([11.5, 5.8, 7.0]);   // JST OLED
        translate([41.0, 58.2, pcb_t]) cube([9.5, 5.8, 7.0]);   // JST MQ-6
        translate([52.5, 58.2, pcb_t]) cube([9.5, 5.8, 7.0]);   // JST DHT22
        // Strip Label Kertas Putih di Tepi Belakang (+Y = 64.5 .. 69.2 mm)
        translate([7.5, 64.8, pcb_t]) cube([56.0, 4.4, 0.4]);
    }
    // Modul RTC DS3231 Tegak (X = 21.0 .. 39.5 mm, Y = 58.5 mm) + Baterai Koin CR2032 Ø 20 mm
    translate([21.0, 58.5, pcb_t]) {
        color([0.10, 0.10, 0.12])
            translate([2.0, -1.2, 0]) cube([14.5, 2.5, 7.5]); // Soket Header RTC
        // PCB Biru Tua RTC DS3231 Tegak
        color([0.12, 0.22, 0.48])
            translate([0, 1.2, 4.0]) cube([18.5, 1.6, 22.0]);
        // Rumah Baterai Koin Hitam Ø 20.5 mm + Koin Perak CR2032 menghadap belakang/atas
        translate([9.25, 2.8, 14.5])
        rotate([-90, 0, 0]) {
            color([0.12, 0.12, 0.14]) cylinder(d=20.5, h=3.2, $fn=40);
            color([0.84, 0.86, 0.90]) translate([0, 0, 0.8]) cylinder(d=18.5, h=2.6, $fn=40);
        }
    }
}

module suction_cup_40mm_realistic() {
    // Karet Dome Suction Cup Transparan (Ø 40 mm di bawah Z=0)
    color([0.85, 0.90, 0.95, 0.65]) {
        translate([0, 0, -11.0])
            cylinder(d1=suction_cup_dia, d2=14.0, h=9.0);
        translate([0, 0, -2.0])
            cylinder(d=14.0, h=2.0);
    }
    // Kerah Metal & Drat M4 Menembus Kuping Sayap
    color([0.75, 0.78, 0.82]) {
        translate([0, 0, -2.5]) cylinder(d=12.0, h=2.5);
        cylinder(d=4.0, h=wing_t + 6.5);
    }
    // Mur Knurling Atas (Ø 13 mm) di Atas Plat Sayap
    color([0.82, 0.85, 0.88, 0.85])
        translate([0, 0, wing_t + 0.2])
        cylinder(d=suction_nut_dia, h=5.0);
}

// Modul Visual Realistis Rotary Encoder Bare Non-PCB EC11 (12.25 x 12.25 mm) + Kenop Putar Timer (Z=0 pada plafon lid)
module ky040_rotary_encoder_realistic() {
    // 1. Bodi Persegi Metal+Plastik EC11 Bare (12.25 x 12.25 x 6.2 mm)
    color([0.14, 0.36, 0.62])
        translate([-12.25/2, -12.25/2, -6.2])
        cube([12.25, 12.25, 3.2]);
    color([0.78, 0.80, 0.83])
        translate([-12.25/2, -12.25/2, -3.0])
        cube([12.25, 12.25, 3.0]);
    // 2. 5 Kaki Pin Solder Standar EC11 Mengarah ke Bawah (-Z: 3 pin A/C/B & 2 pin Switch)
    color([0.85, 0.82, 0.72]) {
        for (px = [-2.54, 0, 2.54]) {
            translate([px - 0.35, -5.8, -10.0]) cube([0.7, 0.4, 4.0]);
        }
        for (px = [-2.0, 2.0]) {
            translate([px - 0.35, 5.4, -10.0]) cube([0.7, 0.4, 4.0]);
        }
    }
    // 3. Leher Drat M7 x 7.0 mm + Mur Hex Pengunci M7 di Atas Tutup + Poros Putar Ø 6.0 mm
    color([0.82, 0.84, 0.88]) {
        cylinder(d=6.8, h=7.0);
        translate([0, 0, lid_top_t - 0.4])
            cylinder(d=11.0, h=2.0, $fn=6);
        cylinder(d=6.0, h=16.5);
    }
    // 4. Kenop Topi Putar Timer Masakan (Ø 15.0 mm x 16.5 mm) + Garis Indikator Oranye
    color([0.16, 0.18, 0.22])
        translate([0, 0, lid_top_t + 2.0]) {
            cylinder(d=15.0, h=14.5);
            cylinder(d1=16.2, d2=15.0, h=2.5);
        }
    color([0.95, 0.75, 0.20])
        translate([0, 2.0, lid_top_t + 16.2])
        cube([1.4, 5.0, 0.8], center=true);
}

// Modul Visual Realistis Sakelar Push Button Logam 12 mm ("OVERRIDE / MUTE") di Dinding Belakang (+Y)
module side_override_button_realistic() {
    rotate([-90, 0, 0]) {
        // Bodi ulir dalam M12 & mur belakang
        color([0.75, 0.78, 0.82]) {
            translate([0, 0, -11.0]) cylinder(d=11.8, h=11.0);
            translate([0, 0, -5.5]) cylinder(d=16.5, h=2.2, $fn=6);
            // Bibir bezel luar stainless
            cylinder(d1=14.8, d2=13.6, h=2.2);
        }
        // Kancing tekan merah-metalik darurat
        color([0.85, 0.20, 0.20])
            translate([0, 0, 1.2])
            cylinder(d=9.2, h=1.8);
    }
}

// Modul Visual Realistis Soket Barel DC Gold 2.1 x 5.5 mm (M8x1) di Dinding Samping Kanan (+X)
module dc_barrel_socket_12v_realistic() {
    rotate([0, -90, 0]) {
        // 1. Kepala Flange Hitam Luar (Ø 10.0 mm x 3.8 mm di luar dinding +X)
        color([0.14, 0.15, 0.17]) {
            translate([0, 0, -3.5])
                cylinder(d=10.0, h=3.8);
            // Leher Drat M8x1 (panjang 5.2 mm) + Bodi Belakang Ø 6.5 mm (sampai 12.0 mm dari muka)
            cylinder(d=7.9, h=5.5);
            cylinder(d=6.5, h=8.5);
        }
        // 2. Cincin Barel Emas Luar & Pin Tengah Emas Ø 2.1 mm (Socket DC Gold 2.1 x 5.5 mm)
        color([0.92, 0.76, 0.26]) {
            difference() {
                translate([0, 0, -3.7]) cylinder(d=7.2, h=0.6);
                translate([0, 0, -4.0]) cylinder(d=5.5, h=1.2);
            }
            translate([0, 0, -3.4]) cylinder(d=2.1, h=3.2);
            // 2 Kaki Terminal Solder Belakang (bentang 5.0 mm, panjang total 18.0 mm)
            for (lx = [-2.5, 2.5]) {
                translate([lx, 0, 11.2])
                    cube([0.8, 2.2, 6.0], center=true);
            }
        }
        // 3. Mur Hex Pengunci M8 di Dalam Dinding (Z_lokal = wall_t = 3.0 mm)
        color([0.80, 0.82, 0.86])
            translate([0, 0, wall_t])
            cylinder(d=12.2, h=2.0, $fn=6);
    }
}

// Modul Visual Realistis Soket Panel Aviation Plug 3-Pin 12mm (GX12-3 Male Chassis Socket, Panjang Total 20 mm)
module gx12_3pin_aviation_socket_realistic() {
    rotate([-90, 0, 0]) {
        // 1. Bodi Logam Nickel-Plated GX12-3: Ulir Depan Ø 12 mm + Bahu Hex Luar Ø 15.2 mm + Ulir Panel Dalam
        color([0.78, 0.80, 0.84]) {
            // Bahu heksagonal penahan di muka luar dinding
            translate([0, 0, -2.2])
                cylinder(d=15.4, h=2.2, $fn=6);
            // Leher ulir pengunci plug luar (Ø 12.0 mm, menonjol ke luar 7.5 mm)
            difference() {
                translate([0, 0, -7.8])
                    cylinder(d=12.0, h=5.8);
                translate([0, 0, -8.2])
                    cylinder(d=9.4, h=6.5);
            }
            // Leher ulir panel M12 menembus dinding ke dalam (Z_lokal = 0 .. 7.5 mm)
            cylinder(d=11.9, h=7.5);
            // Mur Hex M12 Pengunci Dalam Dinding
            translate([0, 0, wall_t])
                cylinder(d=15.0, h=2.2, $fn=6);
        }
        // 2. Insulator Bakelit Hitam Dalam & Luar
        color([0.12, 0.13, 0.15]) {
            translate([0, 0, -6.5])
                cylinder(d=9.4, h=15.0);
        }
        // 3. 3 Pin Kontak Logam GX12-3 (Depan & Terminal Solder Belakang, Total Panjang 20 mm)
        color([0.86, 0.88, 0.92]) {
            for (a = [30, 150, 270]) {
                rotate([0, 0, a])
                translate([2.6, 0, -7.2])
                    cylinder(d=1.5, h=19.2);
            }
        }
    }
}

// Modul Visual Realistis Sensor Suhu & Kelembaban DHT22 / AM2302 (15.30 x 25.20 x 7.80 mm)
// Titik Z = 0 berada pada permukaan kisi ventilasi depan; muka depan ke belakang di -Z.
module dht22_sensor_realistic() {
    // 1. Bodi Utama Ber-Kisi Putih (15.30 x 20.00 x 5.80 mm depan + 2.00 mm plat belakang = 7.80 mm)
    color([0.96, 0.96, 0.97]) {
        translate([-15.30/2, -20.0/2, -5.80])
            cube([15.30, 20.00, 5.80]);
        // Plat belakang penuh termasuk kuping baut (+Y = +10.0 .. +15.2 mm)
        difference() {
            hull() {
                translate([-15.30/2, -20.0/2, -7.80])
                    cube([15.30, 22.00, 2.00]);
                translate([-5.50, 10.0 + 3.80, -7.80])
                    cube([11.00, 1.40, 2.00]);
            }
            // Lubang sekrup M3 pada kuping atas (2.93 mm dari puncak = +10.0 + 2.27 = +12.27 mm)
            translate([0, 12.27, -8.2])
                cylinder(d=3.10, h=3.0);
        }
    }
    // 2. Simulasi Kisi Ventilasi Gelap 4 x 5 Kotak pada Muka Atas (+Z = 0)
    color([0.16, 0.18, 0.22]) {
        for (gx = [-4.65 : 3.10 : 4.65]) {
            for (gy = [-6.20 : 3.10 : 6.20]) {
                translate([gx - 0.95, gy - 0.95, -0.35])
                    cube([1.90, 1.90, 0.40]);
            }
        }
    }
    // 3. 4 Pin Kaki Logam Menghadap -Y (Pitch 2.54 mm, Bentang 7.62 mm, Panjang 7.50 mm)
    color([0.82, 0.84, 0.88]) {
        for (px = [-3.81, -1.27, 1.27, 3.81]) {
            translate([px, -10.0 - 7.50, -6.20])
                cube([0.60, 7.50, 0.30]);
        }
    }
}

// ==============================================================================
// 12. KONTROL TAMPILAN RENDERING (NUMERIK)
// ==============================================================================
// MODE = 0 : Assembly Exploded View (Tampilan Perakitan Lengkap + Braket Tunggal)
// MODE = 1 : Print Bodi Bawah (Base Enclosure - Alas Kedap dengan 4 Slot Bayonet & Klep Samping)
// MODE = 2 : Print Tutup Atas (Lid Enclosure - Terbalik rata di bed)
// MODE = 3 : Print Tutup Belakang OLED (OLED Back Clamp Cover)
// MODE = 4 : Print Braket Tunggal Universal (SIGAS Universal Floor/Wall Bracket)
// MODE = 5 : Print Komponen Utama di Bed Printer
// MODE = 6 : Print Klem Penahan Belakang Buzzer (Buzzer Clamp Bracket)
// MODE = 7 : Simulasi Terpasang Penuh (Boks Tertutup Rapat di Dalam Braket Tunggal)
// MODE = 8 : Tampilan Tutup Atas Tegak Normal
// MODE = 9 : Tampilan Dalam Terbuka Tanpa Tutup Atas (Lengkap Komponen)
// MODE = 10: Mentahan Box Doang Tertutup Rapat (Base + Lid Murni Tanpa Isi / Tanpa Braket)

MODE = 0;

if (MODE == 0) {
    // 1. Braket Tunggal Universal (Dipakai Lantai Suction Cup ATAU Copot Kop untuk Dinding!)
    translate([0, 0, -22.0]) {
        color([0.18, 0.22, 0.30]) sigas_universal_bracket();
        for (side = [-1, 1]) {
            wx_stud = (side == -1) ? -wing_stud_offset : (box_w + wing_stud_offset);
            wy_list = (side == -1) ? wing_y_L : wing_y_R;
            for (wy = wy_list) {
                translate([wx_stud, wy, 0]) suction_cup_40mm_realistic();
            }
        }
    }
        
    // 2. Bodi Bawah + Sakelar Override Belakang (+Y) + Soket 12V DC Kanan (+X) & GX12-3 Depan (-Y)
    color([0.22, 0.28, 0.38]) sigas_base_y_nepel();
    translate([btn_rear_x, box_d, btn_rear_z])
        side_override_button_realistic();
    translate([box_w, dc_jack_y, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    
    // 3. Tutup Atas (Terangkat +62mm Exploded View) + Modul Rotary Encoder EC11 + Sensor DHT22 Flush
    translate([0, 0, base_h + 62])
        color([0.28, 0.36, 0.48, 0.88]) sigas_lid_y_nepel();
    translate([ky_cx, ky_cy, base_h + 62 + lid_h - lid_top_t])
        ky040_rotary_encoder_realistic();
    translate([dht_cx, dht_cy, base_h + 62 + lid_h - 14.0])
        dht22_sensor_realistic();
        
    // 4. Modul Layar OLED 0.96" GME12864-10 (Drawing 28.80 x 27.00 x 1.2 mm + Kaca 26.70 x 19.26 x 1.6 mm) + Back Clamp
    translate([oled_cx, oled_cy, base_h + 62 + lid_h - lid_top_t - oled_pcb_t - 4.0]) {
        // PCB Biru 28.80 x 27.00 x 1.2 mm + 4 pin header di tepi +Y (2.00 mm dari atas = +11.50 mm)
        color([0.10, 0.32, 0.68])
            translate([-oled_pcb_w/2, -oled_pcb_h/2, 0])
            cube([oled_pcb_w, oled_pcb_h, oled_pcb_t]);
        // Kaca Panel 26.70 x 19.26 x 1.6 mm (Y=0) & Area Aktif 21.74 x 10.86 mm (+1.90 mm dari pusat PCB)
        color([0.05, 0.05, 0.06])
            translate([-oled_glass_w/2, oled_glass_off_y - oled_glass_h/2, oled_pcb_t])
            cube([oled_glass_w, oled_glass_h, oled_glass_t]);
        color([0.08, 0.55, 0.78])
            translate([-oled_active_w/2, oled_active_off_y - oled_active_h/2, oled_pcb_t + oled_glass_t])
            cube([oled_active_w, oled_active_h, 0.15]);
        // 4 Pin Header Emas di Sisi Atas (+Y = +11.50 mm) menghadap ke bawah (-Z)
        color([0.90, 0.76, 0.25])
            for (px = [-3.81, -1.27, 1.27, 3.81]) {
                translate([px - 0.3, oled_pcb_h/2 - 2.00 - 0.3, -8.6])
                    cube([0.6, 0.6, 11.3]);
            }
        // Tutup Belakang Snap-Fit Clamp OLED (Exploded turun 14mm)
        translate([-(oled_pocket_w - 0.50)/2, -(oled_pocket_h - 0.50)/2, -16.0])
            color([0.15, 0.65, 0.75]) sigas_oled_back_cover();
    }
        
    // 5. Katup Solenoid 2W-025-08 Realistis (Terduduk di atas lantai dipertebal 4.50 mm ruang gas kiri)
    translate([sol_cx, sol_cy, sol_floor_t])
        solenoid_2w025_assembly_y();
        
    // 6. PCB Bolong Komposit Lengkap (Terduduk di Standoff Ruang Kanan)
    translate([pcb_x0, pcb_y0, floor_t + pcb_post_h])
        sigas_assembled_pcb_realistic();
        
    // 7. Modul Buzzer Sirine Industrial Ø 22.7 mm Realistis (Atas +Y, Kuping Horizontal ±X) + Klem Belakang
    translate([buzzer_cx, buzzer_cy, base_h + 62 + lid_h - lid_top_t - buzzer_body_h - 6.0])
    rotate([0, 0, 90]) {
        color([0.15, 0.15, 0.15]) {
            cylinder(d=buzzer_body_dia, h=buzzer_body_h);
            hull() {
                translate([0, -buzzer_ear_pitch/2, 0]) cylinder(d=7.0, h=1.8);
                translate([0,  buzzer_ear_pitch/2, 0]) cylinder(d=7.0, h=1.8);
            }
        }
        color([0.25, 0.25, 0.25])
            translate([0, 0, buzzer_body_h - 0.2]) cylinder(d=buzzer_body_dia - 3.0, h=0.3);
        // Klem belakang penahan buzzer (Exploded turun 12mm)
        translate([0, 0, -12.0])
            color([0.2, 0.7, 0.5]) sigas_buzzer_back_bracket();
    }
}
else if (MODE == 1) {
    sigas_base_y_nepel();
}
else if (MODE == 2) {
    translate([0, box_d, lid_h])
        rotate([180, 0, 0])
        sigas_lid_y_nepel();
}
else if (MODE == 3) {
    sigas_oled_back_cover();
}
else if (MODE == 4) {
    translate([wing_stud_offset + wing_pad_r + 2, cradle_tol + cradle_wall + 2, 0])
        sigas_universal_bracket();
}
else if (MODE == 5) {
    sigas_base_y_nepel();
    translate([0, box_d + 12, lid_h])
        rotate([180, 0, 0])
        sigas_lid_y_nepel();
    translate([box_w + 26, 0, 0])
        sigas_universal_bracket();
    translate([0, box_d + 12 + box_d + 12, 0])
        sigas_oled_back_cover();
    translate([40, box_d + 12 + box_d + 12 + 15, 0])
        sigas_buzzer_back_bracket();
}
else if (MODE == 6) {
    sigas_buzzer_back_bracket();
}
else if (MODE == 7) {
    // Simulasi Boks Tertutup Rapat Terpasang di Dalam Braket Tunggal + Suction Cup
    translate([0, 0, -cradle_floor_t]) {
        color([0.18, 0.22, 0.30]) sigas_universal_bracket();
        for (side = [-1, 1]) {
            wx_stud = (side == -1) ? -wing_stud_offset : (box_w + wing_stud_offset);
            wy_list = (side == -1) ? wing_y_L : wing_y_R;
            for (wy = wy_list) {
                translate([wx_stud, wy, 0]) suction_cup_40mm_realistic();
            }
        }
    }
    color([0.22, 0.28, 0.38]) sigas_base_y_nepel();
    translate([btn_rear_x, box_d, btn_rear_z])
        side_override_button_realistic();
    translate([box_w, dc_jack_y, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    translate([0, 0, base_h])
        color([0.28, 0.36, 0.48, 0.94]) sigas_lid_y_nepel();
    translate([ky_cx, ky_cy, base_h + lid_h - lid_top_t])
        ky040_rotary_encoder_realistic();
    translate([dht_cx, dht_cy, base_h + lid_h])
        dht22_sensor_realistic();
    // OLED terpasang presisi di dalam cradle tutup atas
    translate([oled_cx, oled_cy, base_h + lid_h - lid_top_t - oled_pcb_t]) {
        color([0.10, 0.32, 0.68])
            translate([-oled_pcb_w/2, -oled_pcb_h/2, 0])
            cube([oled_pcb_w, oled_pcb_h, oled_pcb_t]);
        color([0.05, 0.05, 0.06])
            translate([-oled_glass_w/2, oled_glass_off_y - oled_glass_h/2, oled_pcb_t])
            cube([oled_glass_w, oled_glass_h, oled_glass_t]);
        color([0.08, 0.55, 0.78])
            translate([-oled_active_w/2, oled_active_off_y - oled_active_h/2, oled_pcb_t + oled_glass_t])
            cube([oled_active_w, oled_active_h, 0.15]);
    }
    translate([sol_cx, sol_cy, sol_floor_t])
        solenoid_2w025_assembly_y();
    translate([pcb_x0, pcb_y0, floor_t + pcb_post_h])
        sigas_assembled_pcb_realistic();
}
else if (MODE == 8) {
    // Tampilan Tutup Atas Tegak Normal (Untuk Pratinjau Muka Atas)
    sigas_lid_y_nepel();
}
else if (MODE == 9) {
    // Tampilan Dalam Terbuka Tanpa Tutup Atas (Memperlihatkan Detail PCB Pertinak, Relay, ESP32, RTC & Celah Kabel 9.2mm)
    translate([0, 0, -cradle_floor_t]) {
        color([0.18, 0.22, 0.30]) sigas_universal_bracket();
        for (side = [-1, 1]) {
            wx_stud = (side == -1) ? -wing_stud_offset : (box_w + wing_stud_offset);
            wy_list = (side == -1) ? wing_y_L : wing_y_R;
            for (wy = wy_list) {
                translate([wx_stud, wy, 0]) suction_cup_40mm_realistic();
            }
        }
    }
    color([0.22, 0.28, 0.38]) sigas_base_y_nepel();
    translate([btn_rear_x, box_d, btn_rear_z])
        side_override_button_realistic();
    translate([box_w, dc_jack_y, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    translate([sol_cx, sol_cy, sol_floor_t])
        solenoid_2w025_assembly_y();
    translate([pcb_x0, pcb_y0, floor_t + pcb_post_h])
        sigas_assembled_pcb_realistic();
}
else if (MODE == 10) {
    // Mentahan Box Doang Tanpa Isi (Base + Lid Tertutup Rapat Solid Tanpa Komponen & Braket)
    color([0.46, 0.54, 0.66]) sigas_base_y_nepel();
    translate([0, 0, base_h])
        color([0.70, 0.77, 0.85]) sigas_lid_y_nepel();
}
