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
// 3. Antarmuka Industrial Lengkap: OLED 0.96", Jendela DHT22, Rotary Timer KY-040 (Atas),
//    Tombol Override (Samping), Soket Barel 12V DC M8x1 & Aviation Plug 3-Pin GX12-3 (Depan),
//    Buzzer SFM-27, & 1 Braket Tunggal Quick-Release Suction Cup / Dinding!
// ==============================================================================

$fn = 60; // Resolusi silinder halus

// ==============================================================================
// 1. PARAMETER DIMENSI UTAMA (Satuan: mm)
// ==============================================================================
box_w       = 165.0;  // Lebar total boks (Kiri: Ruang Gas 48mm, Kanan: Ruang PCB 108mm)
box_d       = 88.0;   // Kedalaman total boks (Sumbu Y: Arah Aliran Gas)
base_h      = 66.5;   // Tinggi bodi bawah (menampung balok 19.1mm + leher 3mm + koil 36mm = 58.1mm di atas lantai 3mm)
lid_h       = 18.5;   // Tinggi tutup atas (total boks 85.0 mm -> plafon dalam Z=82.0 mm, bebas 3.5 mm di atas mur kubah 75.5mm!)
wall_t      = 3.0;    // Ketebalan dinding solid industrial (3.0 mm seragam)
floor_t     = 3.0;    // Ketebalan lantai bawah (3.0 mm seragam)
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

// Lubang Baut Pengikat di Bawah Balok (Diagonal As-ke-As = 30.8 mm, dY = 23.1 mm, dX = sqrt(30.8^2 - 23.1^2) = 20.37 mm)
// House mur kuningan Ø 7.85 mm bertumpu di atas lubang Ø 5.0 mm dengan countersink rata M4/M5 di Z = 0
sol_hole_diag = 30.80; // Jarak diagonal antar titik pusat lubang baut bawah (30.8 mm)
sol_hole_dy   = 23.10; // Bentang baut searah aliran sumbu Y (23.1 mm)
sol_hole_dx   = 20.37; // Bentang baut melintang sumbu X (sqrt(30.8^2 - 23.1^2) = 20.372 mm)
sol_boss_od   = 7.85;  // Diameter luar dudukan / house mur kuningan
sol_hole_dia  = 5.00;  // Lubang tembus baut M4 / M5 (Ø 5.0 mm, kepala countersink tenggelam rata di Z = 0)

// Nepel / Nozle Kuningan Selang Gas (Drat G1/4" = 12mm ke Nozle Duri Ø 13.5 mm)
nepel_hex_af  = 16.00; // Ukuran kunci pas heksagonal (16 mm)
nepel_hex_diag= nepel_hex_af / cos(30); // Diagonal ujung sudut hex = 18.48 mm
nepel_hex_len = 6.45;  // Tebal bahu hex di luar balok 37.1mm (37.1 + 2*6.45 = 50.0mm sejajar dinding Y=19..69!)
nepel_barb_od = 13.50; // Diameter luar duri nozle kuningan (13.5 mm)
nepel_ext_len = 23.10; // Panjang duri nozle kuningan yang menonjol dari muka hex ke ujung (23.1 mm)
nepel_center_z= floor_t + sol_boss_foot_z + sol_block_body_z/2; // Ketinggian as lubang G1/4" (3.0 + 1.0 + 9.05 = 13.05 mm)

// Dinding Ruang Gas Bertingkat Sejajar Muka Hex & Zona Kunci Pas Terbuka (Wrench Bay)
gas_y0        = 19.0;  // Dinding luar depan Ruang Gas SEJAJAR muka luar hex (44.0 - 25.0 = 19.0 mm)
gas_y1        = 69.0;  // Dinding luar belakang Ruang Gas SEJAJAR muka luar hex (44.0 + 25.0 = 69.0 mm)
wrench_x0     = 9.2;   // Batas kiri bukaan kunci pas 16mm (bebas boss kiri X=0.8..9.2)
wrench_x1     = 47.2;  // Batas kanan bukaan kunci pas 16mm (lebar bersih 38.0 mm!)
floor_relief_y= 22.8;  // Batas takik lantai di bawah hex (Y=19.0..22.8 bebas rahang kunci bawah!)
visor_arch_z  = 26.2;  // Tepi bawah visor Tutup Atas (aman ~4 mm di atas puncak hex Z=22.29 mm)

// Parameter Rel Penjepit Vertikal & Klip Pengunci Penutup Solenoid (Slide-Rail & Click-Lock)
rail_front_lip_t = 1.1;  // Tebal bibir pengapit luar rel (sejajar dinding luar Y=19.0 / Y=69.0)
rail_slot_w      = 2.4;  // Lebar celah buka saluran rel (Y=20.1..22.5 & 65.5..67.9)
rail_back_lip_t  = 1.8;  // Tebal bibir pengapit dalam rel (menjepit dari sisi koil)
rail_lip_in_x    = 3.0;  // Panjang bibir pengapit menonjol ke dalam celah (X=9.2..12.2 & 44.2..47.2)
rail_slot_in_x   = 0.3;  // Kedalaman alur ekstra masuk ke pilar dasar (ujung alur X=8.9 & 47.5)
rail_z0          = 24.2; // Ketinggian alas tumpuan dasar rel (~2 mm di atas puncak hex Z=22.29 mm)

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
pcb_w          = 92.00;  // Lebar PCB (Sumbu X: 3.35mm potong + 68mm pitch + 20.65mm kaki pin emas)
pcb_d          = 70.00;  // Kedalaman PCB (Sumbu Y: 6.00mm tepi + 58mm pitch + 6.00mm tepi -> simetris!)
pcb_t          = 1.60;   // Ketebalan plat PCB pertinak
pcb_post_h     = 15.00;  // Ketinggian tiang spacer PCB (1.5 cm / 15.0 mm untuk sekrup M3)

// Posisi PCB & 4 Tiang Spacer M3 (Simetris pada lebar Y 70 mm, tepi potong 3.35mm di kiri X)
pcb_x0         = 58.65;  // Tepi kiri potongan 3.35mm berada 4.65mm aman dari sekat (X=54.0)
pcb_y0         = (box_d - pcb_d) / 2;              // Y = 9.00 mm (simetris 6.00mm dari dinding depan & belakang)
pcb_mount_dx   = 68.00;  // Pitch antar lubang sekrup M3 sumbu X (X = 62.0 & 130.0 mm)
pcb_mount_dy   = 58.00;  // Pitch antar lubang sekrup M3 sumbu Y (Y = 15.0 & 73.0 mm)
pcb_hole_off_x = 3.35;                             // Jarak tepi potong ke lubang kiri (foto: 3.35 mm)
pcb_hole_off_y = (pcb_d - pcb_mount_dy) / 2;       // 6.00 mm simetris kiri & kanan pada bentang 58 mm!
pcb_hole_dia   = 3.00;   // Diameter keempat lingkaran sekrup PCB (3.0 mm)

// Parameter Soket Barel DC 12V (2.1 x 5.5 mm M8x1) & Soket Aviation Plug 3-Pin 12mm (GX12-3) di Dinding Depan (-Y)
// Daya utama 12V masuk lewat soket barel M8x1 (X=112.0), dan kabel Pod Sensor Gas MQ-6 PnP lepas-pasang lewat GX12-3 (X=80.0)!
dc_jack_x      = 112.0;  // Posisi X soket 12V DC di dinding depan (di antara modul Relay & ESP32)
dc_jack_z      = 27.5;   // Ketinggian Z=27.5 mm (16mm di atas bibir braket & 17mm di atas permukaan PCB!)
dc_jack_dia    = 8.35;   // Diameter lubang ulir M8x1 (8.0 mm + 0.35 mm clearance)
dc_jack_flat   = 7.45;   // Jarak antar bidang rata anti-putar (7.0 mm + 0.45 mm clearance, bebas support!)
dc_flange_dia  = 10.0;   // Diameter kepala luar soket DC (10.0 mm x tebal 3.8 mm)

gx12_x         = 80.0;   // Posisi X soket Aviation Plug GX12-3 di kiri soket 12V DC (ruang dalam kosong >22mm!)
gx12_z         = 27.5;   // Sejajar horizontal (Z=27.5 mm) dengan soket 12V DC
gx12_dia       = 12.35;  // Diameter lubang ulir M12 GX12-3 (12.0 mm + 0.35 mm clearance)
gx12_flat      = 11.45;  // Bidang rata D-flat anti-putar GX12-3 (11.0 mm + 0.45 mm clearance, jembatan atas bebas support!)
gx12_flange_dia= 15.2;   // Diameter cincin bahu luar GX12-3 (15.0 mm)

// ==============================================================================
// 4. PARAMETER ANTARMUKA TUTUP ATAS (OLED, JENDELA DHT22, KY-040, BUZZER) & TOMBOL
// ==============================================================================
oled_cx        = partition_x + partition_t + elec_bay_w/2; // Tengah ruang elektronik (X = 108.0 mm)
oled_cy        = 35.0;   // Y tengah OLED
oled_win_w     = 27.0;   // Lebar bukaan kaca OLED (27.0 mm spesifik jangka sorong)
oled_win_h     = 15.55;  // Tinggi bukaan kaca OLED (15.55 mm spesifik jangka sorong)
oled_pocket_w  = 28.2;   // Lebar rongga tumpuan penahan PCB OLED
oled_pocket_h  = 28.0;   // Panjang rongga tumpuan penahan PCB OLED
oled_pocket_dp = 3.2;    // Kedalaman kantong dudukan OLED (PCB 1.6mm + kaca 1.4mm)

// Parameter Jendela & Dudukan Sensor Suhu/Kelembaban DHT22 (Datasheet AM2302: 15.30 x 25.20 x 7.80 mm)
dht_cx         = 71.5;   // Tengah X di kiri OLED (antara sekat X=54 & cradle OLED X=92.1!)
dht_cy         = 39.0;   // Tengah Y bagian kisi sensor (sejajar rapi dengan OLED & Buzzer)
dht_win_w      = 14.30;  // Lebar jendela tembus atas (memamerkan penuh kisi ventilasi, bibir tahan 0.7mm/sisi)
dht_win_h      = 19.00;  // Tinggi jendela tembus atas (bibir tahan 0.7mm/sisi agar aman tak tembus keluar)
dht_pocket_w   = 15.70;  // Lebar rongga bodi DHT22 (15.30 + 0.40 mm clearance cetak)
dht_pocket_h   = 20.40;  // Tinggi rongga kisi bodi DHT22 (20.00 + 0.40 mm clearance)
dht_tab_l      = 5.60;   // Panjang ruang kuping baut atas +Y (5.20 + 0.40 mm clearance)
dht_depth      = 7.80;   // Ketebalan bodi DHT22 (7.80 mm spesifik datasheet)
dht_recess_up  = 1.20;   // Masuk ke plafon 3.0mm -> menyisakan bezel atas kokoh 1.80 mm (total Z = 16.7 mm)
dht_front_step = 5.80;   // Jarak muka kisi depan ke bahu depan kuping baut (datasheet: ~5.8 mm)

// Parameter Modul Rotary Encoder Switch KY-040 di Tutup Atas (Interactive Cooking Timer)
ky_cx          = 106.0;  // Titik pusat poros putar KY-040 di bawah layar OLED
ky_cy          = 64.5;   // Y poros KY-040 (memberi celah lega >5mm di belakang kabel OLED!)
ky_bush_dia    = 7.30;   // Lubang tembus drat M7 x 0.75 mm KY-040 (OD 6.8-7.0 mm + clearance)
ky_pcb_w       = 19.40;  // Lebar rongga ngetrep PCB KY-040 (aktual 18.8-19.0 mm)
ky_body_sq     = 13.60;  // Rongga persegi anti-putar bodi metal encoder (aktual 12.5 x 13.2 mm)

// Parameter Tombol Sakelar Override / Mute di Dinding Samping Kanan (+X = 165.0 mm)
btn_hole_dia   = 12.30;  // Diameter lubang sakelar push button logam (12.30 mm spesifik)
btn_side_y     = 44.0;   // Tengah sumbu Y dinding kanan (simetris)
btn_side_z     = 29.5;   // Tinggi Z=29.5 mm (18mm di atas bibir braket Z=11.5 & 19mm di atas PCB!)

// Parameter Buzzer Sirine Industri (SFM-27 Piezo Buzzer Ø 22.7 mm)
buzzer_body_dia  = 22.7;  // Diameter silinder bodi buzzer (22.7 mm)
buzzer_body_h    = 12.1;  // Tinggi/kedalaman bodi buzzer (12.1 mm)
buzzer_ear_pitch = 29.8;  // Jarak bentang sumbu lubang baut kuping (29.8 mm)
buzzer_ear_span  = 34.6;  // Panjang total ujung-ke-ujung kuping (34.6 mm)
buzzer_cx        = 138.0; // Titik pusat sumbu X buzzer di ruang elektronik
buzzer_cy        = 44.0;  // Titik pusat sumbu Y buzzer (simetris tengah boks)
buzzer_cradle_id = 23.2;  // Diameter dalam kerah dudukan buzzer (clearance 0.25mm/sisi)
buzzer_cradle_od = 26.2;  // Diameter luar kerah dudukan buzzer (dinding 1.5mm)
buzzer_cradle_h  = 6.5;   // Ketinggian kerah ngetrep dari plafon lid
buzzer_dia       = 2.8;   // Diameter lubang akustik melingkar kisi buzzer

// ==============================================================================
// 5. PARAMETER BRAKET TUNGGAL UNIVERSAL (SUCTION CUP LANTAI & DINDING / KAYU)
// ==============================================================================
// Spesifikasi Suction Cup Pengguna (Ø 40 mm Karet + Drat M4 + Mur Knurling Ø 13 mm)
suction_cup_dia  = 40.0; // Diameter karet hisap lantai keramik/marmer
suction_nut_dia  = 13.0; // Diameter luar mur knurling pengunci atas
suction_stud_dia = 4.5;  // Lubang tembus baut M4 (Suction cup M4 ATAU sekrup dinding/fischer)

// Braket Cradle Kokoh Tunggal (Dipakai di Lantai Suction Cup MAUPUN Tempel Dinding)
cradle_tol       = 0.35; // Clearance bodi boks masuk ke cradle
cradle_wall      = 4.5;  // Ketebalan dinding penahan cradle dipertebal (anti patah!)
cradle_floor_t   = 5.0;  // Tebal pelat punggung cradle solid 5.0 mm (kaku menahan torsi dinding)
cradle_wall_h    = 16.5; // Ketinggian dinding sudut & stopper bawah (Z = 5..16.5 mm mencengkeram boks mantap)
wing_t           = 4.5;  // Tebal kuping sayap 4.5 mm + rusuk penopang segitiga di kedua sisi
wing_stud_offset = 13.5; // Jarak sumbu M4 ke luar sisi kiri/kanan boks (mur 13 mm bebas jari!)
wing_pad_r       = 10.5; // Radius kuping luar (lebar total braket = 213.0 mm < 220 mm bed)
wing_y_L         = [23.5, 64.5]; // Pitch sayap kiri 41.0 mm (> Ø 40 mm karet, pas dinding Y=19..69)
wing_y_R         = [21.5, 66.5]; // Pitch sayap kanan 45.0 mm (dinding penuh Y=0..88)
gusset_y_L       = [14.2, 31.8, 53.7, 71.3]; // 4 rusuk kiri mengapit kuping kiri & muat di Y=14.15..73.85
gusset_y_R       = [10.0, 30.2, 54.8, 75.0]; // 4 rusuk kanan mengapit kuping kanan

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

// ==============================================================================
// 7. MODUL: BODI BAWAH (MAIN BASE ENCLOSURE)
// ==============================================================================
module sigas_base_y_nepel() {
    difference() {
        union() {
            // A. Cangkang Dinding & Lantai Utama (Ruang Gas Bertingkat Y = 19..69, PCB Y = 0..88)
            difference() {
                stepped_enclosure_shell(base_h, 0);
                
                // Rongga Ruang Kiri: Ruang Solenoid 2W-025-08 (Lebar Bersih 48.0 mm, Y = 22.0..66.0)
                translate([wall_t, gas_y0 + wall_t, floor_t])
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
            
            // C. Dinding Sekat Samping Pengapit Balok Kuningan (Tinggi 17.6 mm sebatas balok 19.1 mm agar bebas koil Ø 41.8 mm!)
            // Ditempatkan di Y=25.9..28.2 & Y=59.8..62.1; berhenti di Z = 20.1 mm (>5.0 mm celah aman di bawah koil hitam Z=25.1!)
            for (sy_b = [25.9, box_d - 28.2]) {
                translate([wrench_x0 - 0.8, sy_b, floor_t - 0.5])
                    cube([13.8 - (wrench_x0 - 0.8), 2.3, sol_block_z - 1.5]);
                translate([42.6, sy_b, floor_t - 0.5])
                    cube([(partition_x + 0.5) - 42.6, 2.3, sol_block_z - 1.5]);
            }
                
            // D. 4 Tiang Spacer M3 PCB Pertinak 9.2 x 7.0 cm (Tinggi 15.0 mm / 1.5 cm, Pitch 68.0 x 58.0 mm)
            // Posisi aktual lubang: X = 62.0 & 130.0 mm (tepi 3.35mm di kiri), Y = 15.0 & 73.0 mm (tepi 5.20mm di depan)
            for (sx = [0, pcb_mount_dx]) {
                for (sy = [0, pcb_mount_dy]) {
                    translate([pcb_x0 + pcb_hole_off_x + sx, pcb_y0 + pcb_hole_off_y + sy, floor_t - 0.5]) {
                        cylinder(d=8.0, h=pcb_post_h + 0.5);
                        cylinder(d1=11.0, d2=8.0, h=4.0); // Kaki penyangga anti-patah di lantai
                    }
                }
            }

            // E. 4 Kubah Pelindung Soket Pengepas Tirus Tertutup di Lantai Dalam (Kedap 100%, 0 Lubang Tembus)
            // Tinggi atap Z = 7.2 mm: menyisakan 1.8 mm atap solid kedap & ~1.0 mm bebas dari sisi balok kuningan!
            for (i = [0 : len(shear_pins) - 1]) {
                p = shear_pins[i];
                dx_l = (i < 2) ? 5.1 : 5.5;
                dx_w = (i < 2) ? 10.2 : 11.0;
                translate([p[0] - dx_l, p[1] - 6.8, floor_t - 0.5])
                    cube([dx_w, 13.6, 7.2 - floor_t + 0.5]);
            }

            // F. Bantalan Penguat Dinding Dalam di Belakang Ceruk Klep Ngetrep Samping (Tebal sisa >= 3.4 mm)
            translate([wall_t - 0.4, side_klep_y0 - 1.5, floor_t - 0.5])
                cube([2.0, (side_klep_y1 - side_klep_y0) + 3.0, 10.0]);
            translate([box_w - wall_t - 1.6, side_klep_y0 - 1.5, floor_t - 0.5])
                cube([2.0, (side_klep_y1 - side_klep_y0) + 3.0, 10.0]);

            // G. 4 Pilar Rel Penjepit Vertikal "Diapit" (Depan-Belakang x Kiri-Kanan, Support-Free 45°)
            // Membentuk bibir pengapit luar & dalam di kedua sisi bukaan agar visor tutup atas ngeslide turun!
            for (end_sign = [-1, 1]) {
                y_out  = (end_sign == -1) ? gas_y0 : (gas_y1 - rail_front_lip_t);
                y_in   = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + rail_slot_w) : (gas_y1 - rail_front_lip_t - rail_slot_w - rail_back_lip_t);
                // Jembatan solid menyambung bibir dalam rel ke dinding luar / sekat X=51 (mencegah pulau terpisah!)
                y_bridge = (end_sign == -1) ? (gas_y0 + wall_t - 0.5) : (gas_y1 - rail_front_lip_t - rail_slot_w - rail_back_lip_t);
                for (lr = [-1, 1]) {
                    rx_wall = (lr == -1) ? (wrench_x0 - 0.5) : (wrench_x1 - rail_lip_in_x);
                    // Bibir Pengapit Luar (sejajar dinding luar Y=19.0 & 69.0) + Kaki miring 45° ke bawah
                    hull() {
                        translate([rx_wall, y_out, rail_z0])
                            cube([rail_lip_in_x + 0.5, rail_front_lip_t, base_h - rail_z0]);
                        translate([lr == -1 ? (wrench_x0 - 0.5) : wrench_x1 - 0.2, y_out, rail_z0 - rail_lip_in_x])
                            cube([0.7, rail_front_lip_t, 0.2]);
                    }
                    // Bibir Pengapit Dalam (menjepit sisi koil & menempel kokoh ke boss kiri / sekat kanan X=51)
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
                    // Jembatan sambung di ujung rel sebelah dinding pilar (X = 3..8.9 di kiri, X = 47.5..52 di kanan)
                    bx0 = (lr == -1) ? wall_t : (wrench_x1 + rail_slot_in_x);
                    bw  = (lr == -1) ? (wrench_x0 - rail_slot_in_x - wall_t) : (partition_x + 1.0 - (wrench_x1 + rail_slot_in_x));
                    translate([bx0, y_bridge, rail_z0 - 0.5])
                        cube([bw, rail_back_lip_t + 1.0, base_h - rail_z0 + 0.5]);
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
        
        // 2. BUKAAN ZONA KUNCI PAS TERBUKA LEBAR (X = 9.2 .. 47.2) + ALUR CELAH BUKA REL & JENDELA KUNCI
        // Pertama potong bukaan utama terlebih dahulu untuk bibir luar/dalam rel
        translate([wrench_x0, gas_y0 - 1, floor_t])
            cube([wrench_x1 - wrench_x0, wall_t + 2, rail_z0 - floor_t]);
        translate([wrench_x0, gas_y1 - wall_t - 1, floor_t])
            cube([wrench_x1 - wrench_x0, wall_t + 2, rail_z0 - floor_t]);
        // Bukaan tengah antar ujung bibir rel (Z = rail_z0 .. base_h+2, X = 12.2 .. 44.2)
        translate([wrench_x0 + rail_lip_in_x, gas_y0 - 1, rail_z0 - 0.5])
            cube([(wrench_x1 - wrench_x0) - 2*rail_lip_in_x, wall_t + 2, base_h - rail_z0 + 3]);
        translate([wrench_x0 + rail_lip_in_x, gas_y1 - wall_t - 1, rail_z0 - 0.5])
            cube([(wrench_x1 - wrench_x0) - 2*rail_lip_in_x, wall_t + 2, base_h - rail_z0 + 3]);

        // Potong celah buka vertikal rel (Y=20.1..22.5 & Y=65.5..67.9, dari atap Z=44 turun ke tumpuan Z=23.8)
        // Plus corong pemandu 45° di mulut atas (Z=42.8..44) & jendela pengunci klik di bibir luar rel!
        for (end_sign = [-1, 1]) {
            y_slot_c = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + rail_slot_w/2) : (gas_y1 - rail_front_lip_t - rail_slot_w/2);
            y_out_cut= (end_sign == -1) ? (gas_y0 - 0.5) : (gas_y1 - rail_front_lip_t - 0.5);
            for (lr = [-1, 1]) {
                sx0 = (lr == -1) ? (wrench_x0 - rail_slot_in_x) : (wrench_x1 - rail_lip_in_x - 0.2);
                sx_w = rail_lip_in_x + rail_slot_in_x + 0.2;
                // Celah saluran rel utama (lebar 2.4 mm, dasar rata tumpuan di Z = 23.8 mm)
                translate([sx0, y_slot_c - rail_slot_w/2, rail_z0 + 0.2])
                    cube([sx_w, rail_slot_w, base_h - rail_z0 + 2]);
                // Corong lead-in miring di mulut atas Z=42.8..44.5 agar visor gampang masuk
                translate([sx0, y_slot_c, base_h - 1.2])
                    hull() {
                        translate([0, -rail_slot_w/2, 0]) cube([sx_w, rail_slot_w, 0.2]);
                        translate([0, -rail_slot_w/2 - 0.45, 1.4]) cube([sx_w, rail_slot_w + 0.9, 0.2]);
                    }
                // Jendela Pengunci Klik di Bibir Luar Rel (Atap 45° Anti-Support, Z = 28.4 .. 32.8)
                wx_lock = (lr == -1) ? (wrench_x0 + 0.4) : (wrench_x1 - 2.4);
                hull() {
                    translate([wx_lock, y_out_cut, 28.4])
                        cube([2.0, rail_front_lip_t + 1.0, 3.6]);
                    translate([wx_lock + 0.5, y_out_cut, 32.8])
                        cube([1.0, rail_front_lip_t + 1.0, 0.2]);
                }
            }
        }

        // 3. TAKIK LANTAI RAPI DI BAWAH HEX (FLOOR JAW-RELIEF, Y = 19.0..22.8 & 65.2..69.0)
        // Membebaskan rahang bawah kunci pas 16mm agar leluasa mengayun dari samping maupun depan!
        translate([wrench_x0 + 2.0, gas_y0 - 1, -1])
            rounded_box((wrench_x1 - wrench_x0) - 4.0, (floor_relief_y - gas_y0) + 1, floor_t + 2, 3.0);
        translate([wrench_x0 + 2.0, box_d - floor_relief_y, -1])
            rounded_box((wrench_x1 - wrench_x0) - 4.0, (floor_relief_y - gas_y0) + 1, floor_t + 2, 3.0);
        
        // 4. Lubang 2 Baut Solenoid Diagonal (Ø 5.0 mm Slot + Countersink Rata Z = 0 untuk Sekrup M4/M5)
        // House mur Ø 7.85 mm sejajar alas duduk kokoh di bibir Ø 5.0..7.85 mm; kepala sekrup tenggelam rata di Z = 0
        // sehingga lantai Braket di bawahnya tetap 100% datar solid 5.0 mm tanpa perlu emboss cekungan!
        translate([sol_cx, sol_cy, 0]) {
            // Lubang 1: Kiri Belakang (-X, +Y)
            translate([-sol_hole_dx/2, sol_hole_dy/2, 0]) {
                hull() {
                    translate([0, 0, -1]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                    translate([0, 1.0, -1]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                }
                hull() {
                    translate([0, 0, -0.1]) cylinder(d1=8.8, d2=sol_hole_dia, h=2.1);
                    translate([0, 1.0, -0.1]) cylinder(d1=8.8, d2=sol_hole_dia, h=2.1);
                }
            }
            // Lubang 2: Kanan Depan (+X, -Y)
            translate([sol_hole_dx/2, -sol_hole_dy/2, 0]) {
                hull() {
                    translate([0, 0, -1]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                    translate([0, -1.0, -1]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                }
                hull() {
                    translate([0, 0, -0.1]) cylinder(d1=8.8, d2=sol_hole_dia, h=2.1);
                    translate([0, -1.0, -0.1]) cylinder(d1=8.8, d2=sol_hole_dia, h=2.1);
                }
            }
        }
        
        // 5. Lubang Pilot Sekrup M3 (Ø 2.8 mm x Dalam 12.5 mm) di 4 Tiang Spacer PCB (X=62/130, Y=15/73 mm)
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

        // 6. Lubang Soket Barel DC 12V (2.1 x 5.5 mm, Drat M8x1 Double-Flat Anti-Putar) di Area 1 Dinding Depan (-Y)
        translate([dc_jack_x, 0, dc_jack_z]) {
            rotate([-90, 0, 0]) {
                // Lubang tembus M8x1 dengan 2 bidang rata atas-bawah (7.45 mm) anti-putar & bebas support
                intersection() {
                    translate([0, 0, -1.5])
                        cylinder(d=dc_jack_dia, h=wall_t + 3.0);
                    translate([0, 0, wall_t/2])
                        cube([dc_jack_dia + 2.0, dc_jack_flat, wall_t + 4.0], center=true);
                }
                // Ceruk tipis penuntun kepala soket Ø 10.0 mm di permukaan luar (sedalam 0.35 mm)
                translate([0, 0, -1.0])
                    cylinder(d=dc_flange_dia + 0.5, h=1.35);
            }
        }
        // Label "12V DC" Debossed di Atas Soket Barel pada Dinding Depan (-Y = 0)
        translate([dc_jack_x, 0.6, dc_jack_z + 9.2])
            rotate([90, 0, 0])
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

        // 8. Celah Kabel Koil Solenoid di Sekat Pemisah (Lebar 9.2 mm, pusat grommet Ø 8.5 mm berada 26.5 mm dari atas tabung koil!)
        // Puncak tabung koil = floor_t (3.0) + sol_block_z (19.1) + sol_neck_h (3.0) + sol_coil_h (36.0) = 61.10 mm
        // Titik tengah kabel = 61.10 - 26.50 = 34.60 mm (dasar lengkung U-slot Ø 9.2 mm berada di Z = 34.60 - 4.60 = 30.00 mm)
        sol_cable_cz = floor_t + sol_block_z + sol_neck_h + sol_coil_h - sol_cable_from_top; // Z = 34.60 mm
        translate([partition_x - 1, sol_cy, 0]) {
            hull() {
                translate([0, 0, sol_cable_cz])
                    rotate([0, 90, 0])
                    cylinder(d=sol_slot_w, h=partition_t + 2);
                translate([0, -sol_slot_w/2, base_h + 1])
                    cube([partition_t + 2, sol_slot_w, 1.0]);
            }
        }
            
        // 9. Ventilasi Drain Gas Lantai di Bawah Solenoid
        for (vy = [-15.0, 15.0]) {
            translate([sol_cx, sol_cy + vy, -1])
                cylinder(d=6.5, h=floor_t + 3);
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

        // 12. Lubang Sakelar Push Button 12.30 mm ("OVERRIDE / MUTE") di Dinding Samping Kanan (+X = 165.0 mm)
        // Dilengkapi puncak teardrop 45° anti-support & chamfer bibir luar rapi (18mm di atas braket!)
        translate([box_w - wall_t - 1.5, btn_side_y, btn_side_z]) {
            rotate([0, 90, 0]) {
                cylinder(d=btn_hole_dia, h=wall_t + 3.0);
                // Puncak teardrop 45° di titik atas (-X pada sistem rotasi = +Z dunia) agar cetak 100% bebas support
                hull() {
                    cylinder(d=btn_hole_dia, h=wall_t + 3.0);
                    translate([-btn_hole_dia/2 - 0.5, 0, 0])
                        cylinder(d=1.2, h=wall_t + 3.0);
                }
                // Chamfer bibir luar dinding kanan (X = 164.0 .. 165.8)
                translate([0, 0, wall_t + 0.5])
                    cylinder(d1=btn_hole_dia, d2=btn_hole_dia + 3.2, h=1.4);
            }
        }
        // Label "OVERRIDE" Debossed di Dinding Samping Kanan di Atas Tombol (Z = 39.5 mm)
        translate([box_w - 0.6, btn_side_y, btn_side_z + 10.2])
            rotate([90, 0, 90])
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
    visor_leg_drop = base_h - (rail_z0 + 0.6); // Turun ke Z_asm = 24.8 mm (clears tumpuan dasar 24.4 mm sebesar 0.4 mm)
    visor_clr      = 0.20; // Celah slip-fit presisi pada rel pengapit & jendela
    tongue_t       = rail_slot_w - 0.55; // 1.85 mm masuk leluasa diapit saluran rel 2.40 mm (lebih aman koil!)
    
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
            
            // C. Visor Pelindung Koil + Lidah Rel "Diapit" + Klip Pegas Pengunci Otomatis (Depan & Belakang)
            // Saat tutup dipasang dari atas ke bawah, lidah rel kanan-kiri masuk celah C-channel lalu "klik" terkunci!
            for (end_sign = [-1, 1]) {
                y_face_out = (end_sign == -1) ? gas_y0 : (gas_y1 - wall_t + 0.22);
                y_tongue   = (end_sign == -1) ? (gas_y0 + rail_front_lip_t + 0.20) : (gas_y1 - rail_front_lip_t - 0.20 - tongue_t);
                y_tooth_in = (end_sign == -1) ? y_tongue : (y_tongue + tongue_t - 0.2);
                y_tooth_pk = (end_sign == -1) ? (y_tongue - 0.95) : (y_tongue + tongue_t + 0.95);
                center_x0  = wrench_x0 + rail_lip_in_x + visor_clr; // 12.40 mm
                center_w   = (wrench_x1 - wrench_x0) - 2*(rail_lip_in_x + visor_clr); // 31.60 mm

                difference() {
                    union() {
                        // 1. Badan Utama Visor Tengah (Sejajar muka luar Y=19.0 / Y=69.0 di antara bibir rel)
                        difference() {
                            translate([center_x0, y_face_out, -visor_leg_drop])
                                cube([center_w, wall_t - 0.22, visor_leg_drop + 0.5]);
                            // Potongan Arch Trapesium 45° (Naik ke Z_asm = 28.0 mm di tengah, bebas overhang saat cetak!)
                            translate([sol_cx, y_face_out + wall_t/2, -visor_leg_drop - 0.1])
                                hull() {
                                    translate([0, 0, 3.8]) cube([24.0, wall_t + 2, 0.2], center=true);
                                    translate([0, 0, -0.5]) cube([30.0, wall_t + 2, 0.2], center=true);
                                }
                        }
                        // 2. Lidah Rel Kiri & Kanan (Tebal 1.96mm menjorok masuk saluran C-channel 2.4mm di bodi utama)
                        for (lr = [-1, 1]) {
                            tx0 = (lr == -1) ? (wrench_x0 - 0.05) : (wrench_x1 - rail_lip_in_x - 1.4);
                            tw  = rail_lip_in_x + 1.45;
                            translate([tx0, y_tongue, -visor_leg_drop])
                                cube([tw, tongue_t, visor_leg_drop + 0.5]);

                            // Gigi Pengunci Rel Klip Pegas (Ramp masuk bawah + pengait 45° atas di Z_asm = 28.4..32.8 mm!)
                            tx_lk = (lr == -1) ? (wrench_x0 + 0.55) : (wrench_x1 - 2.25);
                            hull() {
                                translate([tx_lk, min(y_tooth_in, y_tooth_in), -visor_leg_drop + 3.4])
                                    cube([1.7, 0.2, 4.6]);
                                translate([tx_lk, min(y_tooth_pk, y_tooth_in), -visor_leg_drop + 4.8])
                                    cube([1.7, abs(y_tooth_pk - y_tooth_in) + 0.1, 2.0]);
                            }
                        }
                    }
                    // 3. Celah Lengan Pegas Vertikal 0.75mm x Panjang 16.5mm di Ujung Bawah Visor (Lentur saat ngeklik!)
                    for (fx = [wrench_x0 + rail_lip_in_x + 0.5, wrench_x1 - rail_lip_in_x - 1.25]) {
                        translate([fx, gas_y0 - 2, -visor_leg_drop - 0.5])
                            cube([0.75, gas_y1 - gas_y0 + 4, 16.5]);
                    }
                }
            }
            
            // D. Dinding Penahan Kantong OLED (Integrated Under-Lid OLED Cradle)
            // Mengelilingi rongga PCB OLED 28.2 x 28.0 mm
            translate([oled_cx, oled_cy, ceiling_z - cradle_h]) {
                difference() {
                    // Blok luar cradle
                    translate([-(oled_pocket_w/2 + cradle_wall_t), -(oled_pocket_h/2 + cradle_wall_t), 0])
                        rounded_box(oled_pocket_w + 2*cradle_wall_t, oled_pocket_h + 2*cradle_wall_t, cradle_h + 0.5, 2.0);
                        
                    // Rongga dalam tempat masuk OLED dari bawah
                    translate([-oled_pocket_w/2, -oled_pocket_h/2, -0.5])
                        cube([oled_pocket_w, oled_pocket_h, cradle_h + 1.0]);
                }
                
                // 2 Tiang Baut Tambahan M2 di Sudut Bawah (Opsional jika ingin dibaut)
                for (ox = [-oled_pocket_w/2 + 2.0, oled_pocket_w/2 - 2.0]) {
                    translate([ox, -oled_pocket_h/2 - 1.5, 0])
                        cylinder(d=5.0, h=cradle_h + 0.5);
                }
            }
            
            // E. Dudukan Ngetrep Buzzer Sirine Industrial (Ø 22.7 mm Piezo Buzzer Sleeve & Posts)
            translate([buzzer_cx, buzzer_cy, ceiling_z - buzzer_cradle_h]) {
                difference() {
                    union() {
                        // Kerah silinder luar penampung bodi buzzer
                        cylinder(d=buzzer_cradle_od, h=buzzer_cradle_h + 0.1);
                        // 2 Tiang Baut Kuping Buzzer (Pitch 29.8 mm)
                        for (ey = [-buzzer_ear_pitch/2, buzzer_ear_pitch/2]) {
                            translate([0, ey, 0])
                                cylinder(d=6.5, h=buzzer_cradle_h + 0.1);
                        }
                    }
                    // Rongga silinder bodi buzzer (Dia 23.2 mm ngetrep pas)
                    translate([0, 0, -0.5])
                        cylinder(d=buzzer_cradle_id, h=buzzer_cradle_h + 1.0);
                        
                    // Celah jalur kabel buzzer (Wire exit notch ke arah -X)
                    translate([-buzzer_cradle_od/2 - 1.0, -3.5, -0.5])
                        cube([buzzer_cradle_od/2 + 2.0, 7.0, buzzer_cradle_h + 1.0]);
                }
            }

            // F. Dudukan Ngetrep Anti-Putar Modul Rotary Encoder KY-040 (Smart Cooking Timer)
            // Mengunci bodi persegi metal (13.6 mm) & sudut belakang PCB (19.4 mm) sambil membebaskan jalur kabel OLED!
            translate([ky_cx, ky_cy, 0]) {
                // 1. Kerah Persegi Pengunci Bodi Metal Encoder (Z = ceiling_z - 5.0 .. ceiling_z)
                translate([0, 0, ceiling_z - 5.0])
                difference() {
                    translate([-ky_body_sq/2 - 1.8, -ky_body_sq/2 - 1.8, 0])
                        rounded_box(ky_body_sq + 3.6, ky_body_sq + 3.6, 5.1, 1.5);
                    translate([-ky_body_sq/2, -ky_body_sq/2, -0.5])
                        cube([ky_body_sq, ky_body_sq, 6.0]);
                    // Buka sisi -X untuk jalur kaki solder pin header
                    translate([-ky_body_sq/2 - 2.5, -ky_body_sq/2 + 1.2, -0.5])
                        cube([3.0, ky_body_sq - 2.4, 6.0]);
                }
                // 2. Penjepit Sudut Belakang PCB KY-040 (Bentang Dalam Y = 19.4 mm, X = +2.5 .. +9.7 mm, Tinggi 7.6 mm)
                for (sy = [-ky_pcb_w/2 - 1.8, ky_pcb_w/2]) {
                    translate([2.5, sy, ceiling_z - 7.6])
                        cube([7.2, 1.8, 7.7]);
                }
                // Dinding stopper belakang PCB (+X = +9.7 mm)
                translate([9.7, -ky_pcb_w/2 - 1.8, ceiling_z - 7.6])
                    cube([1.8, ky_pcb_w + 3.6, 7.7]);
            }

            // G. Dudukan & Pengunci Sensor Suhu DHT22 (Integrated Under-Lid DHT22 Cradle)
            // Menahan bodi DHT22 (15.30 x 25.20 x 7.80 mm) dari bawah tanpa lem:
            // Bahu shelf +Y menahan kuping baut di Z = (lid_h - 1.8) - 5.8 = 10.9 mm (ada lubang pilot M2.5/M3!),
            // dinding samping menjepit bodi hingga Z = 7.8 mm (+ snap-nib 45° bebas support), & sisi -Y terbuka untuk 4 pin!
            translate([dht_cx, dht_cy, 0]) {
                dht_wall_t = 1.8;
                dht_cradle_bot = (lid_h - 1.80) - dht_depth - 1.10; // Z = 16.7 - 7.8 - 1.1 = 7.80 mm
                dht_tab_seat_z = (lid_h - 1.80) - dht_front_step;    // Z = 16.7 - 5.8 = 10.90 mm
                difference() {
                    union() {
                        // Kerangka kotak luar cradle (dari Z=dht_cradle_bot hingga plafon dalam ceiling_z + 0.2)
                        translate([-(dht_pocket_w/2 + dht_wall_t), -(dht_pocket_h/2 + dht_wall_t), dht_cradle_bot])
                            rounded_box(dht_pocket_w + 2*dht_wall_t, dht_pocket_h + dht_tab_l + 2*dht_wall_t, (ceiling_z + 0.2) - dht_cradle_bot, 1.5);
                    }
                    // 1. Potong rongga dalam bodi kisi + kuping atas (15.70 x 26.00 mm)
                    translate([-dht_pocket_w/2, -dht_pocket_h/2, dht_cradle_bot - 1.0])
                        cube([dht_pocket_w, dht_pocket_h + dht_tab_l, (ceiling_z + 2.0) - dht_cradle_bot]);
                    // 2. Buka celah -Y untuk jalan 4 kaki pin (11.2 mm lebar di tengah, sisakan pipi penahan tepi!)
                    translate([-5.6, -(dht_pocket_h/2 + dht_wall_t + 1.0), dht_cradle_bot - 1.0])
                        cube([11.2, dht_wall_t + 3.0, (ceiling_z + 1.5) - dht_cradle_bot]);
                }
                // 3. Shelf penyangga kuping baut (+Y = +10.2 .. +15.8 mm) turun dari plafon ke Z = 10.90 mm
                translate([-dht_pocket_w/2 - 0.1, dht_pocket_h/2, dht_tab_seat_z])
                    cube([dht_pocket_w + 0.2, dht_tab_l + 0.1, (ceiling_z + 0.2) - dht_tab_seat_z]);
                // 4. Dua tonjolan snap-fit 45° di dinding kiri-kanan untuk menahan belakang bodi (Z = 7.9 .. 8.8 mm)
                for (side = [-1, 1]) {
                    for (py = [-5.0, 5.0]) {
                        translate([side * dht_pocket_w/2, py, 8.35])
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
        
        // 3. Jendela Layar OLED 0.96" SSD1306 (Lurus Rata / Flush Tanpa Menjorok)
        // Ukuran bukaan kaca aktual: 27.0 x 15.55 mm (Tembus Penuh dari Plafon ke Luar!)
        translate([oled_cx, oled_cy, lid_h/2])
            cube([oled_win_w, oled_win_h, lid_h * 3], center=true);
            
        // 4. Alur Snap Kancing Klem Tutup Belakang OLED di Dinding Samping Cradle
        translate([oled_cx, oled_cy, ceiling_z - 2.8]) {
            for (sx = [-oled_pocket_w/2 - 0.8, oled_pocket_w/2 + 0.8]) {
                translate([sx, 0, 0])
                    cube([1.8, 14.0, 1.4], center=true);
            }
        }
        
        // Lubang Pilot 2 Baut M2 Sudut Bawah Cradle
        for (ox = [-oled_pocket_w/2 + 2.0, oled_pocket_w/2 - 2.0]) {
            translate([oled_cx + ox, oled_cy - oled_pocket_h/2 - 1.5, ceiling_z - cradle_h - 1])
                cylinder(d=1.8, h=cradle_h + 2);
        }
        
        // 5. Lubang Poros Drat M7 Modul Rotary Encoder KY-040 (Ø 7.30 mm) + Skala Dial Timer di Atas Tutup
        translate([ky_cx, ky_cy, 0]) {
            translate([0, 0, -2])
                cylinder(d=ky_bush_dia, h=lid_h + 10);
            // Ceruk tipis 0.5 mm di plafon dalam agar drat M7 menonjol keluar 4.5 mm untuk mur pengunci
            translate([0, 0, ceiling_z - 0.5])
                cylinder(d=12.4, h=1.0);
            // 12 Garis Indeks Skala Putar Timer (Radius 9.2 .. 11.2 mm di luar kenop Ø 15 mm)
            for (a = [0 : 30 : 330]) {
                rotate([0, 0, a])
                translate([9.2, -0.4, lid_h - 0.5])
                    cube([2.0, 0.8, 1.0]);
            }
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
        
        // Lubang Pilot 2 Baut M2/M2.5 Kuping Buzzer (Pitch 29.8 mm)
        for (ey = [-buzzer_ear_pitch/2, buzzer_ear_pitch/2]) {
            translate([buzzer_cx, buzzer_cy + ey, ceiling_z - buzzer_cradle_h - 1])
                cylinder(d=2.0, h=buzzer_cradle_h + 2.0);
        }
        
        // 7. Kisi Konveksi Panas Koil Solenoid di Bagian Atas Kiri (Di atas koil 41.8mm)
        for (lx = [-16 : 8 : 16]) {
            translate([sol_cx + lx, sol_cy - 12, -2])
                cube([3.0, 24.0, lid_h + 10]);
        }
        
        // 8. Teks "SIGAS" Debossed 0.8mm
        translate([oled_cx, cy1 + 6.0, lid_h - 0.8])
            linear_extrude(height = 1.0)
            text("SIGAS", size=6.5, font="Arial:style=Bold", halign="center", valign="center");
            
        // 9. Label Kenop Putar "TIMER MASAK" Debossed 0.6mm di Bawah Dial KY-040
        translate([ky_cx, ky_cy + 14.2, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("TIMER MASAK", size=2.5, font="Arial:style=Bold", halign="center", valign="center");

        // 10. Jendela Tembus & Kantong Dudukan Sensor Suhu DHT22 (Di Kiri OLED: X = 71.5, Y = 39.0)
        translate([dht_cx, dht_cy, 0]) {
            // a. Jendela tembus atas memamerkan penuh kisi ventilasi DHT22 (14.30 x 19.00 mm)
            translate([0, 0, lid_h/2])
                cube([dht_win_w, dht_win_h, lid_h * 3], center=true);
            // b. Kantong ceruk 1.20 mm masuk ke plafon atas (Z = 15.50 .. 16.70 mm, bezel luar kokoh 1.80 mm)
            translate([0, 0, ceiling_z + dht_recess_up/2 - 0.1])
                cube([dht_pocket_w, dht_pocket_h, dht_recess_up + 0.3], center=true);
            // c. Lubang baut pilot M2.5/M3 pada shelf kuping DHT22 (2.27 mm di atas bahu kisi -> total 12.47 mm dari pusat)
            // Kedalaman berhenti di Z = 17.0 mm (aman menyisakan kulit atas 1.50 mm tanpa tembus luar!)
            translate([0, dht_pocket_h/2 + 2.27, (lid_h - 1.80) - dht_front_step - 0.5])
                cylinder(d=2.2, h=(lid_h - 1.50) - ((lid_h - 1.80) - dht_front_step - 0.5));
        }

        // 11. Label Teks "DHT22" Debossed 0.6mm di Bawah Jendela DHT22
        translate([dht_cx, dht_cy - dht_win_h/2 - 4.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("DHT22", size=2.4, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// ==============================================================================
// 9. MODUL: TUTUP BELAKANG PENAHAN OLED (OLED BACK CLAMP COVER)
// ==============================================================================
module sigas_oled_back_cover() {
    clamp_w = oled_pocket_w - 0.4; // 27.8 mm (clearance 0.2mm per sisi)
    clamp_h = oled_pocket_h - 0.4; // 27.6 mm
    clamp_t = 2.0;                 // Tebal plat penutup
    
    difference() {
        union() {
            // Plat Utama Penekan PCB OLED
            rounded_box(clamp_w, clamp_h, clamp_t, 1.5);
            
            // 2 Kancing Pengunci Snap-Fit Elastis di Kiri & Kanan
            for (sx = [-0.6, clamp_w - 0.6]) {
                translate([sx, clamp_h/2 - 6.0, 0.4])
                    cube([1.2, 12.0, 1.2]);
            }
            
            // Rusuk Penguat & Grip Jari di Sisi Luar (Penetrasi 0.2mm solid)
            for (gy = [4.0 : 3.5 : clamp_h - 10.0]) {
                translate([3.0, gy, clamp_t - 0.2])
                    cube([clamp_w - 6.0, 1.2, 1.0]);
            }
            
            // Telinga Baut Tambahan di Sisi Bawah (Overlap penuh dengan plat)
            for (ex = [3.5, clamp_w - 3.5]) {
                translate([ex, 0, 0])
                    cylinder(d=5.0, h=clamp_t);
            }
        }
        
        // 1. JENDELA CELAH PIN HEADER 4-PIN OLED (VCC, GND, SCL, SDA)
        // Terbuka lebar di sisi atas (+Y) agar kepala kabel JST / DuPont 4-pin masuk leluasa
        translate([clamp_w/2 - 7.5, clamp_h - 8.5, -1])
            cube([15.0, 10.0, clamp_t + 3]);
            
        // 2. Lubang Baut M2 Pengikat Tambahan
        for (ex = [3.5, clamp_w - 3.5]) {
            translate([ex, -0.5, -1])
                cylinder(d=2.4, h=clamp_t + 3);
        }
        
        // Celah fleksibilitas snap clip di kiri & kanan
        for (sx = [0.8, clamp_w - 1.6]) {
            translate([sx, clamp_h/2 - 6.5, -1])
                cube([0.8, 13.0, clamp_t + 3]);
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

    difference() {
        union() {
            // A & B. Pelat Punggung 5.0 mm + Dinding Cradle Keliling Bertingkat 4.5 mm x Tinggi 16.5 mm
            difference() {
                stepped_enclosure_shell(cradle_wall_h, cradle_tol + cradle_wall);
                // Rongga dalam pas keliling kontur bertingkat boks (alas Z = cradle_floor_t = 5.0 mm)
                translate([0, 0, cradle_floor_t])
                    stepped_enclosure_shell(cradle_wall_h + 6, cradle_tol);
            }

            // C. 4 Kuping Sayap Outrigger Tebal 4.5 mm (Pasang Suction Cup Lantai ATAU Sekrup Dinding)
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
            // Ditempatkan tepat mengapit kiri & kanan lubang sayap (luar radius bebas jari mur Ø 13 mm!)
            for (side = [-1, 1]) {
                gx_in   = (side == -1) ? x_outer_L : (x_outer_R - 3.0);
                gx_out  = (side == -1) ? (-wing_stud_offset - 2.0) : (box_w + wing_stud_offset - 1.0);
                gy_list = (side == -1) ? gusset_y_L : gusset_y_R;
                gw      = (side == -1) ? 2.5 : 3.0;
                for (gy = gy_list) {
                    hull() {
                        // Tumpuan tinggi menyatu ke dinding cradle 15.5 mm
                        translate([gx_in, gy, wing_t - 0.5])
                            cube([3.0, gw, cradle_wall_h - wing_t + 0.5]);
                        // Landasan miring lebar ke sayap 4.5 mm
                        translate([gx_out, gy, 0])
                            cube([3.0, gw, wing_t]);
                    }
                }
            }

            // E. 4 Menara Pin Pengepas Tirus Halus dari Lantai Braket (Tanpa Kait Bawah, Anti-Nyangkut!)
            // Membagi beban geser X/Y secara merata sekaligus menuntun boks otomatis pas saat ditekan turun!
            for (p = shear_pins) {
                translate([p[0], p[1], cradle_floor_t - 0.4])
                    tapered_shear_lug(bw=6.8, bd=10.6, tw=4.4, td=8.2, h=shear_pin_h + 0.4);
            }
        }

        // --- PEMOTONGAN BUKAAN SELANG/KABEL, ZONA KUNCI PAS, CELAH JARI, & LUBANG BAUT ---

        // 1. Bukaan Penuh Zona Kunci Pas & Selang Gas Depan (-Y) & Belakang (+Y) Tembus Sampai Alas Z=0
        // Membebaskan total muka X=9.2..47.2 agar kunci pas & selang bebas 100% tanpa halangan bibir braket!
        translate([wrench_x0, -cradle_tol - cradle_wall - 1, -1])
            cube([wrench_x1 - wrench_x0, floor_relief_y + cradle_tol + cradle_wall + 1, cradle_wall_h + 8]);
        translate([wrench_x0, box_d - floor_relief_y, -1])
            cube([wrench_x1 - wrench_x0, floor_relief_y + cradle_tol + cradle_wall + 1, cradle_wall_h + 8]);

        // Sisi Belakang (+Y) ruang elektronik terbuka di atas bibir 3 mm (Z >= 8.0 mm)
        translate([51.5, box_d + cradle_tol - 1.0, cradle_floor_t + 3.0])
            cube([box_w - 59.5, cradle_wall + 2.5, cradle_wall_h + 6]);

        // 3. Rendahkan Dinding Samping di Sekitar 4 Kuping agar Jari Bebas Memutar Mur Knurling Ø 13 mm
        // Sisi kiri menjaga sudut Y=14.15..19.5 & Y=68.5..73.85 tetap utuh penuh 16.5 mm (anti-gigi tipis!)
        for (side = [-1, 1]) {
            cx_cut   = (side == -1) ? (x_outer_L - 1) : (box_w + cradle_tol - 0.5);
            y_ranges = (side == -1) ? [[19.5, 31.0], [57.0, 68.5]] : [[wing_y_R[0] - 7.8, wing_y_R[0] + 7.8], [wing_y_R[1] - 7.8, wing_y_R[1] + 7.8]];
            for (yr = y_ranges) {
                translate([cx_cut, yr[0], wing_t + 2.8])
                    cube([cradle_wall + 2.0, yr[1] - yr[0], cradle_wall_h + 6]);
            }
        }

        // 4. Bentuk Jendela & Celah Lengan Cantilever Klep Pengunci Samping (Y = 33.2 .. 54.8)
        // Membentuk lengan pegas horizontal panjang 21.3 mm x tebal 2.2 mm yang elastis & awet!
        for (side = [-1, 1]) {
            cx_cut = (side == -1) ? (x_outer_L - 1) : (box_w + cradle_tol - 0.5);
            // A. Celah bawah pemisah dari lantai 5.0 mm (Z = 5.0 .. 6.2 mm sepanjang 33.2 .. 54.8)
            translate([cx_cut, 33.2, cradle_floor_t])
                cube([cradle_wall + 2.0, 21.6, 1.3]);
            // B. Tipiskan bagian luar lengan menjadi 2.2 mm agar lentur aman (safety factor 3x PETG!)
            cx_thin = (side == -1) ? (x_outer_L - 1) : (box_w + cradle_tol + 2.2);
            translate([cx_thin, 33.2, cradle_floor_t + 1.0])
                cube([cradle_wall - 1.2, 21.6, cradle_wall_h + 6]);
            // C. Celah vertikal pemisah ujung depan lengan dari pilar Y=33.2 (Y = 33.2 .. 34.6)
            translate([cx_cut, 33.2, cradle_floor_t])
                cube([cradle_wall + 2.0, 1.4, cradle_wall_h + 6]);
        }

        // 5. Lubang Terusan Ventilasi Drain Gas di Bawah Solenoid (Ø 6.5 mm, lantai braket tetap solid 5.0 mm!)
        for (vy = [-15.0, 15.0]) {
            translate([sol_cx, sol_cy + vy, -1])
                cylinder(d=6.5, h=cradle_floor_t + 2);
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

    // F. Gigi Klep Pengunci Cepat (45° Ramah Masuk + 65° Kunci Kuat Bawah) & Tuas Tarik Lebar Ergonomis
    // Posisi Z mengikuti boks yang duduk pada Z = cradle_floor_t (5.0 mm)!
    for (side = [-1, 1]) {
        // Ceruk boks berada pada Z_rakit = 5.0 + 3.5 .. 5.0 + 10.3 = 8.5 .. 15.3 mm
        bx_arm = (side == -1) ? -cradle_tol : (box_w + cradle_tol);
        tooth_dir = (side == -1) ? 1.25 : -1.25;
        base_embed = (side == -1) ? -0.6 : 0.6;
        translate([bx_arm + base_embed, 36.5, 0])
            hull() {
                // Pangkal di lengan pegas: Z = 8.5 .. 14.8 mm
                translate([0, 0, cradle_floor_t + side_klep_z0])
                    cube([0.2, 12.0, 6.3]);
                // Puncak gigi masuk ke ceruk boks: bawah curam ~65° (anti jatuh!), atas landai 45° (auto-klik!)
                translate([tooth_dir - base_embed, 0.8, cradle_floor_t + side_klep_z0 + 0.6])
                    cube([0.2, 10.4, 4.3]);
            }

        // Tuas Kuping Tarik Jempol Lebar (Y = 34.4 .. 41.0, menonjol keluar 3.5 mm dengan grip nyaman!)
        tx_arm = (side == -1) ? (x_outer_L + 2.3) : (box_w + cradle_tol + 2.2);
        pull_out = (side == -1) ? -5.8 : 5.8;
        translate([tx_arm, 34.4, cradle_floor_t + 1.4])
            hull() {
                cube([0.2, 6.6, cradle_wall_h - cradle_floor_t - 2.0]);
                translate([pull_out, 0.8, 0])
                    cube([0.2, 5.0, cradle_wall_h - cradle_floor_t - 2.0]);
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
    // 4. Ring Atas (~1.0 mm) + Mur Hex & Kubah Acorn Nut (Puncak Z_lokal = 75.50 mm!)
    color([0.78, 0.80, 0.84]) {
        translate([0, 0, coil_z0 + sol_coil_h])
            cylinder(d=20.0, h=sol_washer_t);
        translate([0, 0, coil_z0 + sol_coil_h + sol_washer_t]) {
            cylinder(d=14.0, h=6.5, $fn=6);
            translate([0, 0, 6.5]) cylinder(d=11.0, h=5.0);
            translate([0, 0, 11.5]) scale([1, 1, 0.89]) sphere(d=11.0);
        }
    }
    // 5. Sepasang Nozle Kuningan Ø 13.5 mm x Panjang Duri 23.1 mm (Terpasang pada Drat G1/4" = 12mm)
    for (side = [-1, 1]) {
        translate([0, side * (sol_block_y/2), nepel_center_z - floor_t])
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
}

module sigas_assembled_pcb_realistic() {
    // 1. Papan PCB Bolong Pertinak 92.0 x 70.0 x 1.6 mm (Profil Bertingkat Asli + 4 Lubang M3 68x58 mm)
    difference() {
        color([0.64, 0.40, 0.20])
        union() {
            // Area matriks utama (X = 0 .. 75.5 mm, Y = 0 .. 70.0 mm)
            cube([75.5, pcb_d, pcb_t]);
            // Lidah tab kanan bertingkat (X = 75.0 .. 92.0 mm, Y = 5.5 .. 64.5 mm sesuai foto asli)
            translate([75.0, 5.5, 0])
                cube([pcb_w - 75.0, pcb_d - 11.0, pcb_t]);
        }
        // 4 Lubang sekrup M3 (Ø 3.0 mm pada X = 3.35 & 71.35 mm, Y = 6.00 & 64.00 mm)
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
            // Konektor JST-XH Putih 4-Pin Input Relay + Lengkung Kabel Kuning/Biru/Hitam/Merah
            color([0.94, 0.94, 0.92])
                translate([17.5, 1.2, 1.6])
                cube([12.5, 5.8, 6.5]);
        }
        // Busur Kabel Sinyal Input Relay (Kuning, Biru, Hitam, Merah) masuk ke PCB di depan
        for (wi = [0 : 3]) {
            wcols = [[0.95, 0.80, 0.12], [0.12, 0.38, 0.88], [0.12, 0.12, 0.14], [0.88, 0.16, 0.16]];
            color(wcols[wi])
            hull() {
                translate([19.2 + wi * 2.54, 3.5, 5.5 + 6.5]) sphere(d=1.7, $fn=12);
                translate([18.0 + wi * 2.2, -2.5, 4.5]) sphere(d=1.7, $fn=12);
                translate([19.0 + wi * 2.2, 1.5, 1.0]) sphere(d=1.7, $fn=12);
            }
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

    // 6. Kabel Jumper Daya Merah Melengkung dari Terminal Hijau ke Terminal Relay Biru (Sesuai Foto!)
    color([0.88, 0.14, 0.16]) {
        hull() {
            translate([80.0, 51.0, pcb_t + 9.5]) sphere(d=2.3, $fn=14);
            translate([74.0, 55.5, pcb_t + 14.0]) sphere(d=2.3, $fn=14);
        }
        hull() {
            translate([74.0, 55.5, pcb_t + 14.0]) sphere(d=2.3, $fn=14);
            translate([62.0, 50.0, pcb_t + 14.0]) sphere(d=2.3, $fn=14);
        }
        hull() {
            translate([62.0, 50.0, pcb_t + 14.0]) sphere(d=2.3, $fn=14);
            translate([51.0, 48.5, pcb_t + 13.0]) sphere(d=2.3, $fn=14);
        }
    }

    // 7. Modul RTC DS3231 Tegak + Dudukan Baterai Koin CR2032 Hitam/Perak & 3 Soket JST-XH Putih di Sisi Belakang (+Y)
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

// Modul Visual Realistis Rotary Encoder Switch KY-040 + Kenop Putar Timer (Titik Z=0 pada permukaan bawah plafon lid)
module ky040_rotary_encoder_realistic() {
    // 1. PCB Hitam KY-040 (26.2 x 18.8 x 1.6 mm) di bawah bodi metal encoder
    color([0.10, 0.11, 0.13])
        translate([-16.7, -9.4, -8.1])
        cube([26.2, 18.8, 1.6]);
    // 2. Bodi Persegi Metal Encoder (12.6 x 13.2 x 6.5 mm)
    color([0.78, 0.80, 0.83])
        translate([-6.3, -6.6, -6.5])
        cube([12.6, 13.2, 6.5]);
    // 3. Leher Drat M7 x 7.0 mm + Mur Hex Pengunci M7 di Atas Tutup + Poros Putar Ø 6.0 mm
    color([0.82, 0.84, 0.88]) {
        cylinder(d=6.8, h=7.0);
        translate([0, 0, lid_top_t - 0.4])
            cylinder(d=11.0, h=2.0, $fn=6);
        cylinder(d=6.0, h=16.5);
    }
    // 4. Kenop Topi Putar Timer Masakan (Ø 15.0 mm x 16.5 mm) + Garis Indikator Putih
    color([0.16, 0.18, 0.22])
        translate([0, 0, lid_top_t + 2.0]) {
            cylinder(d=15.0, h=14.5);
            cylinder(d1=16.2, d2=15.0, h=2.5);
        }
    color([0.95, 0.75, 0.20])
        translate([0, 2.0, lid_top_t + 16.2])
        cube([1.4, 5.0, 0.8], center=true);
    // 5. 5 Pin Header Siku (CLK, DT, SW, +, GND) mengarah ke -X
    color([0.85, 0.75, 0.25])
        for (py = [-5.08, -2.54, 0, 2.54, 5.08]) {
            translate([-22.0, py, -7.3])
                rotate([0, 90, 0])
                cylinder(d=0.65, h=6.5);
        }
}

// Modul Visual Realistis Sakelar Push Button Logam 12 mm ("OVERRIDE / MUTE") di Dinding Samping Kanan
module side_override_button_realistic() {
    rotate([0, 90, 0]) {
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

// Modul Visual Realistis Soket Barel DC Gold 2.1 x 5.5 mm (M8x1, Kepala Ø 10x3.8 mm, Panjang Total 18 mm)
module dc_barrel_socket_12v_realistic() {
    rotate([-90, 0, 0]) {
        // 1. Kepala Flange Hitam Luar (Ø 10.0 mm x 3.8 mm di luar dinding Y <= 0)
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
        
    // 2. Bodi Bawah + Sakelar Override Samping + Soket Barel 12V DC & Aviation Plug GX12-3 Depan
    color([0.22, 0.28, 0.38]) sigas_base_y_nepel();
    translate([box_w, btn_side_y, btn_side_z])
        side_override_button_realistic();
    translate([dc_jack_x, 0, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    
    // 3. Tutup Atas (Terangkat +62mm Exploded View) + Modul Rotary Timer KY-040 + Sensor DHT22
    translate([0, 0, base_h + 62])
        color([0.28, 0.36, 0.48, 0.88]) sigas_lid_y_nepel();
    translate([ky_cx, ky_cy, base_h + 62 + lid_h - lid_top_t])
        ky040_rotary_encoder_realistic();
    translate([dht_cx, dht_cy, base_h + 62 + lid_h - 1.80 - 14.0])
        dht22_sensor_realistic();
        
    // 4. Modul Layar OLED 0.96" + Tutup Belakang OLED
    translate([oled_cx - oled_pocket_w/2 + 0.2, oled_cy - oled_pocket_h/2 + 0.2, base_h + 62 + lid_h - lid_top_t - 2.8]) {
        // Layar Kaca OLED & PCB Biru
        color([0.1, 0.4, 0.8]) cube([27.0, 27.0, 1.6]);
        color([0.05, 0.05, 0.05]) translate([0, (27.0 - 15.55)/2, 1.6]) cube([27.0, 15.55, 1.2]);
        // Tutup Belakang Klem OLED (Exploded turun 14mm)
        translate([0, 0, -14.0])
            color([0.15, 0.65, 0.75]) sigas_oled_back_cover();
    }
        
    // 5. Katup Solenoid 2W-025-08 Realistis (Terduduk di dalam ruang gas kiri)
    translate([sol_cx, sol_cy, floor_t])
        solenoid_2w025_assembly_y();
        
    // 6. PCB Bolong Komposit Lengkap (Terduduk di Standoff Ruang Kanan)
    translate([pcb_x0, pcb_y0, floor_t + pcb_post_h])
        sigas_assembled_pcb_realistic();
        
    // 7. Modul Buzzer Sirine Industrial Ø 22.7 mm Realistis + Klem Belakang
    translate([buzzer_cx, buzzer_cy, base_h + 62 + lid_h - lid_top_t - buzzer_body_h - 6.0]) {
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
    translate([box_w, btn_side_y, btn_side_z])
        side_override_button_realistic();
    translate([dc_jack_x, 0, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    translate([0, 0, base_h])
        color([0.28, 0.36, 0.48, 0.94]) sigas_lid_y_nepel();
    translate([ky_cx, ky_cy, base_h + lid_h - lid_top_t])
        ky040_rotary_encoder_realistic();
    translate([dht_cx, dht_cy, base_h + lid_h - 1.80])
        dht22_sensor_realistic();
    translate([sol_cx, sol_cy, floor_t])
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
    translate([box_w, btn_side_y, btn_side_z])
        side_override_button_realistic();
    translate([dc_jack_x, 0, dc_jack_z])
        dc_barrel_socket_12v_realistic();
    translate([gx12_x, 0, gx12_z])
        gx12_3pin_aviation_socket_realistic();
    translate([sol_cx, sol_cy, floor_t])
        solenoid_2w025_assembly_y();
    translate([pcb_x0, pcb_y0, floor_t + pcb_post_h])
        sigas_assembled_pcb_realistic();
}
