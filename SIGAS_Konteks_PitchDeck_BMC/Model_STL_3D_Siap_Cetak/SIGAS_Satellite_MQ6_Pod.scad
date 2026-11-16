// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - STEAMPreneur SMK 2026
// BERKAS: SIGAS_Satellite_MQ6_Pod.scad
// KOMPONEN: Benda 2 - Casing Satelit Sensor Gas LPG (MQ-6 Floor Pod)
// FITUR REKAYASA:
// 1. Kisi Intake Gas LPG 360° Pelindung Air (Anti-Splash Floor Louvers):
//    - Posisi rendah menyapu lantai tempat gas LPG (lebih berat dari udara) mengumpul
// 2. Efek Cerobong Konveksi (Heat Chimney):
//    - Lubang udara panas tepat di atas kubah kasa sensor MQ-6 agar suhu heater stabil
// 3. Penahan Tarik Kabel Terintegrasi (Zig-Zag Cable Strain Relief):
//    - Mencegah tarikan kabel menarik pin header modul MQ-6
// 4. Dual Pemasangan: Ceruk pad anti-selip di bawah + kuping baut M3/skrup dinding
// 5. Jendela Peephole LED Status PCB + Embos "MQ-6 LPG"
// ==============================================================================

$fn = 60;

// ==============================================================================
// 1. PARAMETER DIMENSI UTAMA (Satuan: mm)
// ==============================================================================
pod_w       = 46.0;   // Lebar luar casing (Sumbu X)
pod_d       = 56.0;   // Kedalaman luar casing (Sumbu Y: memuat PCB 32.5mm + kabel + strain relief)
base_h      = 24.0;   // Tinggi bodi bawah
lid_h       = 11.0;   // Tinggi tutup atas (total tinggi terpasang = 35.0 mm)
wall_t      = 2.4;    // Ketebalan dinding
floor_t     = 2.6;    // Ketebalan lantai
lid_top_t   = 2.6;    // Ketebalan plafon tutup
corner_r    = 4.5;    // Radius sudut halus

// Dimensi Modul Sensor MQ-6 Standar (FC-22 / Flying-Fish PCB)
mq_pcb_w    = 21.0;   // Lebar PCB MQ-6
mq_pcb_d    = 33.0;   // Panjang PCB MQ-6
mq_pcb_t    = 1.6;    // Tebal PCB
mq_can_dia  = 17.5;   // Diameter silinder kasa logam sensor MQ-6
mq_can_h    = 16.5;   // Tinggi kasa logam dari permukaan PCB
mq_pcb_z    = floor_t + 4.0; // Tinggi standoff PCB dari lantai (clearance pin solder bawah)

// Posisi Titik Tengah Kasa Sensor MQ-6 (Sumbu X & Y)
mq_cx       = pod_w / 2;
mq_cy       = 22.0;   // Posisi maju ke depan agar ruang belakang lega untuk tekukan kabel

// Tiang Baut Penutup Sudut (M3)
px1 = corner_r + 1.5;
px2 = pod_w - (corner_r + 1.5);
py1 = corner_r + 1.5;
py2 = pod_d - (corner_r + 1.5);
boss_od        = 8.5;
screw_m3_pilot = 2.7;
screw_m3_clear = 3.4;
screw_m3_head  = 6.0;

// Port Kabel Satelit (Kabel 4-inti diameter ~5.5-6.5 mm)
cable_dia   = 6.4;

// ==============================================================================
// 2. HELPER PRIMITIVES
// ==============================================================================
module rounded_box(w, d, h, r) {
    hull() {
        translate([r, r, 0]) cylinder(r=r, h=h);
        translate([w-r, r, 0]) cylinder(r=r, h=h);
        translate([r, d-r, 0]) cylinder(r=r, h=h);
        translate([w-r, d-r, 0]) cylinder(r=r, h=h);
    }
}

// ==============================================================================
// 3. MODUL: BODI BAWAH POD MQ-6 (BASE)
// ==============================================================================
module sigas_mq6_pod_base() {
    difference() {
        union() {
            // A. Cangkang Bodi Bawah
            difference() {
                rounded_box(pod_w, pod_d, base_h, corner_r);
                translate([wall_t, wall_t, floor_t])
                    rounded_box(pod_w - 2*wall_t, pod_d - 2*wall_t, base_h + 2, corner_r - 1.5);
            }
            
            // B. 4 Tiang Baut Sudut M3 Solid
            for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
                translate([p[0], p[1], floor_t - 0.5])
                    cylinder(d=boss_od, h=base_h - floor_t + 0.5);
            }
            
            // C. Dudukan Rel / Standoff Penyangga PCB MQ-6
            // Rel pengapit kiri dan kanan PCB (panjang 34mm, celah tepat 21.4mm)
            for (sx = [-mq_pcb_w/2 - 2.2, mq_pcb_w/2 + 0.2]) {
                translate([mq_cx + sx, mq_cy - mq_pcb_d/2 + 1, floor_t - 0.5])
                    cube([2.0, mq_pcb_d - 2, (mq_pcb_z - floor_t) + 3.0]);
            }
            // Bantalan penahan PCB di bagian bawah
            for (sy = [mq_cy - 10, mq_cy + 10]) {
                translate([mq_cx - mq_pcb_w/2, sy, floor_t - 0.5])
                    cube([mq_pcb_w, 3.0, mq_pcb_z - floor_t + 0.5]);
            }
            
            // D. Pilar Penahan Tarik Kabel Zig-Zag (Strain Relief Baffles) di Ruang Belakang
            translate([mq_cx - 7.0, pod_d - 14.0, floor_t - 0.5])
                cube([4.0, 4.0, base_h - floor_t - 4.0]);
            translate([mq_cx + 3.0, pod_d - 10.0, floor_t - 0.5])
                cube([4.0, 4.0, base_h - floor_t - 4.0]);
                
            // E. Kuping Pemasangan Serbaguna (Suction Cup Ø 40 mm M4 di Lantai ATAU Copot Kop -> Skrup Dinding)
            // Dipertebal 4.2 mm & berjarak sumbu 9.0 mm di luar dinding agar mur knurling Ø 13 mm bebas berputar
            for (side = [-1, 1]) {
                translate([pod_w/2 + side * (pod_w/2 + 9.0), pod_d/2, 0]) {
                    hull() {
                        cylinder(d=17.0, h=4.2);
                        translate([-side * 9.0, 0, 0]) cylinder(d=14.0, h=4.2);
                    }
                }
            }
        }
        
        // --- PEMOTONGAN LUBANG & KISI VENTILASI ---
        
        // 1. Lubang Pilot Baut Sudut M3
        for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
            translate([p[0], p[1], floor_t + 2.0])
                cylinder(d=screw_m3_pilot, h=base_h);
        }
        
        // 2. Lubang Tembus M4 Kuping Pemasangan (Suction Cup Drat M4 / Skrup Kayu & Dinding)
        for (side = [-1, 1]) {
            translate([pod_w/2 + side * (pod_w/2 + 9.0), pod_d/2, -1]) {
                cylinder(d=4.5, h=6.0);
            }
        }
        
        // 3. Kisi Intake Gas 360° di Sekitar Sensor (Celah Louver Anti-Cipratan Air Pel)
        // Sisi Depan (-Y): 4 celah vertikal
        for (gx = [-10.5, -3.5, 3.5, 10.5]) {
            translate([mq_cx + gx - 1.5, -1, floor_t + 4.0])
                cube([3.0, wall_t + 3.0, 12.0]);
        }
        // Sisi Kiri & Kanan (+X / -X): 4 celah tiap sisi tepat sejajar kasa sensor
        for (gy = [-9.0, -3.0, 3.0, 9.0]) {
            translate([-1, mq_cy + gy - 1.5, floor_t + 4.0])
                cube([wall_t + 3.0, 3.0, 12.0]);
            translate([pod_w - wall_t - 2.0, mq_cy + gy - 1.5, floor_t + 4.0])
                cube([wall_t + 3.0, 3.0, 12.0]);
        }
        
        // 4. U-Slot Lubang Keluar Kabel Satelit di Dinding Belakang
        translate([mq_cx, pod_d + 1, base_h - 4.0]) {
            rotate([90, 0, 0])
                cylinder(d=cable_dia, h=wall_t*3);
            translate([-cable_dia/2, -(wall_t*3), 0])
                cube([cable_dia, wall_t*3, 10.0]);
        }
        
        // 5. Ceruk Pad Karet Anti-Selip / Double-Tape 3M di Bawah Alas (0.8mm)
        translate([wall_t + 4.0, wall_t + 4.0, -0.2])
            rounded_box(pod_w - 2*(wall_t + 4.0), pod_d - 2*(wall_t + 4.0), 1.0, 2.0);
    }
}

// ==============================================================================
// 4. MODUL: TUTUP ATAS POD MQ-6 (LID - CHIMNEY VENT & LED VIEW)
// ==============================================================================
module sigas_mq6_pod_lid() {
    ceiling_z = lid_h - lid_top_t;
    
    difference() {
        union() {
            // Plat Tutup Luar Rata Sempurna (Cetak terbalik 100% tanpa support)
            rounded_box(pod_w, pod_d, lid_h, corner_r);
        }
        
        // Rongga Dalam Tutup
        translate([wall_t + 1.2, wall_t + 1.2, -2])
            rounded_box(pod_w - 2*(wall_t + 1.2), pod_d - 2*(wall_t + 1.2), ceiling_z + 2, corner_r - 1.5);
            
        // 4 Lubang Baut Tembus Sudut M3 Countersunk
        for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
            translate([p[0], p[1], -4])
                cylinder(d=screw_m3_clear, h=lid_h + 10);
            translate([p[0], p[1], lid_h - 2.8])
                cylinder(d=screw_m3_head, h=3.5);
        }
        
        // Lubang Ventilasi Efek Cerobong Radial (Tepat di Atas Kubah Kasa MQ-6)
        translate([mq_cx, mq_cy, -2]) {
            // Lubang pusat
            cylinder(d=4.5, h=lid_h + 6);
            // Cincin dalam (6 lubang)
            for (a = [0 : 60 : 300]) {
                rotate([0, 0, a])
                translate([6.0, 0, 0])
                    cylinder(d=3.2, h=lid_h + 6);
            }
            // Cincin luar (12 celah melengkung / lubang)
            for (a = [15 : 30 : 345]) {
                rotate([0, 0, a])
                translate([11.0, 0, 0])
                    cylinder(d=3.0, h=lid_h + 6);
            }
        }
        
        // Lubang Intip Indikator LED Power & Status PCB MQ-6 (Peephole 3mm)
        translate([mq_cx - 6.0, mq_cy + 14.0, -2])
            cylinder(d=3.0, h=lid_h + 6);
            
        // Penjepit Kabel Atas di Dinding Belakang (Menahan kabel agar tidak copot)
        translate([mq_cx, pod_d + 1, 2.0])
            rotate([90, 0, 0])
            cylinder(d=cable_dia, h=wall_t*3);
            
        // Embos Cekung Label "MQ-6 LPG"
        translate([mq_cx, pod_d - 10.0, lid_h - 0.8])
            linear_extrude(height = 1.0)
            text("MQ-6 LPG", size=5.2, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// ==============================================================================
// 5. VISUALISASI MODUL SENSOR MQ-6 REALISTIS (REFERENSI)
// ==============================================================================
module mq6_module_reference() {
    translate([mq_cx, mq_cy, mq_pcb_z]) {
        // PCB Biru Modul MQ-6 (21 x 33 x 1.6 mm)
        color([0.08, 0.28, 0.65])
            translate([-mq_pcb_w/2, -mq_pcb_d/2, 0])
            cube([mq_pcb_w, mq_pcb_d, mq_pcb_t]);
            
        // Kasa Logam Stainless Sensor Gas MQ-6
        color([0.75, 0.78, 0.82])
            translate([0, -4.0, mq_pcb_t])
            cylinder(d=mq_can_dia, h=mq_can_h);
        // Cincin Bakelit Hitam di Kaki Sensor
        color([0.12, 0.12, 0.14])
            translate([0, -4.0, mq_pcb_t])
            cylinder(d=mq_can_dia + 2.0, h=3.5);
            
        // Trimpot Biru Pengatur Sensitivitas
        color([0.15, 0.45, 0.85])
            translate([2.0, 7.0, mq_pcb_t])
            cube([7.5, 7.5, 4.5]);
            
        // Pin Header 4-Pin (VCC, GND, DO, AO) mengarah ke belakang
        color([0.15, 0.15, 0.15])
            translate([-5.0, mq_pcb_d/2 - 1, mq_pcb_t])
            cube([10.0, 2.5, 2.5]);
        color([0.85, 0.72, 0.25])
            for (px = [-3.81, -1.27, 1.27, 3.81]) {
                translate([px, mq_pcb_d/2 + 4.0, mq_pcb_t + 1.2])
                    rotate([90, 0, 0])
                    cylinder(d=0.8, h=8.0);
            }
    }
}

// ==============================================================================
// 6. KONTROL TAMPILAN RENDERING (NUMERIK)
// ==============================================================================
// MODE = 0 : Assembly Exploded View
// MODE = 1 : Print Bodi Bawah (Base)
// MODE = 2 : Print Tutup Atas (Lid - Otomatis terbalik rata di bed)
// MODE = 3 : Print Keduanya di Bed Printer

MODE = 0;

if (MODE == 0) {
    color([0.22, 0.28, 0.38]) sigas_mq6_pod_base();
    translate([0, 0, base_h + 22])
        color([0.28, 0.36, 0.48, 0.92]) sigas_mq6_pod_lid();
    mq6_module_reference();
}
else if (MODE == 1) {
    sigas_mq6_pod_base();
}
else if (MODE == 2) {
    translate([0, pod_d, lid_h])
        rotate([180, 0, 0])
        sigas_mq6_pod_lid();
}
else if (MODE == 3) {
    sigas_mq6_pod_base();
    translate([pod_w + 16, pod_d, lid_h])
        rotate([180, 0, 0])
        sigas_mq6_pod_lid();
}
