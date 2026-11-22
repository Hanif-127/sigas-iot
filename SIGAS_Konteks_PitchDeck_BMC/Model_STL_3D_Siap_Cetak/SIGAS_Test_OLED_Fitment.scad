// ==============================================================================
// PROYEK: SIGAS (Sistem Integrasi Gas Aman) - Kupon Uji Cepat Fitment OLED 0.96"
// BERKAS: SIGAS_Test_OLED_Fitment.scad (Standar Drawing-GME12864-10)
// TUJUAN: Cetak cepat (~15-20 menit) dudukan & jendela OLED 0.96" GME12864-10
//         dengan parameter 1:1 IDENTIK dengan sigas_lid_y_nepel() di
//         SIGAS_External_Nepel_Enclosure.scad untuk memvalidasi masuk-tidaknya
//         modul OLED sebelum mencetak tutup penuh.
// ==============================================================================

$fn = 60;

// Set ke true bila ingin sekalian mencetak Back Clamp OLED (29.20 x 27.40 mm)
// di samping kupon uji (atau cetak langsung SIGAS_OLED_Back_Clamp.stl terbaru).
PRINT_BACK_CLAMP = false;

// ==============================================================================
// 1. PARAMETER OLED GME12864-10 (IDENTIK 1:1 DENGAN SIGAS_External_Nepel_Enclosure.scad)
// ==============================================================================
lid_h             = 18.5;   // Tinggi tutup penuh (rujukan koordinat Z lokal)
lid_top_t         = 3.0;    // Tebal plafon tutup atas (3.00 mm seragam)
ceiling_z         = lid_h - lid_top_t; // 15.50 mm
cradle_wall_t     = 1.8;    // Tebal dinding kantong cradle OLED (1.80 mm)

// Dimensi Modul OLED 0.96" GME12864-10 (PCB 28.80±0.50 x 27.00±0.50 x 1.2 mm, Tebal Total 2.80 MAX)
oled_pcb_w        = 28.80;  // Lebar fisik PCB GME12864-10 (maks 29.30 mm)
oled_pcb_h        = 27.00;  // Tinggi fisik PCB GME12864-10 (maks 27.50 mm)
oled_active_off_y = 1.90;   // Offset vertikal pusat Active Area/VA menuju sisi 4-pin (+Y)
oled_glass_off_y  = 0.00;   // Pusat rentang Kaca+COF 19.26 mm tepat di tengah PCB (Y=0)

// Bukaan Jendela, Kantong PCB, & Ceruk Kaca (Parameter yang diuji)
oled_win_w        = 23.60;  // Lebar jendela aktif (dalam V.A 23.74 mm, bebas di luar A.A 21.74 mm)
oled_win_h        = 12.40;  // Tinggi jendela aktif (dalam V.A 12.86 mm, bebas di luar A.A 10.86 mm)
oled_pocket_w     = 29.70;  // Lebar rongga kantong PCB OLED (28.80 + 0.90 mm -> muat +0.40 walau maks 29.30!)
oled_pocket_h     = 27.90;  // Tinggi rongga kantong PCB OLED (27.00 + 0.90 mm -> muat +0.40 walau maks 27.50!)
oled_glass_pkt_w  = 27.30;  // Lebar ceruk relief kaca (bebas 0.30/sisi dari 26.70 mm)
oled_glass_pkt_h  = 19.90;  // Tinggi ceruk relief kaca+COF (19.26 + 0.64 mm)
oled_glass_rel_z  = 1.75;   // Kedalaman ceruk relief kaca masuk ke plafon atas (1.60 MAX + 0.15 mm)
oled_cradle_h     = 4.90;   // Tinggi dinding cradle bawah OLED

// Ukuran Plat Kupon Uji (mengelilingi cradle 33.3 x 31.5 mm dengan margin pegang + label PIN +Y)
test_plate_w      = 44.0;   // X: -22.0 .. +22.0 mm
test_plate_y0     = -21.0;  // Tepi bawah (-Y)
test_plate_y1     = 24.0;   // Tepi atas (+Y, ruang penanda arah "PIN +Y")
test_plate_r      = 3.0;

module rounded_box(w, d, h, r) {
    hull() {
        translate([r, r, 0]) cylinder(r=r, h=h);
        translate([w-r, r, 0]) cylinder(r=r, h=h);
        translate([r, d-r, 0]) cylinder(r=r, h=h);
        translate([w-r, d-r, 0]) cylinder(r=r, h=h);
    }
}

// Geometri Uji OLED dalam koordinat Tutup Asli (pusat PCB OLED di X=0, Y=0; top lid di Z=lid_h)
module sigas_oled_fitment_test_upright() {
    difference() {
        union() {
            // Plat plafon tutup 3.00 mm (Z = ceiling_z .. lid_h = 15.5 .. 18.5 mm)
            translate([-test_plate_w/2, test_plate_y0, ceiling_z])
                rounded_box(test_plate_w, test_plate_y1 - test_plate_y0, lid_top_t, test_plate_r);

            // D. Dinding Penahan Kantong OLED 0.96" (Identik 1:1 dengan sigas_lid_y_nepel)
            translate([0, 0, ceiling_z - oled_cradle_h]) {
                difference() {
                    translate([-(oled_pocket_w/2 + cradle_wall_t), -(oled_pocket_h/2 + cradle_wall_t), 0])
                        rounded_box(oled_pocket_w + 2*cradle_wall_t, oled_pocket_h + 2*cradle_wall_t, oled_cradle_h + 0.5, 2.0);
                    translate([-oled_pocket_w/2, -oled_pocket_h/2, -0.5])
                        cube([oled_pocket_w, oled_pocket_h, oled_cradle_h + 1.0]);
                }
            }
        }

        // 3a. Bukaan jendela aktif layar (23.60 x 12.40 mm) di Y = +oled_active_off_y (+1.90 mm)
        translate([0, oled_active_off_y, lid_h/2])
            cube([oled_win_w, oled_win_h, lid_h * 3], center=true);

        // 3b. Ceruk relief panel kaca + COF OLED (27.30 x 19.90 x 1.75 mm masuk plafon) di Y = 0.00 mm
        translate([0, oled_glass_off_y, ceiling_z + oled_glass_rel_z/2 - 0.1])
            cube([oled_glass_pkt_w, oled_glass_pkt_h, oled_glass_rel_z + 0.2], center=true);

        // 3c. Alur relief tonjolan solder 4-pin header di sisi +Y (pusat 2.00 mm dari tepi atas PCB -> +11.50 mm)
        translate([0, oled_pcb_h/2 - 2.00, ceiling_z + 0.85])
            cube([13.00, 3.80, 1.90], center=true);

        // 3d. Ceruk relief ekor pita flex/FPC terlipat di tepi bawah -Y (menjorok hingga -12.41 mm)
        translate([0, -oled_pcb_h/2 + 2.00, ceiling_z + 0.55])
            cube([15.00, 3.20, 1.30], center=true);

        // 4. Jendela Snap-Fit Tembus di Dinding Kiri & Kanan Cradle untuk Back Clamp OLED
        translate([0, 0, ceiling_z - 4.00]) {
            for (sx = [-oled_pocket_w/2 - cradle_wall_t/2, oled_pocket_w/2 + cradle_wall_t/2]) {
                translate([sx, 0, 1.15])
                    cube([cradle_wall_t + 1.2, 15.0, 2.30], center=true);
            }
        }

        // Penanda orientasi arah 4-pin (+Y) agar tidak terbalik saat uji coba pasang
        // (mirror Y agar setelah rotate([180,0,0]) ke alas bed Z=0 tulisannya terbaca tegak normal!)
        translate([0, 20.2, ceiling_z - 0.12])
            linear_extrude(height = 0.72, convexity = 8)
            mirror([0, 1, 0])
            text("PIN +Y", size=2.4, font="Arial:style=Bold", halign="center", valign="center");
    }
}

// Opsional: modul Back Clamp identik 1:1 dengan GME12864-10 (29.20 x 27.40 mm)
module sigas_oled_back_cover_ref() {
    clamp_w = oled_pocket_w - 0.50;
    clamp_h = oled_pocket_h - 0.50;
    clamp_t = 2.20;
    pad_h   = 0.40;
    difference() {
        union() {
            rounded_box(clamp_w, clamp_h, clamp_t, 1.5);
            translate([3.2, 0.8, clamp_t - 0.1]) cube([5.5, 2.4, pad_h + 0.1]);
            translate([clamp_w - 8.7, 0.8, clamp_t - 0.1]) cube([5.5, 2.4, pad_h + 0.1]);
            translate([3.2, 3.0, clamp_t - 0.1]) cube([2.2, clamp_h - 4.2, pad_h + 0.1]);
            translate([clamp_w - 5.4, 3.0, clamp_t - 0.1]) cube([2.2, clamp_h - 4.2, pad_h + 0.1]);
            translate([3.2, clamp_h - 3.0, clamp_t - 0.1]) cube([3.0, 2.2, pad_h + 0.1]);
            translate([clamp_w - 6.2, clamp_h - 3.0, clamp_t - 0.1]) cube([3.0, 2.2, pad_h + 0.1]);
            for (side = [-1, 1]) {
                x_in  = (side == -1) ? 0.0 : (clamp_w - 0.30);
                x_tip = (side == -1) ? -0.75 : (clamp_w + 0.10);
                translate([0, clamp_h/2 - 6.0, 0])
                    hull() {
                        translate([x_in, 0.5, 0.30]) cube([0.30, 11.0, 1.50]);
                        translate([x_tip, 1.0, 0.55]) cube([0.65, 10.0, 0.90]);
                    }
            }
        }
        translate([clamp_w/2 - 7.5, clamp_h - 8.5, -1]) cube([15.0, 10.0, clamp_t + pad_h + 3]);
        for (sx = [1.25, clamp_w - 2.40]) {
            translate([sx, clamp_h/2 - 8.0, -1]) cube([1.15, 16.0, clamp_t + pad_h + 3]);
        }
        for (gy = [5.5 : 3.5 : clamp_h - 11.5]) {
            translate([5.0, gy, -0.2]) cube([clamp_w - 10.0, 1.2, 0.6]);
        }
    }
}

// ==============================================================================
// ORIENTASI CETAK (SAMA PERSIS DENGAN MODE = 2 TUTUP PENUH: TERBALIK DI ATAS BED Z=0)
// ==============================================================================
translate([test_plate_w/2, test_plate_y1, lid_h])
    rotate([180, 0, 0])
    sigas_oled_fitment_test_upright();

if (PRINT_BACK_CLAMP) {
    translate([test_plate_w + 8.0, 7.0, 0])
        sigas_oled_back_cover_ref();
}
