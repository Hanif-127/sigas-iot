// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - Kenop Putar Encoder EC11 + Rok Pelindung Mur
// BERKAS: SIGAS_Rotary_Knob.scad (REVISI V2: Crush-Rib Anti-Longgar + Rok Penuh 1,25 mm)
// TUJUAN: Kenop ergonomis siap cetak 3D (Zero Support, cetak terbalik Z=0 di puncak kenop)
//         dilengkapi:
//         1. 3 rusuk jepit mikro (crush ribs) di dalam lubang poros agar kenop PAS KETAT,
//            tidak goyang & tidak jatuh meski alat dibalik/dibawa miring.
//         2. Bagian bawah lubang poros dibuat bulat penuh (Ø 6.08 mm) & pengunci D hanya
//            di bagian atas (5.5–7.0 mm teratas), sehingga tidak mentok bahu bulat poros.
//         3. Rok bawah (flared skirt Ø 19.8 mm) turun menutupi mur M7 sampai celah aman
//            1,25 mm di atas tutup boks (~0,65–0,75 mm sisa bebas saat kenop ditekan OK).
// ==============================================================================

$fn = 64;

// ==============================================================================
// 1. KONFIGURASI PANJANG POROS EC11 (Ukur tinggi poros dari bodi atas EC11 ke ujung)
// ==============================================================================
//   15.0 = EC11 poros pendek 15 mm (muncul 12,0 mm di atas tutup 3,0 mm)
//   20.0 = EC11 poros sedang 20 mm (muncul 17,0 mm di atas tutup 3,0 mm)
//   25.0 = EC11 poros panjang 25 mm (muncul 22,0 mm di atas tutup 3,0 mm)
SHAFT_TOTAL_MM = 20.0; // [15.0, 20.0, 25.0]

// Set ke true hanya bila ingin pratinjau posisi tegak terpasang di tutup
PREVIEW_UPRIGHT = false;

// Tinggi tutup atas Main Box tempat encoder dipasang (identik SIGAS_External_Nepel_Enclosure.scad)
lid_top_t = 3.00;

shaft_total_h   = SHAFT_TOTAL_MM;
shaft_above_lid = shaft_total_h - lid_top_t;

// ==============================================================================
// 2. PARAMETER GEOMETRI KENOP, ROK PENUTUP MUR & CRUSH-RIB D-SHAFT (mm)
// ==============================================================================
// Celah bebas rok bawah ke permukaan luar tutup boks saat diam (target: 1.0 - 1.5 mm)
skirt_lid_gap    = 1.25;

// Dimensi Bodi Pegangan & Rok Penutup Mur Heksagon M7
knob_grip_od     = 15.60; // Diameter bodi pegangan utama (+ alur grip anti-selip)
knob_top_chamfer = 0.80;  // Chamfer tepi atas kenop
knob_cap_t       = 2.60;  // Tebal atap solid di atas ujung poros

skirt_od         = 19.80; // Diameter luar rok bawah (tetap bebas >3.5 mm dari teks CONTROL & OK)
skirt_id         = 14.60; // Diameter rongga dalam rok (menutup lega mur M7 10/11 mm & ring)
skirt_rim_h      = 2.00;  // Tinggi bibir silinder lurus rok paling bawah
skirt_flare_h    = (skirt_od - knob_grip_od) / 2; // 2.10 mm -> sudut luar tepat 45° (Zero Support!)

// Zona rongga bebas drat M7 & mur di dalam rok (dari permukaan tutup boks ke atas)
cone_top_above_lid = 6.80; // Batas bawah lubang poros Ø 6.08 mm di atas tutup (>> drat M7 4.0 mm)
cone_bot_above_lid = 2.40; // Batas atas rongga penuh Ø 14.60 mm (>> mur M7 2.0-2.2 mm)

// Dimensi Lubang Poros Ketat + Crush Ribs (Poros logam Ø 6.00 mm, D-flat 4.50 mm)
d_shaft_bore_dia = 6.08;  // Diameter dasar lubang (ketat namun aman tidak memecahkan lapisan)
d_flat_across    = 4.58;  // Jarak sisi bulat ke bidang datar D (4.50 mm + 0.08 mm)
d_key_len        = (shaft_total_h <= 16.0) ? 5.20 : 6.50; // Panjang pengunci D hanya di ujung atas lubang
rib_protrusion   = 0.16;  // Tonjolan rusuk jepit mikro ke dalam (snug press-fit anti-lepas!)
rib_width        = 0.70;  // Lebar rusuk jepit

// Tekstur Grip & Indikator Arah Puncak Kenop
flute_count      = 16;
flute_cut_r      = 0.85;
top_marker_len   = 4.20;

// Kalkulasi Total Tinggi Kenop
bore_depth       = shaft_above_lid - skirt_lid_gap; // 10.75 (15mm), 15.75 (20mm), 20.75 (25mm)
knob_total_h     = bore_depth + knob_cap_t;         // 13.35 (15mm), 18.35 (20mm), 23.35 (25mm)

// ==============================================================================
// 3. MODUL KENOP UTAMA (KOORDINAT TEGAK: Z=0 PADA BIBIR BAWAH ROK)
// ==============================================================================
module d_key_bore_cyl(h) {
    intersection() {
        cylinder(d=d_shaft_bore_dia, h=h);
        translate([-d_shaft_bore_dia, -d_shaft_bore_dia/2, -0.1])
            cube([d_shaft_bore_dia * 2, d_flat_across, h + 0.2]);
    }
}

module sigas_ec11_knob_upright() {
    flare_z0 = skirt_rim_h;
    flare_z1 = flare_z0 + skirt_flare_h;

    inner_full_h  = cone_bot_above_lid - skirt_lid_gap; // 1.15 mm rongga silinder penuh Ø 14.60 mm
    inner_cone_z1 = cone_top_above_lid - skirt_lid_gap; // 5.55 mm awal lubang poros bulat
    d_key_start_z = max(inner_cone_z1 + 0.30, bore_depth - d_key_len);
    ramp_h        = 1.40; // Transisi miring dari lubang bulat Ø 6.08 ke bidang D agar bebas overhang!

    union() {
        difference() {
            // --- A. PROFIL LUAR KENOP + ROK BAWAH (45° ZERO SUPPORT) ---
            union() {
                cylinder(d=skirt_od, h=flare_z0);
                translate([0, 0, flare_z0])
                    cylinder(d1=skirt_od, d2=knob_grip_od, h=skirt_flare_h);

                translate([0, 0, flare_z1 - 0.01])
                    cylinder(d=knob_grip_od, h=(knob_total_h - knob_top_chamfer) - flare_z1 + 0.01);
                translate([0, 0, knob_total_h - knob_top_chamfer - 0.01])
                    cylinder(d1=knob_grip_od, d2=knob_grip_od - 2*knob_top_chamfer, h=knob_top_chamfer + 0.01);
            }

            // --- B. ALUR GRIP JARI VERTIKAL ---
            for (i = [0 : flute_count - 1]) {
                rotate([0, 0, i * (360 / flute_count)])
                translate([knob_grip_od/2 + 0.30, 0, flare_z1 + 0.90]) {
                    cylinder(r=flute_cut_r, h=knob_total_h - flare_z1 - knob_top_chamfer - 1.15);
                    translate([0, 0, -0.90])
                        cylinder(r1=0.05, r2=flute_cut_r, h=0.91);
                }
            }

            // --- C. RONGGA DALAM ROK (Ø 14.60 MM + KERUCUT HALUS KE LUBANG POROS BULAT) ---
            translate([0, 0, -0.1])
                cylinder(d=skirt_id, h=inner_full_h + 0.12);
            translate([0, 0, inner_full_h])
                cylinder(d1=skirt_id, d2=d_shaft_bore_dia, h=(inner_cone_z1 - inner_full_h) + 0.02);

            // --- D. LUBANG POROS: BULAT DI BAWAH + KUNCI D DI ATAS (AMAN BAHU POROS!) ---
            // 1. Bagian bawah poros bulat penuh Ø 6.08 mm (agar bahu bulat poros tidak mentok D-shelf)
            if (d_key_start_z - ramp_h > inner_cone_z1) {
                translate([0, 0, inner_cone_z1 - 0.05])
                    cylinder(d=d_shaft_bore_dia, h=(d_key_start_z - ramp_h - inner_cone_z1) + 0.08);
            }
            // 2. Transisi loft halus dari lubang bulat ke profil D-key (Zero Overhang saat cetak terbalik!)
            hull() {
                translate([0, 0, max(inner_cone_z1 - 0.02, d_key_start_z - ramp_h)])
                    cylinder(d=d_shaft_bore_dia, h=0.05);
                translate([0, 0, d_key_start_z])
                    d_key_bore_cyl(0.05);
            }
            // 3. Bagian pengunci D-shaft atas hingga atap lubang
            translate([0, 0, d_key_start_z - 0.02])
                d_key_bore_cyl(bore_depth - d_key_start_z + 0.02);

            // --- E. GARIS TAKIK INDIKATOR PUNCAK KENOP ---
            translate([-0.60, knob_grip_od/2 - top_marker_len - knob_top_chamfer, knob_total_h - 0.60])
                cube([1.20, top_marker_len + knob_top_chamfer + 0.60, 0.80]);
        }

        // --- F. 3 RUSUK JEPIT MIKRO (CRUSH RIBS) ANTI-LONGGAR & ANTI-JATUH ---
        // Menjepit poros simetris dari 3 titik (0° kanan, 180° kiri, -90° belakang -Y menekan ke dinding datar D)
        rib_z0 = inner_cone_z1 + 0.40;
        rib_z1 = bore_depth - 0.30;
        if (rib_z1 > rib_z0 + 1.0) {
            for (a = [0, 180, -90]) {
                rotate([0, 0, a])
                hull() {
                    translate([d_shaft_bore_dia/2 - rib_protrusion, -rib_width/2, rib_z0 + 0.80])
                        cube([rib_protrusion + 0.25, rib_width, rib_z1 - rib_z0 - 0.80]);
                    translate([d_shaft_bore_dia/2 + 0.15, -rib_width/2, rib_z0])
                        cube([0.15, rib_width, 0.20]);
                }
            }
        }
    }
}

// ==============================================================================
// 4. ORIENTASI CETAK OPTIMAL: TERBALIK DI ATAS BED (Z=0 = PUNCAK KENOP, ZERO SUPPORT!)
// ==============================================================================
if (PREVIEW_UPRIGHT) {
    sigas_ec11_knob_upright();
} else {
    translate([0, 0, knob_total_h])
        rotate([180, 0, 0])
        sigas_ec11_knob_upright();
}
