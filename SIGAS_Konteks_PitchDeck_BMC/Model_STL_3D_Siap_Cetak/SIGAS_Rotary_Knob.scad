// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - Kenop Putar Encoder EC11 + Rok Pelindung Mur
// BERKAS: SIGAS_Rotary_Knob.scad (REVISI V3: Kalibrasi Pengukuran Aktual EC11)
// TUJUAN: Kenop ergonomis siap cetak 3D (Zero Support, cetak terbalik Z=0 di puncak kenop)
//         terkalibrasi langsung dari pengukuran jangka sorong di tutup atas (3.0 mm):
//         1. Varian 20 mm (Standar): Celah ke tutup 1.25 mm -> Rok penutup hex 3.55 mm
//            -> Lubang poros bulat 4.80 mm -> Lubang kunci D 6.50 mm (+0.15 mm toleransi atap).
//         2. Toleransi lubang poros diperbaiki (Ø 6.18 mm, bidang D 4.68 mm, 3 rusuk jepit
//            mikro 0.08 mm) sehingga poros 6.00 mm masuk PENUH mulus tanpa macet/pecah.
//         3. Rok bawah (Ø 19.8 mm, rongga Ø 14.20 mm) menutup rapi mur M7 dengan transisi
//            kerucut 45° bebas overhang (Zero Support) hingga ke bagian poros bulat.
// ==============================================================================

$fn = 64;

// ==============================================================================
// 1. KONFIGURASI VARIAN PANJANG POROS EC11
// ==============================================================================
//   15.0 = EC11 pendek  (D=4.80, bulat=1.50, rok=3.55, gap=1.25 -> bore=10.00 mm)
//   20.0 = EC11 standar (D=6.50, bulat=4.80, rok=3.55, gap=1.25 -> bore=15.00 mm)
//   25.0 = EC11 panjang (D=6.50, bulat=9.80, rok=3.55, gap=1.25 -> bore=20.00 mm)
SHAFT_TOTAL_MM = 20.0; // [15.0, 20.0, 25.0]

// Set ke true hanya bila ingin pratinjau posisi tegak terpasang di tutup
PREVIEW_UPRIGHT = false;

// Tinggi tutup atas Main Box tempat encoder dipasang (identik SIGAS_External_Nepel_Enclosure.scad)
lid_top_t = 3.00;

// ==============================================================================
// 2. PARAMETER GEOMETRI KENOP, ROK PENUTUP MUR & POROS D-SHAFT (mm)
// ==============================================================================
// Celah bebas bibir bawah rok ke permukaan luar tutup boks saat diam
skirt_lid_gap    = 1.25;

// Pembagian zona vertikal bagian dalam kenop (diukur dari bibir bawah rok ke atas):
//   [1] Rok penutup hexagon M7 + drat : 3.55 mm (di atas celah 1.25 mm ke tutup boks)
//   [2] Bagian poros bulat             : 4.80 mm (untuk varian 20mm; 1.50mm utk 15mm; 9.80mm utk 25mm)
//   [3] Bagian kunci D atas            : 6.50 mm (+0.15 mm headroom ujung poros agar rok duduk pas)
skirt_zone_h     = 3.55;
round_zone_h     = (SHAFT_TOTAL_MM <= 16.0) ? 1.50 : ((SHAFT_TOTAL_MM >= 24.0) ? 9.80 : 4.80);
d_key_len        = (SHAFT_TOTAL_MM <= 16.0) ? 4.80 : 6.50;
top_end_tol      = 0.15; // Toleransi ujung atap agar poros tidak mengganjal sebelum rok mencapai 1.25 mm

// Dimensi Bodi Pegangan & Rok Penutup Mur Heksagon M7
knob_grip_od     = 15.60; // Diameter bodi pegangan utama (+ alur grip anti-selip)
knob_top_chamfer = 0.80;  // Chamfer tepi atas kenop
knob_cap_t       = 2.40;  // Tebal atap solid di atas ujung lubang poros

skirt_od         = 19.80; // Diameter luar rok bawah (tetap bebas >5 mm dari teks CONTROL & OK)
skirt_id         = 14.20; // Diameter rongga dalam rok (menutup lega mur M7 AF 10/11 mm diag ~12.7 mm)
skirt_rim_h      = 2.00;  // Tinggi bibir silinder luar rok paling bawah
skirt_flare_h    = (skirt_od - knob_grip_od) / 2; // 2.10 mm -> sudut luar tepat 45° (Zero Support!)

// Dimensi Lubang Poros Pas-Nyaman + Crush Ribs Halus (Poros logam Ø 6.00 mm, D-flat 4.50 mm)
// Diameter efektif di puncak rib = 6.18 - 2*0.08 = 6.02 mm; jarak datar efektif = 4.68 - 0.08 = 4.60 mm
d_shaft_bore_dia = 6.18;  // Diameter lubang poros bulat (+0.18 mm kompensasi penyusutan cetak 3D)
d_flat_across    = 4.68;  // Jarak sisi bulat ke bidang datar D (4.50 mm + 0.18 mm)
rib_protrusion   = 0.08;  // Tonjolan rusuk jepit mikro halus (pas rapat tanpa macet/memecah layer!)
rib_width        = 0.65;  // Lebar rusuk jepit

// Tekstur Grip & Indikator Arah Puncak Kenop
flute_count      = 16;
flute_cut_r      = 0.85;
top_marker_len   = 4.20;

// Kalkulasi Tinggi Total Lubang & Bodi Kenop
bore_depth       = skirt_zone_h + round_zone_h + d_key_len + top_end_tol; // 10.00 (15mm), 15.00 (20mm), 20.00 (25mm)
knob_total_h     = bore_depth + knob_cap_t;                               // 12.40 (15mm), 17.40 (20mm), 22.40 (25mm)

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

    round_z0      = skirt_zone_h;                                // 3.55 mm (batas atas zona rok hexagon)
    d_key_start_z = skirt_zone_h + round_zone_h;                 // 8.35 mm (20mm), 5.05 (15mm), 13.35 (25mm)
    cone_full_h   = (skirt_id - d_shaft_bore_dia) / 2;           // 4.01 mm untuk kerucut 45° penuh

    // Zona rongga silinder penuh untuk mur M7:
    // Untuk 20/25mm: silinder Ø 14.20 mm penuh 1.60 mm (Z_above_lid 1.25..2.85 mm) -> kerucut 45° ke Ø 6.18 mm di Z=5.61 mm
    // Untuk 15mm:    silinder Ø 14.20 mm penuh 1.04 mm -> kerucut 45° selesai tepat di d_key_start_z (5.05 mm)
    cone_end_z    = min(d_key_start_z - 0.05, round_z0 + 2.06);
    cone_start_z  = max(1.00, cone_end_z - cone_full_h);
    d_ramp_h      = 1.00; // Transisi miring 45° dari lubang bulat ke bidang D (di dalam zona D agar tak mentok bahu bulat!)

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

            // --- C. RONGGA DALAM ROK PENUTUP HEXAGON (Ø 14.20 MM + KERUCUT 45° ZERO SUPPORT) ---
            translate([0, 0, -0.1])
                cylinder(d=skirt_id, h=cone_start_z + 0.12);
            translate([0, 0, cone_start_z])
                cylinder(d1=skirt_id, d2=d_shaft_bore_dia, h=(cone_end_z - cone_start_z) + 0.02);

            // --- D. LUBANG POROS: BULAT DI BAWAH + KUNCI D DI ATAS (AMAN BAHU POROS!) ---
            // 1. Bagian poros bulat penuh Ø 6.18 mm (di atas cone_end_z hingga awal kunci D)
            if (d_key_start_z > cone_end_z) {
                translate([0, 0, cone_end_z - 0.02])
                    cylinder(d=d_shaft_bore_dia, h=(d_key_start_z - cone_end_z) + 0.04);
            }
            // 2. Transisi loft 45° dari lubang bulat ke profil D-key (dimulai pada Z = d_key_start_z, aman bahu bulat!)
            hull() {
                translate([0, 0, d_key_start_z - 0.02])
                    cylinder(d=d_shaft_bore_dia, h=0.05);
                translate([0, 0, d_key_start_z + d_ramp_h])
                    d_key_bore_cyl(0.05);
            }
            // 3. Bagian pengunci D-shaft atas (total zona D = 6.50 mm + 0.15 mm headroom)
            translate([0, 0, d_key_start_z + d_ramp_h - 0.02])
                d_key_bore_cyl(bore_depth - (d_key_start_z + d_ramp_h) + 0.02);

            // --- E. GARIS TAKIK INDIKATOR PUNCAK KENOP ---
            translate([-0.60, knob_grip_od/2 - top_marker_len - knob_top_chamfer, knob_total_h - 0.60])
                cube([1.20, top_marker_len + knob_top_chamfer + 0.60, 0.80]);
        }

        // --- F. 3 RUSUK JEPIT MIKRO HALUS (0.08 MM) ANTI-LONGGAR & MASUK PENUH ---
        // Menjepit poros simetris dari 3 titik (0° kanan, 180° kiri, -90° belakang -Y menekan ke dinding datar D)
        rib_z0 = cone_end_z + 0.25;
        rib_z1 = bore_depth - 0.25;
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
