// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - STEAMPreneur SMK 2026
// BERKAS: SIGAS_Satellite_MQ6_Pod.scad (REVISI COMPACT V3.2 - FC-22 32.44x20.35x27mm)
// KOMPONEN: Benda 2 - Housing Satelit Sensor Gas LPG (MQ-6 Floor/Wall Pod)
// FITUR REKAYASA TERBARU:
// 1. Ukuran Kompak & Ergonomis (40.0 x 55.0 x 36.0 mm — "Sedikit Ngepas, Nyaman"):
//    - Dirancang khusus agar modul MQ-6 FC-22 (32.44 x 20.35 x 27 mm, lubang 27 x 14.95 mm)
//      masuk presisi tanpa kelonggaran berlebih, bebas jepitan & bebas benturan pin kabel.
//    - Ruang bawah PCB 9.4 mm menampung lega trimpot 3362, LM393 & 6 pin sensor;
//      headroom atas 3.7 mm di atas kasa stainless Ø 16.8 mm menuju kisi cerobong.
// 2. 1 Lubang Kabel Langsung Menembus Box (Tanpa Soket Panel di Pod Sensor):
//    - Cukup 1 lubang bulat presisi Ø 3.5 mm ber-bevel halus 0.45 mm di dinding depan (-Y)
//      untuk kabel sensor AWG24 isi 3 (OD 3.45 mm) langsung masuk dari Main Box (port GX12-3),
//      lengkap dengan sepasang tiang penahan tarik (S-curve strain relief) di dalam boks!
// 3. 1 Section Kop Karet Serbaguna Identik Main Box (Dinding Belakang +Y):
//    - 1 kuping heavy-duty tebal 4.5 mm + 2 rusuk penguat segitiga (buttress gussets)
//      + lubang M4 Ø 4.5 mm ber-chamfer.
//    - Pasang 1x Kop Karet Ø 40 mm + Mur Knurling Ø 13 mm, ATAU copot kopnya dan
//      ganti langsung dengan baut + mur M4 maupun skrup dinding / kayu!
// ==============================================================================

$fn = 64;

// ==============================================================================
// 1. PARAMETER DIMENSI COMPACT V3.2 (Satuan: mm)
// ==============================================================================
pod_w       = 40.0;   // Lebar luar housing kompak (Sumbu X, memuat pas PCB 20.35mm + rail + plenum udara)
pod_d       = 55.0;   // Kedalaman luar housing kompak (Sumbu Y: 32.44mm PCB + ruang kabel depan)
base_h      = 25.0;   // Tinggi bodi bawah
lid_h       = 11.0;   // Tinggi tutup atas (Total tinggi terpasang = 36.0 mm)
wall_t      = 2.4;    // Ketebalan dinding
floor_t     = 2.4;    // Ketebalan lantai
lid_top_t   = 2.4;    // Ketebalan plafon tutup
corner_r    = 4.0;    // Radius sudut halus

// Dimensi Akurat Modul Sensor MQ-6 FC-22 (32.44 x 20.35 x 27.0 mm)
mq_pcb_w      = 20.35;  // Lebar PCB FC-22 aktual (20.35 mm)
mq_pcb_d      = 32.44;  // Panjang PCB FC-22 aktual (32.44 mm)
mq_pcb_t      = 1.6;    // Tebal PCB
mq_pcb_tol    = 0.35;   // Toleransi celah slip-fit per sisi (kantong 21.05 x 33.14 mm)
mq_hole_dx    = 14.95;  // Jarak titik tengah lubang sudut PCB arah X (14.95 mm)
mq_hole_dy    = 27.0;   // Jarak titik tengah lubang sudut PCB arah Y (27.0 mm)
mq_base_dia   = 20.0;   // Diameter cincin klem nikel & resin bakelit MQ-6 (20 mm)
mq_mesh_dia   = 16.8;   // Diameter kasa stainless SUS316 100-mesh (16.8 mm)
mq_head_h     = 16.5;   // Tinggi elemen MQ-6 di atas PCB (16.5 mm)
mq_standoff_h = 9.4;    // Tinggi penyangga PCB dari lantai dalam (clearance bawah 9.4 mm > 8.5 mm!)
mq_pcb_z      = floor_t + mq_standoff_h; // Z = 11.8 mm (Atas PCB 13.4 mm; puncak sensor 29.9 mm < plafon 33.6 mm)

// Posisi Tengah PCB & Elemen Sensor (Ruang kabel depan Y = 2.4 .. 19.0 mm = 16.6 mm; belakang PCB = 51.0 mm)
mq_cx         = pod_w / 2;       // 20.0 mm (Simetris tengah)
mq_pcb_cy     = 35.0;            // PCB menempati Y = 19.0 .. 51.0 mm
mq_head_cy    = mq_pcb_cy + 4.5; // Pusat kasa MQ-6 di Y = 39.5 mm

// 4 Tiang Baut Penutup Sudut M3 (Bentang X antara boss = 23.2 mm -> 100% BEBAS PCB 22.0 mm!)
px1 = corner_r + 0.9;            // 4.9 mm
px2 = pod_w - (corner_r + 0.9);  // 35.1 mm
py1 = corner_r + 0.9;            // 4.9 mm
py2 = pod_d - (corner_r + 0.9);  // 50.1 mm
boss_od        = 7.0;            // Ø 7.0 mm (Aman dengan clear X = 31.6 - 8.4 = 23.2 mm > 22.0 mm!)
screw_m3_pilot = 2.6;
screw_m3_clear = 3.4;
screw_m3_head  = 6.0;

// 1 Lubang Kabel Langsung Menembus Box (Dinding Depan -Y = 0, Tanpa Soket Panel!)
cable_port_x   = pod_w / 2; // 20.0 mm (Tengah simetris)
cable_port_z   = 11.5;      // Sejajar tinggi pin header & ruang kabel depan
cable_hole_dia = 3.50;      // Ø 3.50 mm pas kabel AWG24 isi 3 (OD 3.45 mm) & rapi aesthetic

// 1 Section Kop Karet Serbaguna Identik Main Box di Dinding Belakang (+Y = pod_d)
wing_t           = 4.5;       // Ketebalan kuping sayap sama persis dengan Main Box (4.5 mm)
wing_pad_r       = 10.5;      // Radius ujung bulat kuping (Ø 21.0 mm)
wing_stud_offset = 13.5;      // Jarak sumbu lubang M4 dari dinding luar belakang (identik Main Box 13.5 mm!)
suction_stud_dia = 4.5;       // Lubang tembus M4 (Kop Karet M4 / Baut + Mur M4 / Skrup Dinding)
suction_cup_dia  = 40.0;      // Diameter karet kop hisap (Ø 40 mm)
suction_nut_dia  = 13.0;      // Diameter mur knurling atas M4 (Ø 13 mm)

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
// 3. MODUL: BODI BAWAH HOUSING SENSOR MQ-6 (BASE)
// ==============================================================================
module sigas_mq6_pod_base() {
    difference() {
        union() {
            // A. Cangkang Bodi Bawah Kompak (40 x 55 x 25 mm)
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

            // C. 4 Dudukan Penyangga Sudut PCB FC-22 (Tinggi 9.4 mm, jarak baut 27.0 x 14.95 mm)
            for (sx = [-mq_hole_dx/2, mq_hole_dx/2]) {
                for (sy = [-mq_hole_dy/2, mq_hole_dy/2]) {
                    translate([mq_cx + sx, mq_pcb_cy + sy, floor_t - 0.2])
                        cylinder(d=4.6, h=mq_standoff_h + 0.2);
                }
            }

            // D. Rel Pengapit Samping Kiri & Kanan + Stopper Belakang & Sudut Depan PCB (21.05 x 33.14 mm)
            for (side = [-1, 1]) {
                rx = (side == -1) ? (mq_cx - mq_pcb_w/2 - mq_pcb_tol - 1.6) : (mq_cx + mq_pcb_w/2 + mq_pcb_tol);
                translate([rx, mq_pcb_cy - mq_pcb_d/2 + 2.5, floor_t - 0.2])
                    cube([1.6, mq_pcb_d - 5.0, mq_standoff_h + mq_pcb_t + 1.8]);
            }
            // Stopper dinding belakang (+Y) & 2 sudut depan (celah tengah lebar untuk 4-pin header)
            translate([mq_cx - mq_pcb_w/2 + 1.5, mq_pcb_cy + mq_pcb_d/2 + mq_pcb_tol, floor_t - 0.2])
                cube([mq_pcb_w - 3.0, 1.6, mq_standoff_h + mq_pcb_t + 1.8]);
            for (side = [-1, 1]) {
                fx = (side == -1) ? (mq_cx - mq_pcb_w/2 - 0.2) : (mq_cx + mq_pcb_w/2 - 3.2);
                translate([fx, mq_pcb_cy - mq_pcb_d/2 - mq_pcb_tol - 1.6, floor_t - 0.2])
                    cube([3.4, 1.6, mq_standoff_h + mq_pcb_t + 1.8]);
            }

            // E. Sepasang Tiang Penahan Tarik Kabel Internal (Strain-Relief Anchor Posts) di Belakang Lubang Kabel
            // Jarak bersih antar permukaan tiang ~3.97 mm agar menjepit pas tikungan S kabel AWG24 (OD 3.45 mm)!
            translate([mq_cx - 4.4, 6.2, floor_t - 0.2])
                cylinder(d=3.4, h=14.0);
            translate([mq_cx + 2.6, 8.5, floor_t - 0.2])
                cylinder(d=3.4, h=14.0);

            // F. 1 SECTION KOP KARET SERBAGUNA IDENTIK MAIN BOX (Dinding Belakang +Y, Simetris Tengah)
            // Cukup 1 kuping kokoh tebal 4.5 mm + 2 rusuk penguat segitiga (Flanking Buttress Gussets):
            // - Pakai 1x Kop Karet Ø 40 mm + Mur Knurling Ø 13 mm, ATAU copot kop & pasang mur / skrup!
            hull() {
                translate([mq_cx, pod_d + wing_stud_offset, 0])
                    cylinder(r=wing_pad_r, h=wing_t);
                translate([mq_cx, pod_d - 1.0, 0])
                    cylinder(d=24.0, h=wing_t);
            }
            // 2 Rusuk Segitiga Penopang Sayap di Kiri & Kanan Zona Mur Ø 13 mm (Luar Radius Jari!)
            for (side = [-1, 1]) {
                gx = mq_cx + side * 8.6 - 1.3;
                hull() {
                    translate([gx, pod_d - 1.5, wing_t - 0.5])
                        cube([2.6, 2.5, 13.5]);
                    translate([gx, pod_d + wing_stud_offset - 2.0, 0])
                        cube([2.6, 3.0, wing_t]);
                }
            }
        }

        // --- PEMOTONGAN LUBANG KABEL, LUBANG BAUT & KISI VENTILASI GAS ---

        // 1. Lubang Pilot Baut Sudut M3 (Kedalaman 14 mm)
        for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
            translate([p[0], p[1], base_h - 14.0])
                cylinder(d=screw_m3_pilot, h=15.0);
        }

        // 2. Lubang Pilot Baut M2.5 (Ø 2.2 mm) di 4 Standoff PCB (jarak 27.0 x 14.95 mm)
        for (sx = [-mq_hole_dx/2, mq_hole_dx/2]) {
            for (sy = [-mq_hole_dy/2, mq_hole_dy/2]) {
                translate([mq_cx + sx, mq_pcb_cy + sy, mq_pcb_z - 6.0])
                    cylinder(d=2.2, h=7.0);
            }
        }

        // 3. 1 LUBANG KABEL LANGSUNG MENEMBUS BOX SENSOR (Dinding Depan -Y = 0, Z = 11.5 mm)
        // Lubang presisi Ø 3.50 mm pas kabel AWG24 isi 3 (OD 3.45 mm) + bevel tipis aesthetic 0.45 mm
        translate([cable_port_x, 0, cable_port_z]) {
            rotate([-90, 0, 0]) {
                translate([0, 0, -1.5])
                    cylinder(d=cable_hole_dia, h=wall_t + 3.0);
                // Bevel bibir luar (-Y) & dalam (+Y) tipis aesthetic agar rapi tanpa kawah besar
                translate([0, 0, -0.45])
                    cylinder(d1=cable_hole_dia + 0.90, d2=cable_hole_dia, h=0.60);
                translate([0, 0, wall_t - 0.15])
                    cylinder(d1=cable_hole_dia, d2=cable_hole_dia + 0.90, h=0.60);
            }
        }

        // 4. LUBANG TEMBUS M4 PADA SECTION KOP KARET TUNGGAL (Kop Karet M4 / Baut + Mur / Skrup)
        translate([mq_cx, pod_d + wing_stud_offset, -1]) {
            cylinder(d=suction_stud_dia, h=wing_t + 2.0);
            // Countersink chamfer atas (Ø 7.6 mm sedalam 1.0 mm) untuk kepala skrup / mur M4
            translate([0, 0, wing_t - 1.0])
                cylinder(d1=suction_stud_dia, d2=7.6, h=1.2);
        }

        // 5. Kisi Intake Gas LPG Samping Kiri (-X) & Kanan (+X) Anti-Cipratan Air Pel
        // 5 celah vertikal simetris tiap sisi sejajar ruang sensor MQ-6 (Y = 23..47 mm, Z = 7.8..21.8 mm)
        for (gy = [-11.6, -5.8, 0.0, 5.8, 11.6]) {
            translate([-1, mq_pcb_cy + gy - 1.3, floor_t + 5.4])
                cube([wall_t + 2.5, 2.6, 14.0]);
            translate([pod_w - wall_t - 1.5, mq_pcb_cy + gy - 1.3, floor_t + 5.4])
                cube([wall_t + 2.5, 2.6, 14.0]);
        }
    }
}

// ==============================================================================
// 4. MODUL: TUTUP ATAS HOUSING SENSOR MQ-6 (LID - KISI CEROBONG SIMETRIS)
// ==============================================================================
module sigas_mq6_pod_lid() {
    ceiling_z = lid_h - lid_top_t; // 11.0 - 2.4 = 8.6 mm

    difference() {
        union() {
            // A. Cangkang Tutup Atas + Rongga Dalam Tutup
            difference() {
                rounded_box(pod_w, pod_d, lid_h, corner_r);
                translate([wall_t + 1.5, wall_t + 1.5, -2.5])
                    rounded_box(pod_w - 2*(wall_t + 1.5), pod_d - 2*(wall_t + 1.5), ceiling_z + 2.5, corner_r - 2.0);
            }

            // B. Bibir Penuntun Dalam (Inner Lip) yang Dibebaskan di 4 Tiang Sudut Base
            difference() {
                translate([wall_t + 0.3, wall_t + 0.3, -1.6])
                    rounded_box(pod_w - 2*(wall_t + 0.3), pod_d - 2*(wall_t + 0.3), 1.8, corner_r - 1.5);
                translate([wall_t + 1.5, wall_t + 1.5, -2.5])
                    rounded_box(pod_w - 2*(wall_t + 1.5), pod_d - 2*(wall_t + 1.5), 4.0, corner_r - 2.0);
                // Bebaskan 4 tiang baut sudut M3 agar lid menutup rapat 100%!
                for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
                    translate([p[0], p[1], -2.5])
                        cylinder(d=boss_od + 0.8, h=4.0);
                }
            }

            // C. 4 Tiang Tumpuan Baut Tutup Solid 360° Penuh (Ø 7.6 mm, Z = 0.0 .. lid_h)
            // Menjamin dudukan kepala baut M3 tidak terpotong separo oleh rongga tutup!
            for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
                translate([p[0], p[1], 0])
                    cylinder(d=boss_od + 0.6, h=lid_h);
            }
        }

        // 4 Lubang Baut Tembus Sudut M3 + Counterbore Kepala Baut (Ø 6.0 x 2.6 mm penuh 360°)
        for (p = [[px1, py1], [px2, py1], [px1, py2], [px2, py2]]) {
            translate([p[0], p[1], -4])
                cylinder(d=screw_m3_clear, h=lid_h + 10);
            translate([p[0], p[1], lid_h - 2.6])
                cylinder(d=screw_m3_head, h=3.2);
        }

        // Kisi Cerobong Radial Simetris Tepat di Atas Kasa Stainless Ø 16.8 mm Sensor MQ-6 (mq_cx, mq_head_cy)
        translate([mq_cx, mq_head_cy, -2]) {
            // Lubang pusat Ø 4.8 mm
            cylinder(d=4.8, h=lid_h + 6);
            // Cincin dalam: 6 lubang Ø 3.2 mm pada radius 5.2 mm
            for (a = [0 : 60 : 300]) {
                rotate([0, 0, a])
                translate([5.2, 0, 0])
                    cylinder(d=3.2, h=lid_h + 6);
            }
            // Cincin luar: 12 lubang Ø 2.6 mm pada radius 9.4 mm
            for (a = [15 : 30 : 345]) {
                rotate([0, 0, a])
                translate([9.4, 0, 0])
                    cylinder(d=2.6, h=lid_h + 6);
            }
        }

        // Embos Cekung Label "MQ-6 LPG" di Bagian Depan Tutup
        translate([mq_cx, 14.5, lid_h - 0.8])
            linear_extrude(height = 1.0)
            text("MQ-6 LPG", size=3.8, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// ==============================================================================
// 5. VISUALISASI REALISTIS MODUL MQ-6 FC-22 (32.44x20.35x27mm), KABEL LANGSUNG & KOP KARET
// ==============================================================================
module mq6_fc22_module_realistic() {
    translate([mq_cx, mq_pcb_cy, mq_pcb_z]) {
        // 1. Papan PCB Biru FC-22 (20.35 x 32.44 x 1.6 mm)
        difference() {
            color([0.06, 0.34, 0.68])
                translate([-mq_pcb_w/2, -mq_pcb_d/2, 0])
                cube([mq_pcb_w, mq_pcb_d, mq_pcb_t]);
            for (sx = [-mq_hole_dx/2, mq_hole_dx/2]) {
                for (sy = [-mq_hole_dy/2, mq_hole_dy/2]) {
                    translate([sx, sy, -0.5])
                        cylinder(d=3.0, h=mq_pcb_t + 1.0);
                }
            }
        }
        // Cincin Pad Timah di Lubang Sudut PCB
        color([0.82, 0.84, 0.88])
        for (sx = [-mq_hole_dx/2, mq_hole_dx/2]) {
            for (sy = [-mq_hole_dy/2, mq_hole_dy/2]) {
                difference() {
                    translate([sx, sy, -0.05]) cylinder(d=4.4, h=mq_pcb_t + 0.1);
                    translate([sx, sy, -0.5]) cylinder(d=3.0, h=mq_pcb_t + 1.0);
                }
            }
        }

        // 2. SISI ATAS PCB (+Z): Elemen Sensor Gas MQ-6 (Ø 20.0 mm Base/Clamp + Ø 16.8 mm Mesh, Tinggi 16.5 mm)
        translate([0, 4.5, mq_pcb_t]) {
            color([0.12, 0.12, 0.14]) cylinder(d=mq_base_dia, h=4.2);
            color([0.84, 0.86, 0.90]) {
                translate([0, 0, 4.2]) cylinder(d=mq_base_dia, h=2.5);
                translate([0, 0, 6.7]) cylinder(d1=mq_base_dia, d2=17.6, h=0.6);
            }
            color([0.74, 0.76, 0.80]) {
                translate([0, 0, 7.3]) cylinder(d=mq_mesh_dia, h=8.2);
                translate([0, 0, 15.5]) scale([1, 1, 0.18]) sphere(d=mq_mesh_dia);
            }
        }

        // 3. SISI BAWAH PCB (-Z): Trimpot Biru 3362, IC LM393, 6 Kaki Pin, & 4-Pin Header (Total 27.0 mm)
        color([0.82, 0.84, 0.88])
        for (a = [0, 45, 135, 180, 225, 315]) {
            rotate([0, 0, a])
            translate([4.75, 4.5, -6.5]) cylinder(d=1.0, h=6.6);
        }
        translate([-2.5, -12.5, -5.2]) {
            color([0.10, 0.44, 0.86]) cube([7.0, 7.0, 5.2]);
            color([0.92, 0.92, 0.95]) translate([3.5, 3.5, -0.3]) cylinder(d=3.4, h=0.4);
        }
        color([0.14, 0.15, 0.18])
            translate([-7.5, -4.5, -1.8]) cube([4.2, 5.2, 1.8]);
        color([0.12, 0.12, 0.14])
            translate([-5.08, -mq_pcb_d/2, -2.6]) cube([10.16, 2.54, 2.6]);
        color([0.88, 0.76, 0.26])
        for (px = [-3.81, -1.27, 1.27, 3.81]) {
            translate([px, -mq_pcb_d/2 + 1.27, -2.8])
                rotate([90, 0, 0]) cylinder(d=0.65, h=7.2);
        }
    }
}

module pod_direct_cable_realistic() {
    // Kabel Sensor AWG24 Isi 3 (OD 3.45 mm) Langsung Menembus Lubang Ø 3.50 mm Dinding Depan (-Y = 0)
    translate([cable_port_x, 0, cable_port_z]) {
        rotate([-90, 0, 0]) {
            // 1. Selongsong Heatshrink Tipis Rapi (OD 4.6 -> 3.8 mm) di Bibir Lubang Ø 3.50 mm
            color([0.14, 0.15, 0.17]) {
                translate([0, 0, -2.5]) cylinder(d1=3.8, d2=4.6, h=2.5);
                translate([0, 0, 0.0])  cylinder(d=3.45, h=wall_t + 1.5);
            }
            // 2. Kabel Bulat AWG24 Isi 3 (OD 3.45 mm) Langsung Masuk Menuju Ruang Depan PCB
            color([0.10, 0.11, 0.13]) {
                translate([0, 0, -24.0]) cylinder(d=3.45, h=30.0);
            }
        }
    }
}

module suction_cup_40mm_pod_realistic() {
    // 1x Karet Dome Suction Cup Transparan (Ø 40 mm di bawah Z=0) - Sama Persis Main Box!
    color([0.85, 0.90, 0.95, 0.65]) {
        translate([0, 0, -11.0]) cylinder(d1=suction_cup_dia, d2=14.0, h=9.0);
        translate([0, 0, -2.0])  cylinder(d=14.0, h=2.0);
    }
    // Kerah Metal & Drat M4 Menembus Kuping Sayap (Bisa Dicopot & Diganti Baut + Mur / Skrup!)
    color([0.75, 0.78, 0.82]) {
        translate([0, 0, -2.5]) cylinder(d=12.0, h=2.5);
        cylinder(d=4.0, h=wing_t + 6.5);
    }
    // Mur Knurling Atas (Ø 13 mm) di Atas Plat Sayap
    color([0.82, 0.85, 0.88, 0.90])
        translate([0, 0, wing_t + 0.2]) cylinder(d=suction_nut_dia, h=5.0);
}

// ==============================================================================
// 6. KONTROL TAMPILAN RENDERING (NUMERIK)
// ==============================================================================
// MODE = 0 : Assembly Exploded View (Compact 40x55x36mm, Direct Cable, 1 Kop Karet)
// MODE = 1 : Print Bodi Bawah (Base)
// MODE = 2 : Print Tutup Atas (Lid - Terbalik rata di bed)
// MODE = 3 : Print Keduanya di Bed Printer
// MODE = 4 : Assembly Terpasang Penuh (Closed Assembled View)

MODE = 0;

if (MODE == 0) {
    color([0.22, 0.28, 0.38]) sigas_mq6_pod_base();
    translate([mq_cx, pod_d + wing_stud_offset, 0])
        suction_cup_40mm_pod_realistic();
    pod_direct_cable_realistic();
    mq6_fc22_module_realistic();
    translate([0, 0, base_h + 24])
        color([0.28, 0.36, 0.48, 0.92]) sigas_mq6_pod_lid();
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
    translate([pod_w + 14, pod_d, lid_h])
        rotate([180, 0, 0])
        sigas_mq6_pod_lid();
}
else if (MODE == 4) {
    color([0.22, 0.28, 0.38]) sigas_mq6_pod_base();
    translate([mq_cx, pod_d + wing_stud_offset, 0])
        suction_cup_40mm_pod_realistic();
    pod_direct_cable_realistic();
    mq6_fc22_module_realistic();
    translate([0, 0, base_h])
        color([0.28, 0.36, 0.48, 0.95]) sigas_mq6_pod_lid();
}
