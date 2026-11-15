// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - STEAMPreneur SMK 2026
// BERKAS: SIGAS_External_Nepel_Enclosure.scad
// VARIAN: Solenoid 2W-025-08 Internal dengan Nepel Keluar Sumbu Y (Depan-Belakang)
// FITUR REKAYASA INDUSTRIAL TERBARU:
// 1. Aliran Gas Sumbu Y (Tegak lurus sumbu X): Nepel masuk dari belakang, keluar ke depan
// 2. Kotakan Menjorok ke Dalam (Recessed Pockets Pas Diameter Hex):
//    - Lebar kotakan = 26.0 mm (aman untuk selang gas 24.6 mm, leluasa klem selang)
//    - Celah U-slot 14.5 mm tembus penuh dinding dalam
//    - Duri selang 13.5 mm (26.14 mm) menonjol keluar melewati batas bodi boks
// 3. Drop-In U-Cradle: Pasang valve + nepel dari atas tanpa bongkar nepel
// 4. Data Jangka Sorong Aktual:
//    - Balok kuningan: 37.15 (Y) x 28.55 (X) x 9.90 (Z) mm
//    - Baut bawah: bentang dY = 28.00 mm, dX = 20.16 mm, baut M4/M5 (5.0 mm)
//    - Koil: Dia 41.80 mm, tinggi 36.00 mm (tepat di tengah balok kuningan)
// 5. Dual-Chamber Bulkhead: Sekat isolasi penuh 3.0 mm (Ruang Gas Kiri & Elektronik Kanan)
// 6. Sistem OLED Presisi & Anti-Jatuh Tanpa Lem:
//    - Jendela kaca rata / flush 27.0 x 15.55 mm (tanpa lekukan menjorok)
//    - Tumpuan terintegrasi di sisi dalam plafon menahan kaca dari depan
//    - Tutup Belakang Klem OLED (Snap-in + Slot 4-pin header pas kabel JST/DuPont)
// 7. Lubang Sakelar Push Button 12.30 mm & Label Multi-Aksi "RESET / MUTE"
// 8. Sistem Braket Dinding Quick-Release & 4 Kaki Datar Boks (Anti-Goyang di Meja)
// ==============================================================================

$fn = 60; // Resolusi silinder halus

// ==============================================================================
// 1. PARAMETER DIMENSI UTAMA (Satuan: mm)
// ==============================================================================
box_w       = 165.0;  // Lebar total boks (Kiri: Ruang Gas 48mm, Kanan: Ruang PCB 108mm)
box_d       = 88.0;   // Kedalaman total boks (Sumbu Y: Arah Aliran Gas)
base_h      = 44.0;   // Tinggi bodi bawah
lid_h       = 16.0;   // Tinggi tutup atas (total tinggi boks tertutup = 60 mm)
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
// 2. PARAMETER KATUP SOLENOID 2W-025-08 (DATA JANGKA SORONG)
// ==============================================================================
sol_block_x   = 28.55; // Lebar balok kuningan (Sumbu X)
sol_block_y   = 37.15; // Panjang balok kuningan searah aliran (Sumbu Y)
sol_block_z   = 9.90;  // Tinggi dasar balok kuningan (Sumbu Z)
sol_coil_dia  = 41.80; // Diameter silinder koil hitam (41.79 mm)
sol_coil_h    = 36.00; // Tinggi koil hitam
sol_coil_nut_h= 6.00;  // Tinggi mur pengunci atas koil

// Titik Pusat Katup Solenoid di Ruang Kiri
sol_cx = wall_t + gas_bay_w / 2; // X = 3.0 + 24.0 = 27.0 mm (tengah ruang gas simetris)
sol_cy = box_d / 2;              // Y = 44.0 mm (tengah sumbu Y)

// Lubang Baut Pengikat di Bawah Balok (Diagonal 34.5 mm, dY = 28.0 mm, dX = 20.16 mm)
sol_hole_dx   = 20.16; // Bentang baut sumbu X
sol_hole_dy   = 28.00; // Bentang baut sumbu Y
sol_hole_dia  = 5.00;  // Lubang tembus baut M4 / M5 (diameter 5.0 mm)

// Nepel Kuningan Selang Gas (Data Jangka Sorong)
nepel_hex_af  = 16.00; // Ukuran kunci pas heksagonal (16 mm)
nepel_hex_diag= nepel_hex_af / cos(30); // Diagonal ujung sudut hex = 18.48 mm
nepel_hex_len = 6.50;  // Panjang bagian hex
nepel_barb_od = 13.50; // Diameter luar duri selang (13.5 mm)
nepel_ext_len = 26.14; // Panjang duri selang dari hex ke ujung (26.14 mm)
nepel_center_z= floor_t + 9.5;  // Ketinggian as lubang nepel (12.5 mm dari alas, U-slot berada 2.25mm di atas lantai)

// Kotakan Menjorok ke Dalam (Recessed Pockets Akses Selang Gas & Hexagonal)
pocket_w      = 26.0;  // Lebar kotakan (26.0 mm >= 24.6 mm, anti-seret & leluasa klem selang)
pocket_depth  = 15.0;  // Kedalaman kotakan menjorok (15.0 mm)
u_slot_dia    = 14.5;  // Diameter celah U nepel (clearance 1.0mm untuk duri 13.5mm)

// ==============================================================================
// 3. PARAMETER PCB UTAMA (DATA JANGKA SORONG 72.10 x 93.00 mm) & KONTROL
// ==============================================================================
// Tiang Baut Sudut Boks (M3 - Konsentris dengan Radius Sudut corner_r = 5.0 mm)
boss_od        = 8.5;    // Diameter tiang sudut pengunci tutup (radius 4.25 mm)
cx1 = corner_r;          // X tiang kiri = 5.0 mm
cx2 = box_w - corner_r;  // X tiang kanan = 160.0 mm
cy1 = corner_r;          // Y tiang depan = 5.0 mm
cy2 = box_d - corner_r;  // Y tiang belakang = 83.0 mm
screw_m3_pilot = 2.8;
screw_m3_clear = 3.4;
screw_m3_head  = 6.2;

// Sistem Interlocking Tiang Sudut (Pin Pemandu Tutup Masuk ke Bodi Bawah)
interlock_h        = 2.8; // Ketinggian pin menjorok masuk ke bawah (2.8 mm)
interlock_pin_d    = 5.2; // Diameter luar pin penuntun di tutup atas (5.2 mm)
interlock_socket_d = 5.8; // Diameter lubang soket penerima di bodi bawah (clearance 0.3mm/sisi)

// Parameter PCB Bolong Komposit (ESP32 + Relay 2ch + RTC + Terminal + JST)
pcb_w          = 93.00;  // Lebar PCB (Sumbu X) hasil ukur jangka sorong
pcb_d          = 72.10;  // Kedalaman PCB (Sumbu Y) hasil ukur jangka sorong
pcb_t          = 1.60;   // Ketebalan plat PCB fenolik / FR4
pcb_post_h     = 6.00;   // Ketinggian standoff lantai (ruang bebas solder bawah)

// Posisi Dudukan PCB di Ruang Kanan
pcb_x0         = partition_x + partition_t + 4.5; // X = 51.0 + 3.0 + 4.5 = 58.5 mm
pcb_y0         = (box_d - pcb_d) / 2;             // Y = (88.0 - 72.10) / 2 = 7.95 mm

// 4 Titik Standoff Sudut PCB (Offset 4.5 mm dari tepi PCB)
pcb_mount_dx   = pcb_w - 9.0; // 84.0 mm
pcb_mount_dy   = pcb_d - 9.0; // 63.1 mm

// Jendela Port Micro-USB ESP32 (Dinding Belakang +Y)
usb_center_x   = pcb_x0 + 70.0; // Tepat segaris dengan port USB ESP32 di PCB
usb_win_w      = 14.0;          // Lebar jendela USB (cukup untuk kepala kabel)
usb_win_h      = 8.5;           // Tinggi jendela USB

// Jendela Jalur Kabel Sensor Satelit (MQ-6 Pod & DHT22) di Dinding Depan (-Y)
sensor_port_x  = pcb_x0 + 26.0; // Di depan deretan soket JST sensor
sensor_port_w  = 20.0;          // Lebar slot harness kabel
sensor_port_h  = 8.5;

// ==============================================================================
// 4. PARAMETER ANTARMUKA TUTUP ATAS (OLED, TOMBOL, BUZZER)
// ==============================================================================
oled_cx        = partition_x + partition_t + elec_bay_w/2; // Tengah ruang elektronik (X = 108.0 mm)
oled_cy        = 35.0;   // Y tengah OLED
oled_win_w     = 27.0;   // Lebar bukaan kaca OLED (27.0 mm spesifik jangka sorong)
oled_win_h     = 15.55;  // Tinggi bukaan kaca OLED (15.55 mm spesifik jangka sorong)
oled_pocket_w  = 28.2;   // Lebar rongga tumpuan penahan PCB OLED
oled_pocket_h  = 28.0;   // Panjang rongga tumpuan penahan PCB OLED
oled_pocket_dp = 3.2;    // Kedalaman kantong dudukan OLED (PCB 1.6mm + kaca 1.4mm)

btn_hole_dia   = 12.30;  // Diameter lubang sakelar push button (12.30 mm spesifik)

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
// 5. PARAMETER SISTEM BRAKET DINDING & REL BAWAH (HEAVY-DUTY INDUSTRIAL SLIDER)
// ==============================================================================
dovetail_w_top  = 16.0;  // Lebar atas rel male dovetail (dipertebal gagah!)
dovetail_w_base = 22.0;  // Lebar dasar rel male dovetail (sangat kokoh!)
dovetail_depth  = 5.0;   // Tebal/ketinggian rel dovetail menonjol dari lantai boks
dovetail_pitch  = 72.0;  // Jarak bentang antar sumbu rel (Sumbu X)
dovetail_len    = 72.0;  // Panjang rel geser (Sumbu Y)
foot_pad_h      = dovetail_depth; // Ketinggian bantalan rel bawah

// Braket Dinding Heavy-Duty Quick-Release
bracket_w       = 120.0; // Lebar plat braket dinding (Sumbu X)
bracket_h       = 80.0;  // Panjang plat braket dinding (Sumbu Y)
bracket_t       = 4.0;   // Ketebalan plat dasar braket (4.0 mm rigid solid)
bracket_track_w = 28.0;  // Lebar masing-masing balok rel betina
bracket_track_h = 10.0;  // Ketinggian total balok rel dari dasar dinding (10.0 mm industrial)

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

module hex_pocket(af, h) {
    cylinder(d = af / cos(30), h = h, $fn = 6);
}

module dovetail_male_rail(length, clearance=0) {
    w_t = dovetail_w_top - clearance;
    w_b = dovetail_w_base - clearance;
    dp  = dovetail_depth;
    difference() {
        rotate([90, 0, 0])
        linear_extrude(height = length) {
            polygon(points=[
                [-w_b/2,  0.5],
                [ w_b/2,  0.5],
                [ w_t/2, -dp],
                [-w_t/2, -dp]
            ]);
        }
        // Ujung Masuk Bevel Chamfer 45 deg Halus (Lead-in ke Braket pada Y = -length)
        translate([0, -length, -dp])
            rotate([-45, 0, 0])
            cube([w_b + 4.0, 3.5, 3.5], center=true);
    }
}

// ==============================================================================
// 7. MODUL: BODI BAWAH (MAIN BASE ENCLOSURE)
// ==============================================================================
module sigas_base_y_nepel() {
    difference() {
        union() {
            // A. Cangkang Dinding & Lantai Utama
            difference() {
                rounded_box(box_w, box_d, base_h, corner_r);
                
                // Rongga Ruang Kiri: Ruang Solenoid 2W-025-08 (Lebar Bersih 48.0 mm)
                translate([wall_t, wall_t, floor_t])
                    cube([gas_bay_w, box_d - 2*wall_t, base_h + 2]);
                    
                // Rongga Ruang Kanan: Ruang Elektronik (Lebar Bersih 108.0 mm)
                translate([partition_x + partition_t, wall_t, floor_t])
                    rounded_box(elec_bay_w, box_d - 2*wall_t, base_h + 2, corner_r - 1.5);
            }
            
            // B. 4 Tiang Sudut Solid Pengunci Tutup M3
            for (p = [[cx1, cy1], [cx2, cy1], [cx1, cy2], [cx2, cy2]]) {
                translate([p[0], p[1], floor_t - 0.5])
                    cylinder(d=boss_od, h=base_h - floor_t + 0.5);
            }
            
            // C. Dinding Solid Kotakan Menjorok ke Dalam (Recessed Bay Enclosure)
            // Kotakan Depan (Y = 0 ke Y = pocket_depth)
            translate([sol_cx - pocket_w/2 - wall_t, 0, floor_t - 0.5])
                cube([pocket_w + 2*wall_t, pocket_depth + wall_t, base_h - floor_t + 0.5]);
            // Kotakan Belakang (Y = box_d - pocket_depth ke Y = box_d)
            translate([sol_cx - pocket_w/2 - wall_t, box_d - pocket_depth - wall_t, floor_t - 0.5])
                cube([pocket_w + 2*wall_t, pocket_depth + wall_t, base_h - floor_t + 0.5]);
                
            // D. Standoff 4 Sudut PCB Bolong (72.10 x 93.00 mm) + Cradle Guide Ledges
            translate([pcb_x0 + 4.5, pcb_y0 + 4.5, floor_t - 0.5]) {
                for (sx = [0, pcb_mount_dx]) {
                    for (sy = [0, pcb_mount_dy]) {
                        translate([sx, sy, 0]) {
                            cylinder(d=7.0, h=pcb_post_h + 0.5);
                            // Bibir pemandu sudut (L-cradle guide lip)
                            translate([sx == 0 ? -4.0 : 0, sy == 0 ? -4.0 : 0, pcb_post_h])
                                cube([4.0, 4.0, 2.0]);
                        }
                    }
                }
            }
            
            // E. Sepasang Rel Slider Dovetail Jantan Bawah (Heavy-Duty Industrial Slider)
            // Bersih, lurus, dan mulus tanpa balok penghalang melintang
            for (dx = [-dovetail_pitch/2, dovetail_pitch/2]) {
                translate([box_w/2 + dx, (box_d + dovetail_len)/2, 0])
                    dovetail_male_rail(length = dovetail_len, clearance = 0);
            }
        }
        
        // --- PROSES PEMOTONGAN LUBANG & KOTAKAN ---
        
        // 1. Lubang Pilot Baut M3 di 4 Tiang Sudut + Soket Interlocking Pin Tutup
        for (p = [[cx1, cy1], [cx2, cy1], [cx1, cy2], [cx2, cy2]]) {
            // Lubang ulir pilot M3 ke bawah
            translate([p[0], p[1], base_h - 24])
                cylinder(d=screw_m3_pilot, h=26);
            // Lubang soket penerima pin penuntun tutup atas (Interlocking Female Socket)
            translate([p[0], p[1], base_h - interlock_h - 0.4])
                cylinder(d=interlock_socket_d, h=interlock_h + 1.0);
        }
        
        // 2. KOTAKAN MENJOROK KE DALAM (RECESSED POCKETS)
        // Rongga Kotakan Depan (Anti-Nabrak Hexagonal 16mm)
        translate([sol_cx - pocket_w/2, -1, floor_t])
            cube([pocket_w, pocket_depth + 1, base_h + 2]);
        // Rongga Kotakan Belakang
        translate([sol_cx - pocket_w/2, box_d - pocket_depth, floor_t])
            cube([pocket_w, pocket_depth + 1, base_h + 2]);
            
        // 3. CELAH U-SLOT DROP-IN UNTUK NEPEL KUNINGAN (SUMBU Y)
        // U-Slot Depan (Gas OUT ke Kompor) - Tembus Penuh Dinding Y = pocket_depth .. pocket_depth + wall_t
        translate([sol_cx, pocket_depth - 2, nepel_center_z]) {
            rotate([-90, 0, 0])
                cylinder(d=u_slot_dia, h=wall_t + 4);
            translate([-u_slot_dia/2, 0, 0])
                cube([u_slot_dia, wall_t + 4, base_h]);
        }
        // U-Slot Belakang (Gas IN dari Tabung) - Tembus Penuh Dinding Y = (box_d - pocket_depth - wall_t) .. (box_d - pocket_depth)
        translate([sol_cx, box_d - pocket_depth - wall_t - 2, nepel_center_z]) {
            rotate([-90, 0, 0])
                cylinder(d=u_slot_dia, h=wall_t + 4);
            translate([-u_slot_dia/2, 0, 0])
                cube([u_slot_dia, wall_t + 4, base_h]);
        }
        
        // 4. Lubang 2 Baut Solenoid Diagonal di Bawah Lantai
        translate([sol_cx, sol_cy, -1]) {
            // Lubang baut 1: Kiri Belakang (-X, +Y)
            translate([-sol_hole_dx/2, sol_hole_dy/2, 0]) {
                hull() {
                    cylinder(d=sol_hole_dia, h=floor_t + 8);
                    translate([0, 1.5, 0]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                }
                cylinder(d=8.5, h=floor_t);
            }
            // Lubang baut 2: Kanan Depan (+X, -Y)
            translate([sol_hole_dx/2, -sol_hole_dy/2, 0]) {
                hull() {
                    cylinder(d=sol_hole_dia, h=floor_t + 8);
                    translate([0, -1.5, 0]) cylinder(d=sol_hole_dia, h=floor_t + 8);
                }
                cylinder(d=8.5, h=floor_t);
            }
        }
        
        // 5. Lubang Pilot Baut M3 di 4 Sudut Standoff PCB
        translate([pcb_x0 + 4.5, pcb_y0 + 4.5, floor_t + pcb_post_h - 8]) {
            for (sx = [0, pcb_mount_dx]) {
                for (sy = [0, pcb_mount_dy]) {
                    translate([sx, sy, 0])
                        cylinder(d=screw_m3_pilot, h=10);
                }
            }
        }

        // 6. Jendela Port Micro-USB ESP32 (Dinding Belakang +Y - Segaris Port ESP32)
        translate([usb_center_x - usb_win_w/2, box_d - wall_t - 2, floor_t + pcb_post_h + pcb_t + 0.5])
            cube([usb_win_w, wall_t + 4, usb_win_h]);
            
        // 7. Jendela Jalur Kabel Sensor Satelit (MQ-6 & DHT22) di Dinding Depan (-Y)
        translate([sensor_port_x - sensor_port_w/2, -1, floor_t + pcb_post_h + 1.0])
            cube([sensor_port_w, wall_t + 2, sensor_port_h]);

        // 8. Celah Kabel Pemicu Solenoid di Sekat Pemisah
        translate([partition_x - 1, sol_cy - 6, base_h - 10])
            cube([partition_t + 2, 12.0, 12.0]);
            
        // 9. Ventilasi Drain Gas Lantai di Bawah Solenoid
        for (vy = [-16, 16]) {
            translate([sol_cx, sol_cy + vy, -1])
                cylinder(d=6.5, h=floor_t + 3);
        }
        
        // 10. 4 Lubang Baut M4 Pengunci Boks ke 4 Mur Pendukung di Braket Dinding
        // Posisi segaris presisi 1:1 saat boks meluncur mentok ke stopper bawah
        for (dx = [-dovetail_pitch/2, dovetail_pitch/2]) {
            for (ny = [22.0, 66.0]) {
                by = (box_d - dovetail_len)/2 + ny; // Y = 8.0 + 22.0 = 30.0 mm dan Y = 74.0 mm
                // Lubang tembus baut M4 (Dia 4.5 mm)
                translate([box_w/2 + dx, by, -dovetail_depth - 1.0])
                    cylinder(d=4.5, h=dovetail_depth + floor_t + 2.0);
                // Counterbore kepala baut M4 di lantai dalam boks (Dia 8.5 mm, kedalaman 3.0 mm)
                translate([box_w/2 + dx, by, 0])
                    cylinder(d=8.5, h=floor_t + 5.0);
            }
        }
    }
}

// ==============================================================================
// 8. MODUL: TUTUP ATAS (TOP LID ENCLOSURE - INTEGRATED OLED CRADLE)
// ==============================================================================
module sigas_lid_y_nepel() {
    ceiling_z = lid_h - lid_top_t; // Z = 16 - 3 = 13.0 mm
    cradle_wall_t = 1.8;
    cradle_h = 4.2;
    
    difference() {
        union() {
            // A. Cangkang Dinding & Plafon Tutup Atas
            difference() {
                rounded_box(box_w, box_d, lid_h, corner_r);
                
                // Rongga Ruang Kiri (Koil Solenoid 41.8mm)
                translate([wall_t, wall_t, -2])
                    cube([gas_bay_w, box_d - 2*wall_t, ceiling_z + 2]);
                    
                // Rongga Ruang Kanan (Elektronik)
                translate([partition_x + partition_t, wall_t, -2])
                    rounded_box(elec_bay_w, box_d - 2*wall_t, ceiling_z + 2, corner_r - 1.5);
            }
            
            // B. 4 Tiang Sudut Solid di Tutup (Lid Bosses)
            for (p = [[cx1, cy1], [cx2, cy1], [cx1, cy2], [cx2, cy2]]) {
                translate([p[0], p[1], 0])
                    cylinder(d=boss_od, h=lid_h);
                // Pin Pemandu Menonjol Masuk ke Bodi Bawah
                translate([p[0], p[1], -interlock_h])
                    cylinder(d=interlock_pin_d, h=interlock_h + 0.1);
            }
            
            // C. Dinding Solid Kotakan Menjorok ke Dalam di Tutup (Recessed Bay Enclosure)
            translate([sol_cx - pocket_w/2 - wall_t, 0, 0])
                cube([pocket_w + 2*wall_t, pocket_depth + wall_t, ceiling_z]);
            translate([sol_cx - pocket_w/2 - wall_t, box_d - pocket_depth - wall_t, 0])
                cube([pocket_w + 2*wall_t, pocket_depth + wall_t, ceiling_z]);
            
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
        }
        
        // --- PROSES PEMOTONGAN LUBANG PADA TUTUP ---
        
        // 1. Rongga Kotakan Menjorok ke Dalam (Depan & Belakang) di Tutup
        translate([sol_cx - pocket_w/2, -1, -2])
            cube([pocket_w, pocket_depth + 1, lid_h + 4]);
        translate([sol_cx - pocket_w/2, box_d - pocket_depth, -2])
            cube([pocket_w, pocket_depth + 1, lid_h + 4]);
            
        // 2. 4 Lubang Baut Tembus Sudut M3 Countersunk
        for (p = [[cx1, cy1], [cx2, cy1], [cx1, cy2], [cx2, cy2]]) {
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
        
        // 5. Lubang Tombol Sakelar Push Button 12.30 mm
        translate([oled_cx, cy1 + 54.0, -2]) {
            cylinder(d=btn_hole_dia, h=lid_h + 10);
            translate([0, 0, lid_h - 1.2])
                cylinder(d=btn_hole_dia + 3.5, h=2.0); // Chamfer bibir luar rapi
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
            
        // 9. Label Tombol Multi-Aksi "RESET / MUTE" Debossed 0.6mm (Menggantikan "OVERRIDE")
        translate([oled_cx, cy1 + 64.0, lid_h - 0.6])
            linear_extrude(height = 1.0)
            text("RESET / MUTE", size=2.6, font="Arial:style=Bold", halign="center", valign="center");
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
// 10. MODUL: BRAKET DINDING HEAVY-DUTY SLIDER DENGAN 4 MUR PENDUKUNG
// ==============================================================================
module sigas_wall_bracket() {
    tol = 0.45;
    w_t = dovetail_w_top + tol;
    w_b = dovetail_w_base + tol;
    dp  = dovetail_depth + 0.3;
    
    difference() {
        union() {
            // A. Plat Tempel Dinding Datar Rigid Solid (120.0 x 80.0 x 4.0 mm)
            rounded_box(bracket_w, bracket_h, bracket_t, 4.0);
            
            // B. Sepasang Balok Rel Geser Tebal & Gagah (Dual Heavy-Duty Slider Tracks)
            for (dx = [-dovetail_pitch/2, dovetail_pitch/2]) {
                translate([bracket_w/2 + dx - bracket_track_w/2, 0, bracket_t - 0.2])
                    cube([bracket_track_w, bracket_h, bracket_track_h - bracket_t + 0.2]);
            }
            
            // C. Bibir Tumpuan Penahan Bawah Super Kokoh (Bottom Stopper Shelf di Y = 0)
            // Menahan seutuhnya beban boks bodi bawah, katup solenoid kuningan, dan PCB
            translate([bracket_w/2 - (bracket_w - 10)/2, 0, bracket_t - 0.2])
                cube([bracket_w - 10, 8.0, bracket_track_h - bracket_t + 0.2]);
        }
        
        // --- PEMOTONGAN ALUR REL DOVETAIL, CORONG PEMANDU, & 4 KANTONG MUR ---
        
        for (dx = [-dovetail_pitch/2, dovetail_pitch/2]) {
            // 1. Alur Geser Dovetail Betina Utama (dari Y = 6.0 mm s/d Atas)
            translate([bracket_w/2 + dx, 6.0, bracket_track_h])
                rotate([-90, 0, 0])
                linear_extrude(height = bracket_h - 5.0)
                polygon(points=[
                    [-w_b/2,  0.2],
                    [ w_b/2,  0.2],
                    [ w_t/2, -dp],
                    [-w_t/2, -dp]
                ]);
                
            // 2. Corong Pemandu Masuk (Funnel Lead-In Chamfer) di Mulut Atas
            // Memandu boks otomatis masuk mulus begitu diselipkan dari atas ("Langsung Slide")
            translate([bracket_w/2 + dx, bracket_h - 6.0, bracket_track_h])
                rotate([-90, 0, 0])
                linear_extrude(height = 7.0)
                polygon(points=[
                    [-(w_b/2 + 2.5),  0.3],
                    [ (w_b/2 + 2.5),  0.3],
                    [ (w_t/2 + 2.5), -dp - 0.5],
                    [-(w_t/2 + 2.5), -dp - 0.5]
                ]);
                
            // 3. 4 Kantong Mur Segi Enam M4 Pendukung (2 Kantong per Rel pada Y = 22 dan Y = 66 mm)
            for (ny = [22.0, 66.0]) {
                // Kantong Mur Segi Enam M4 (AF 7.2 mm, kedalaman 3.8 mm)
                translate([bracket_w/2 + dx, ny, bracket_track_h - dp - 0.2])
                    rotate([0, 0, 30])
                    hex_pocket(7.2, 3.8);
                // Lubang tembus baut M4 ke belakang
                translate([bracket_w/2 + dx, ny, -1])
                    cylinder(d=4.5, h=bracket_track_h + 2);
            }
        }
        
        // 4. 4 Lubang Baut Fischer Dinding M4/M5 (Countersunk dengan Slot Toleransi 2mm)
        for (sx = [12.0, bracket_w - 12.0]) {
            for (sy = [12.0, bracket_h - 12.0]) {
                hull() {
                    translate([sx, sy - 1.0, -1]) cylinder(d=4.8, h=bracket_t + 10);
                    translate([sx, sy + 1.0, -1]) cylinder(d=4.8, h=bracket_t + 10);
                }
                hull() {
                    translate([sx, sy - 1.0, bracket_t - 2.0]) cylinder(d1=4.8, d2=9.0, h=2.5);
                    translate([sx, sy + 1.0, bracket_t - 2.0]) cylinder(d1=4.8, d2=9.0, h=2.5);
                }
            }
        }
        
        // 5. Slot Jalur Pengikat Kabel (Cable Zip-Tie Slots) di Sisi Kiri & Kanan
        for (zy = [25.0, 55.0]) {
            translate([4.0, zy, -1]) cube([3.5, 9.0, bracket_t + 2]);
            translate([bracket_w - 7.5, zy, -1]) cube([3.5, 9.0, bracket_t + 2]);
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
    color([0.85, 0.72, 0.25]) {
        translate([-sol_block_x/2, -sol_block_y/2, 0])
            cube([sol_block_x, sol_block_y, sol_block_z]);
        translate([0, 0, sol_block_z])
            cylinder(d1=29.0, d2=26.0, h=3.0);
    }
    color([0.14, 0.14, 0.17]) {
        translate([0, 0, sol_block_z])
            cylinder(d=sol_coil_dia, h=sol_coil_h);
        translate([sol_coil_dia/2 - 4, -6, sol_block_z + 20])
            cube([6, 12, 12]);
    }
    color([0.85, 0.15, 0.15])
        translate([sol_coil_dia/2 + 4, -2.5, sol_block_z + 25])
        rotate([0, 90, 0]) cylinder(d=1.6, h=10, center=true);
    color([0.1, 0.1, 0.1])
        translate([sol_coil_dia/2 + 4, 2.5, sol_block_z + 25])
        rotate([0, 90, 0]) cylinder(d=1.6, h=10, center=true);
    color([0.78, 0.80, 0.84]) {
        translate([0, 0, sol_block_z + sol_coil_h]) cylinder(d=20.0, h=1.2);
        translate([0, 0, sol_block_z + sol_coil_h]) cylinder(d=10.5, h=sol_coil_nut_h + 1.0);
    }
    for (side = [-1, 1]) {
        translate([0, side * (sol_block_y/2), nepel_center_z - floor_t])
        rotate([side == 1 ? -90 : 90, 0, 0]) {
            color([0.85, 0.72, 0.25]) cylinder(d=nepel_hex_diag, h=nepel_hex_len, $fn=6);
            color([0.90, 0.76, 0.28]) {
                translate([0, 0, nepel_hex_len]) {
                    difference() {
                        union() {
                            cylinder(d=11.5, h=nepel_ext_len);
                            for (rz = [5.0, 12.0, 19.0]) {
                                translate([0, 0, rz]) cylinder(d1=nepel_barb_od, d2=11.4, h=4.5);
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
    color([0.65, 0.42, 0.22]) cube([pcb_w, pcb_d, pcb_t]);
    translate([1.5, 18.0, pcb_t]) color([0.1, 0.65, 0.25]) cube([10.0, 20.5, 10.0]);
    translate([13.5, 18.0, pcb_t]) {
        color([0.12, 0.12, 0.14]) cube([38.5, 50.5, 1.6]);
        for (rx = [2.5, 20.0]) {
            color([0.05, 0.45, 0.85]) translate([rx, 14.0, 1.6]) cube([16.0, 19.0, 15.0]);
        }
    }
    translate([55.0, 17.5, pcb_t]) {
        color([0.08, 0.08, 0.10]) cube([28.5, 51.5, 1.6]);
        color([0.78, 0.80, 0.84]) translate([5.2, 10.0, 1.6]) cube([18.0, 19.0, 3.0]);
        color([0.82, 0.85, 0.88]) translate([10.2, 45.5, 1.6]) cube([8.0, 6.5, 3.0]);
    }
}

// ==============================================================================
// 12. KONTROL TAMPILAN RENDERING (NUMERIK)
// ==============================================================================
// MODE = 0 : Assembly Exploded View (Tampilan Perakitan Lengkap)
// MODE = 1 : Print Bodi Bawah (Base Enclosure)
// MODE = 2 : Print Tutup Atas (Lid Enclosure - Terbalik rata di bed)
// MODE = 3 : Print Tutup Belakang OLED (OLED Back Clamp Cover)
// MODE = 4 : Print Braket Dinding Quick-Release (Wall Mount Bracket)
// MODE = 5 : Print Semua Sekaligus di Bed Printer 220x220 mm
// MODE = 6 : Print Klem Penahan Belakang Buzzer (Buzzer Clamp Bracket)

MODE = 0;

if (MODE == 0) {
    // 1. Braket Dinding Geser (Terduduk di Bawah Lantai Z = -18mm)
    translate([box_w/2 - bracket_w/2, box_d/2 - bracket_h/2, -18.0])
        color([0.18, 0.22, 0.30]) sigas_wall_bracket();
        
    // 2. Bodi Bawah
    color([0.22, 0.28, 0.38]) sigas_base_y_nepel();
    
    // 3. Tutup Atas (Terangkat +52mm Exploded View)
    translate([0, 0, base_h + 52])
        color([0.28, 0.36, 0.48, 0.88]) sigas_lid_y_nepel();
        
    // 4. Modul Layar OLED 0.96" + Tutup Belakang OLED
    translate([oled_cx - oled_pocket_w/2 + 0.2, oled_cy - oled_pocket_h/2 + 0.2, base_h + 52 + lid_h - lid_top_t - 2.8]) {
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
    translate([buzzer_cx, buzzer_cy, base_h + 52 + lid_h - lid_top_t - buzzer_body_h - 6.0]) {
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
    sigas_wall_bracket();
}
else if (MODE == 5) {
    sigas_base_y_nepel();
    translate([0, box_d + 12, lid_h])
        rotate([180, 0, 0])
        sigas_lid_y_nepel();
    translate([box_w + 12, 0, 0])
        sigas_wall_bracket();
    translate([box_w + 12, bracket_h + 12, 0])
        sigas_oled_back_cover();
    translate([box_w + 12, bracket_h + 12 + oled_pocket_h + 12, 0])
        sigas_buzzer_back_bracket();
}
else if (MODE == 6) {
    sigas_buzzer_back_bracket();
}
