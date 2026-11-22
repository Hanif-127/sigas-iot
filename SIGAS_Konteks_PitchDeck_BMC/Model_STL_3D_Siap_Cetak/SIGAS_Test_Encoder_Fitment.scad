// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - Kupon Uji Cepat Fitment Encoder EC11
// BERKAS: SIGAS_Test_Encoder_Fitment.scad
// TUJUAN: Cetak super cepat (~4-5 menit, <1.5g) dudukan Rotary Encoder Bare EC11
//         dengan parameter 1:1 IDENTIK dengan sigas_lid_y_nepel() di
//         SIGAS_External_Nepel_Enclosure.scad (plafon dalam datar rata tanpa
//         ceruk lingkaran, kotakan 12.30 x 12.30 x 4.00 mm, lubang drat Ø 7.30 mm).
// ==============================================================================

$fn = 60;

// ==============================================================================
// 1. PARAMETER ENCODER EC11 (IDENTIK 1:1 DENGAN SIGAS_External_Nepel_Enclosure.scad)
// ==============================================================================
lid_h        = 18.5;   // Tinggi tutup penuh (rujukan koordinat Z lokal)
lid_top_t    = 3.0;    // Tebal plafon tutup atas (3.00 mm seragam)
ceiling_z    = lid_h - lid_top_t; // 15.50 mm (plafon dalam datar)

ky_bush_dia  = 7.30;   // Lubang tembus drat M7 x 0.75 mm (OD 6.8-7.0 mm + clearance)
ky_body_sq   = 12.30;  // Kotakan penahan dalam pas presisi bodi encoder non-PCB (12.25 -> 12.30 x 12.30 mm!)
ky_wall_h    = 4.00;   // Tinggi dinding dalam penahan encoder (4.00 mm spesifik)
ky_wall_t    = 1.80;   // Tebal dinding kotakan penahan encoder (1.80 mm -> luar 15.90 x 15.90 mm)
ky_outer_r   = 1.50;   // Radius sudut luar kotakan penahan encoder

// Margin tipis plat alas di sekeliling kotakan 15.90 x 15.90 mm (1.05 mm/sisi -> total 18.00 x 18.00 mm ringkas!)
// Ubah ke 0.0 bila ingin plat bawah rata lurus 15.90 x 15.90 mm dengan dinding kotakan.
test_margin  = 1.05;
test_plate_w = (ky_body_sq + 2*ky_wall_t) + 2*test_margin; // 18.00 mm

module rounded_box(w, d, h, r) {
    hull() {
        translate([r, r, 0]) cylinder(r=r, h=h);
        translate([w-r, r, 0]) cylinder(r=r, h=h);
        translate([r, d-r, 0]) cylinder(r=r, h=h);
        translate([w-r, d-r, 0]) cylinder(r=r, h=h);
    }
}

// Geometri Uji Encoder dalam koordinat Tutup Asli (pusat poros di X=0, Y=0; permukaan luar tutup di Z=lid_h)
module sigas_encoder_fitment_test_upright() {
    difference() {
        union() {
            // Plat plafon tutup 3.00 mm (Z = ceiling_z .. lid_h = 15.50 .. 18.50 mm)
            translate([-test_plate_w/2, -test_plate_w/2, ceiling_z])
                rounded_box(test_plate_w, test_plate_w, lid_top_t, ky_outer_r + test_margin * 0.5);

            // F. Kotakan Penahan Anti-Putar Rotary Encoder Non-PCB EC11 (Dalam 12.30 x 12.30 mm, Tinggi 4.00 mm)
            // Identik 1:1 dengan sigas_lid_y_nepel()
            translate([0, 0, ceiling_z - ky_wall_h]) {
                difference() {
                    translate([-ky_body_sq/2 - ky_wall_t, -ky_body_sq/2 - ky_wall_t, 0])
                        rounded_box(ky_body_sq + 2*ky_wall_t, ky_body_sq + 2*ky_wall_t, ky_wall_h + 0.1, ky_outer_r);
                    translate([-ky_body_sq/2, -ky_body_sq/2, -0.5])
                        cube([ky_body_sq, ky_body_sq, ky_wall_h + 1.5]);
                }
            }
        }

        // 5. Lubang Poros Drat M7 Modul Rotary Encoder Bare EC11 (Ø 7.30 mm, Plafon Dalam Datar Tanpa Ceruk Lingkaran!)
        translate([0, 0, -2])
            cylinder(d=ky_bush_dia, h=lid_h + 10);
    }
}

// ==============================================================================
// ORIENTASI CETAK (SAMA PERSIS DENGAN MODE = 2 TUTUP PENUH: TERBALIK DI ATAS BED Z=0)
// ==============================================================================
translate([test_plate_w/2, test_plate_w/2, lid_h])
    rotate([180, 0, 0])
    sigas_encoder_fitment_test_upright();
