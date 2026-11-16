import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls

doc = docx.Document()

# Page setup - Margins 2.54 cm
for section in doc.sections:
    section.top_margin = Inches(1)
    section.bottom_margin = Inches(1)
    section.left_margin = Inches(1)
    section.right_margin = Inches(1)

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = parse_xml(f'<w:tcMar {nsdecls("w")}><w:top w:w="{top}" w:type="dxa"/><w:bottom w:w="{bottom}" w:type="dxa"/><w:left w:w="{left}" w:type="dxa"/><w:right w:w="{right}" w:type="dxa"/></w:tcMar>')
    tcPr.append(tcMar)

def add_header(text, level=1):
    h = doc.add_paragraph()
    run = h.add_run(text)
    run.bold = True
    run.font.name = 'Arial'
    if level == 1:
        run.font.size = Pt(13)
        run.font.color.rgb = RGBColor(15, 23, 42)
        h.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif level == 2:
        run.font.size = Pt(11)
        run.font.color.rgb = RGBColor(30, 41, 59)
        h.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif level == 3:
        run.font.size = Pt(11)
        run.font.color.rgb = RGBColor(15, 23, 42)
        h.alignment = WD_ALIGN_PARAGRAPH.LEFT
    return h

# Title
add_header('PANDUAN PENYUSUNAN RENCANA ANGGARAN BIAYA (RAB) DAN JUSTIFIKASI KEBUTUHAN RIIL SOLUSI', 1)
add_header('STEAMPreneur SMK TAHUN 2026 (KATEGORI IT DAN NON-IT)', 2)
sub = doc.add_paragraph('"Solusi Nyata Untuk Indonesia" Direktorat Sekolah Menengah Kejuruan – Kementerian Pendidikan Dasar dan Menengah\n')
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
sub.runs[0].font.name = 'Arial'
sub.runs[0].font.size = Pt(9.5)
sub.runs[0].font.italic = True
sub.runs[0].font.color.rgb = RGBColor(100, 116, 139)

# Identitas Karya
p_info = doc.add_paragraph()
r1 = p_info.add_run('KARYA INOVATIF: ')
r1.bold = True
r1.font.name = 'Arial'
r1.font.size = Pt(10)
r2 = p_info.add_run('SIGAS (Sistem Integrasi Gas Aman): Proteksi Kebocoran dan Kontrol Katup Otomatis LPG untuk UMKM Kuliner\n')
r2.font.name = 'Arial'
r2.font.size = Pt(10)

# Section I
add_header('I. KETENTUAN DAN STRUKTUR PENGALOKASIAN DANA RIIL', 3)
p_ket = doc.add_paragraph(
    'Penyusunan Rencana Anggaran Biaya (RAB) pada Program STEAMPreneur SMK Tahun 2026 dirancang murni untuk mengidentifikasi kebutuhan riil teknis tim dalam merealisasikan ide menjadi purwarupa fungsional (working prototype), baik berupa high-fidelity prototype untuk Kategori IT maupun produk fisik/alat teruji untuk Kategori Non-IT.\n\n'
    'Prinsip Kebutuhan Riil Solusi (Needs-Based Budgeting):\n'
    '1. Esensial & Fungsional: Anggaran yang diidentifikasi berkorelasi langsung dengan komponen Science, Technology, Engineering, Arts, dan Mathematics (STEAM) serta tahapan kerja teknis purwarupa SIGAS.\n'
    '2. Efisiensi & Plafon Dana: Identifikasi kebutuhan dana tepat sebesar Rp5.000.000,00 (Plafon Maksimal). Efisiensi dan ketepatan perhitungan numerasi kontekstual menjadi poin penilaian utama.\n'
    '3. Pemanfaatan Sarana Sekolah: Alat utama laboratorium/bengkel sekolah (mesin perkakas, laptop perancangan, 3D printer sekolah, solder station, multimeter digital, tang, toolkit obeng/kunci pas, dan APAR laboratorium) dipinjam dari fasilitas satuan pendidikan (kontribusi in-kind sekolah), sehingga alokasi dana murni difokuskan untuk material habis pakai, jasa fabrikasi khusus, pengujian lapangan, dan kemasan.\n\n'
    'Komposisi 3 Pos Pengeluaran Teknis:\n'
    '• Pos 1: Belanja Bahan Baku & Komponen Prototipe (Maksimum 60%): Rp3.000.000,00 (60,00%)\n'
    '• Pos 2: Sewa Sarana Khusus & Jasa Teknis Eksternal (Maksimum 20%): Rp1.000.000,00 (20,00%)\n'
    '• Pos 3: Uji Coba Pengguna & Kemasan Purwarupa (Maksimum 20%): Rp1.000.000,00 (20,00%)\n'
)
p_ket.runs[0].font.name = 'Arial'
p_ket.runs[0].font.size = Pt(9.5)

# Section II: Tabel 1
add_header('II. FORMAT REKAPITULASI RENCANA ANGGARAN BIAYA (RAB)', 3)
p_t1 = doc.add_paragraph('Tabel 1. Format Rekapitulasi Rencana Anggaran Biaya Kebutuhan Riil')
p_t1.runs[0].bold = True
p_t1.runs[0].font.name = 'Arial'
p_t1.runs[0].font.size = Pt(10)

t1 = doc.add_table(rows=7, cols=4)
t1.alignment = WD_TABLE_ALIGNMENT.CENTER
t1_headers = ['No', 'Jenis Pengeluaran', 'Sumber Dana', 'Besaran Dana (Rp)']
for col_idx, text in enumerate(t1_headers):
    cell = t1.cell(0, col_idx)
    cell.text = text
    set_cell_background(cell, 'F1F5F9')
    set_cell_margins(cell, 120, 120, 140, 140)
    for p in cell.paragraphs:
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(9)

t1_data = [
    ('1', 'Bahan Habis Pakai\n(maksimum 60% dari jumlah dana yang diusulkan)', 'Dana Bantuan STEAMPreneur\n(Didukung Sarana Lab & Bengkel Sekolah In-Kind)', 'Rp3.000.000,00\n(60,00%)'),
    ('', '', 'Mitra / DUDI (jika ada)', 'Rp0,00'),
    ('2', 'Sewa dan Jasa\n(maksimum 20% dari jumlah dana yang diusulkan)', 'Dana Bantuan STEAMPreneur', 'Rp1.000.000,00\n(20,00%)'),
    ('', '', 'Mitra / DUDI (jika ada)', 'Rp0,00'),
    ('3', 'Uji Coba Pengguna & Kemasan Purwarupa\n(maksimum 20% dari jumlah dana yang diusulkan)', 'Dana Bantuan STEAMPreneur', 'Rp1.000.000,00\n(20,00%)'),
    ('', '', 'Mitra / DUDI (jika ada)', 'Rp0,00'),
]

for row_idx, data in enumerate(t1_data):
    for col_idx, text in enumerate(data):
        cell = t1.cell(row_idx + 1, col_idx)
        cell.text = text
        set_cell_margins(cell, 100, 100, 120, 120)
        for p in cell.paragraphs:
            if col_idx in [0, 3]:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            for r in p.runs:
                r.font.name = 'Arial'
                r.font.size = Pt(8.5)

# Grand Total Row for Table 1
t1.cell(6, 0).merge(t1.cell(6, 2))
t1.cell(6, 0).text = 'TOTAL KESELURUHAN (GRAND TOTAL)'
t1.cell(6, 3).text = 'Rp5.000.000,00'
set_cell_background(t1.cell(6, 0), 'E2E8F0')
set_cell_background(t1.cell(6, 3), 'E2E8F0')
for c in [t1.cell(6, 0), t1.cell(6, 3)]:
    for p in c.paragraphs:
        if c == t1.cell(6, 0):
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(9)

doc.add_paragraph()

# Section III: Tabel 2
add_header('III. FORMAT JUSTIFIKASI ANGGARAN KEGIATAN', 3)
p_t2 = doc.add_paragraph('Tabel 2. Format Justifikasi Anggaran Kegiatan STEAMPreneur SMK 2026')
p_t2.runs[0].bold = True
p_t2.runs[0].font.name = 'Arial'
p_t2.runs[0].font.size = Pt(10)

pos1_items = [
    ('ESP32 DevKit V1 38-Pin (Mikrokontroler IoT Dual-Core Wi-Fi/Bluetooth)', 2, 'Unit', 79000),
    ('Sensor Gas Semikonduktor MQ-6 (Sensor Indikatif Deteksi LPG & Butana)', 4, 'Unit', 23000),
    ('Motor Servo Metal Gear High-Torque TD8120MG 20 kg.cm (180 deg)', 2, 'Unit', 154000),
    ('Modul Real-Time Clock RTC DS3231 I2C High Precision + Baterai', 2, 'Unit', 51000),
    ('Adaptor Switching Power Supply 12V 5A DC Stabil', 2, 'Unit', 65000),
    ('Modul Step-Down DC-DC LM2596 (Regulator Penurun Tegangan 12V ke 5V)', 4, 'Unit', 18000),
    ('Buzzer Aktif 12V Suara Keras (Alarm Peringatan Lokal)', 2, 'Unit', 38000),
    ('Filamen 3D Printing PETG Tahan Panas Dapur 1 kg (Casing Enclosure SIGAS)', 2, 'Roll', 145000),
    ('Filamen 3D Printing Tough PLA High Impact 1 kg (Dudukan Mekanis & Tuas)', 2, 'Roll', 135000),
    ('Regulator Gas LPG Tabung 3 kg SNI Tipe Putar (Spesimen Uji Mekanis)', 3, 'Unit', 95000),
    ('Tabung Gas LPG 3 kg & Pengisian Refill Uji Kerapatan Katup', 3, 'Tabung', 160000),
    ('Plat Aluminium & Bracket Pengait Leher Tabung Gas (Custom)', 2, 'Set', 125000),
    ('Nepel Kuningan (Brass Nipple 3/8) & Klem Selang Gas Stainless Steel', 6, 'Set', 16000),
    ('Kabel Silikon Fleksibel AWG 24 Tiga Jalur Tahan Panas (10 Meter)', 2, 'Roll', 42000),
    ('Timah Solder Paragon 60/40 Grade Khusus Elektronika', 2, 'Roll', 42500),
    ('Komponen Elektronika Pendukung (PCB Matrix, Terminal Block, LED, Sakelar)', 2, 'Paket', 55000),
    ('Bahan Habis Pakai Uji Kerapatan (Cairan Indikator Sabun & Karet Seal Tabung)', 2, 'Paket', 20000),
    ('Kertas HVS A4 80 gr dan ATK Perancangan Portofolio Desain (Maks. 2 Rim)', 1, 'Paket', 72000),
]

pos2_items = [
    ('Jasa 3D Printing Presisi Industri SLA/FDM Casing Kotak Utama & Tutup Cover', 2, 'Set', 225000),
    ('Jasa Pemotongan Laser Cutting & Bending CNC Plat Baja Pengait Dudukan Regulator', 2, 'Set', 150000),
    ('Sewa Layanan Cloud Database & Konektivitas API IoT Realtime (Firebase/Cloud Server 6 Bulan)', 1, 'Paket', 250000),
]

pos3_items = [
    ('Pembelian Paket Data / Kuota Internet Sinkronisasi IoT & Tim (Maks. Rp100.000/bln)', 3, 'Bulan', 100000),
    ('Cetak Kemasan Box Hard-Cover Purwarupa SIGAS + Busa Pelindung Foam', 2, 'Kotak', 150000),
    ('Cetak Stiker Label QR Code Identitas Alat, PIN Pairing & Branding Tahan Air (Vinyl Glossy)', 20, 'Lembar', 7500),
    ('Cetak Modul Buku Panduan Keselamatan & SOP Operasional untuk Kios UMKM Mitra', 10, 'Buku', 15000),
    ('Insentif Bahan Baku Kompensasi Kios untuk Pengujian Keterpakaian (UAT) di 2 UMKM Kuliner Purwokerto Selatan', 2, 'Kios', 50000),
]

num_rows = 1 + 1 + len(pos1_items) + 1 + 1 + len(pos2_items) + 1 + 1 + len(pos3_items) + 1 + 1 + 1
t2 = doc.add_table(rows=num_rows, cols=6)
t2.alignment = WD_TABLE_ALIGNMENT.CENTER

t2_headers = ['No', 'Jenis Pengeluaran', 'Volume', 'Satuan', 'Harga Satuan (Rp)', 'Total (Rp)']
for col_idx, text in enumerate(t2_headers):
    cell = t2.cell(0, col_idx)
    cell.text = text
    set_cell_background(cell, 'F1F5F9')
    set_cell_margins(cell, 120, 120, 120, 120)
    for p in cell.paragraphs:
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(8.5)

def format_rupiah(val):
    return f'Rp{val:,.0f}'.replace(',', '.')

curr_row = 1

# POS 1
cell_p1 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 5))
cell_p1.text = '1. Belanja Bahan Habis Pakai (Maks. 60%)'
set_cell_background(cell_p1, 'E2E8F0')
for p in cell_p1.paragraphs:
    for r in p.runs:
        r.bold = True
        r.font.name = 'Arial'
        r.font.size = Pt(8.5)
curr_row += 1

sub1 = 0
for idx, (name, vol, sat, price) in enumerate(pos1_items):
    tot = vol * price
    sub1 += tot
    cells = t2.rows[curr_row].cells
    cells[0].text = f'1.{idx+1}'
    cells[1].text = name
    cells[2].text = str(vol)
    cells[3].text = sat
    cells[4].text = format_rupiah(price)
    cells[5].text = format_rupiah(tot)
    for c_i, c in enumerate(cells):
        set_cell_margins(c, 70, 70, 90, 90)
        for p in c.paragraphs:
            if c_i in [0, 2, 3]:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            elif c_i in [4, 5]:
                p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
            for r in p.runs:
                r.font.name = 'Arial'
                r.font.size = Pt(8)
    curr_row += 1

# Subtotal Pos 1
c_sub1 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 4))
c_sub1.text = 'SUB TOTAL POS 1 (Maksimum 60%)'
t2.cell(curr_row, 5).text = format_rupiah(sub1)
set_cell_background(c_sub1, 'F8FAFC')
set_cell_background(t2.cell(curr_row, 5), 'F8FAFC')
for c in [c_sub1, t2.cell(curr_row, 5)]:
    for p in c.paragraphs:
        if c == c_sub1:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(8.5)
curr_row += 1

# POS 2
cell_p2 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 5))
cell_p2.text = '2. Belanja Sewa dan Jasa (Maks. 20%)'
set_cell_background(cell_p2, 'E2E8F0')
for p in cell_p2.paragraphs:
    for r in p.runs:
        r.bold = True
        r.font.name = 'Arial'
        r.font.size = Pt(8.5)
curr_row += 1

sub2 = 0
for idx, (name, vol, sat, price) in enumerate(pos2_items):
    tot = vol * price
    sub2 += tot
    cells = t2.rows[curr_row].cells
    cells[0].text = f'2.{idx+1}'
    cells[1].text = name
    cells[2].text = str(vol)
    cells[3].text = sat
    cells[4].text = format_rupiah(price)
    cells[5].text = format_rupiah(tot)
    for c_i, c in enumerate(cells):
        set_cell_margins(c, 70, 70, 90, 90)
        for p in c.paragraphs:
            if c_i in [0, 2, 3]:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            elif c_i in [4, 5]:
                p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
            for r in p.runs:
                r.font.name = 'Arial'
                r.font.size = Pt(8)
    curr_row += 1

# Subtotal Pos 2
c_sub2 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 4))
c_sub2.text = 'SUB TOTAL POS 2 (Maksimum 20%)'
t2.cell(curr_row, 5).text = format_rupiah(sub2)
set_cell_background(c_sub2, 'F8FAFC')
set_cell_background(t2.cell(curr_row, 5), 'F8FAFC')
for c in [c_sub2, t2.cell(curr_row, 5)]:
    for p in c.paragraphs:
        if c == c_sub2:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(8.5)
curr_row += 1

# POS 3
cell_p3 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 5))
cell_p3.text = '3. Uji Coba Pengguna & Kemasan Purwarupa (Maks. 20%)'
set_cell_background(cell_p3, 'E2E8F0')
for p in cell_p3.paragraphs:
    for r in p.runs:
        r.bold = True
        r.font.name = 'Arial'
        r.font.size = Pt(8.5)
curr_row += 1

sub3 = 0
for idx, (name, vol, sat, price) in enumerate(pos3_items):
    tot = vol * price
    sub3 += tot
    cells = t2.rows[curr_row].cells
    cells[0].text = f'3.{idx+1}'
    cells[1].text = name
    cells[2].text = str(vol)
    cells[3].text = sat
    cells[4].text = format_rupiah(price)
    cells[5].text = format_rupiah(tot)
    for c_i, c in enumerate(cells):
        set_cell_margins(c, 70, 70, 90, 90)
        for p in c.paragraphs:
            if c_i in [0, 2, 3]:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            elif c_i in [4, 5]:
                p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
            for r in p.runs:
                r.font.name = 'Arial'
                r.font.size = Pt(8)
    curr_row += 1

# Subtotal Pos 3
c_sub3 = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 4))
c_sub3.text = 'SUB TOTAL POS 3 (Maksimum 20%)'
t2.cell(curr_row, 5).text = format_rupiah(sub3)
set_cell_background(c_sub3, 'F8FAFC')
set_cell_background(t2.cell(curr_row, 5), 'F8FAFC')
for c in [c_sub3, t2.cell(curr_row, 5)]:
    for p in c.paragraphs:
        if c == c_sub3:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(8.5)
curr_row += 1

# Grand Total
grand_tot = sub1 + sub2 + sub3
c_gt = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 4))
c_gt.text = 'GRAND TOTAL'
t2.cell(curr_row, 5).text = format_rupiah(grand_tot)
set_cell_background(c_gt, 'CBD5E1')
set_cell_background(t2.cell(curr_row, 5), 'CBD5E1')
for c in [c_gt, t2.cell(curr_row, 5)]:
    for p in c.paragraphs:
        if c == c_gt:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        else:
            p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        for r in p.runs:
            r.bold = True
            r.font.name = 'Arial'
            r.font.size = Pt(9.5)
curr_row += 1

# Terbilang
c_terbilang = t2.cell(curr_row, 0)
t2.cell(curr_row, 0).merge(t2.cell(curr_row, 5))
c_terbilang.text = 'TERBILANG: Lima Juta Rupiah'
set_cell_background(c_terbilang, 'F1F5F9')
for p in c_terbilang.paragraphs:
    for r in p.runs:
        r.italic = True
        r.bold = True
        r.font.name = 'Arial'
        r.font.size = Pt(9)

# Tanda Tangan
doc.add_paragraph('\n')
p_sign = doc.add_paragraph()
p_sign.alignment = WD_ALIGN_PARAGRAPH.RIGHT
r_s = p_sign.add_run('Purwokerto, 26 Oktober 2026\nMengetahui,\nGuru Pendamping Inovasi STEAMPreneur,\n\n\n\n\n(________________________________________)\nNIP. ')
r_s.font.name = 'Arial'
r_s.font.size = Pt(10)

out_path = r'C:\Users\HP\Documents\Lomba\sigas-stempreneur\RAB_Kebutuhan_Riil_SIGAS_STEAMPreneur_2026.docx'
doc.save(out_path)
print('Document generated successfully at:', out_path)
