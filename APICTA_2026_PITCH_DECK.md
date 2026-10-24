# SIGAS — Road to APICTA 2026 Pitch Deck & Presentation Guide
**Competition**: APICTA 2026 Selection (developerday.id / Road to APICTA 2026)  
**Track**: Tertiary / School Project / IoT & Digital Innovation  
**Standard**: 13 Mandatory Sections | English Language | Max 15 Pages | Demo Video Link Included  

---

## Part 1: Screenshot & Visual Asset Preparation Checklist (Slide 06 & Throughout)

Siapkan tangkapan layar (screenshot) dan foto berikut untuk disisipkan ke slide deck Anda. Semua visual ini diambil langsung dari aplikasi Flutter dan hardware fisik yang telah kita kembangkan dan uji bersama:

### 1. Flutter Mobile App Screenshots
| No | Screen Name / View | Cara Mengambil (How to Capture) | Elemen Kunci yang Harus Terlihat |
|:---|:---|:---|:---|
| **SS-1** | **Live Gas Monitoring Dashboard (Normal State)** | Buka aplikasi Flutter di HP/emulator -> Pilih unit aktif (misal `Warung Rames`) | • Gauge radial 270° warna hijau (misal ~35-86 PPM LPG)<br>• Status badge: *"Dapur Aman & Terkendali"*<br>• Indikator katup: *"Gas Mengalir (Terbuka)"*<br>• Kartu suhu & kelembaban dapur |
| **SS-2** | **Emergency Auto-Cutoff Alert (Simulated / Triggered State)** | Naikkan nilai PPM di Firebase `gas_ppm: 1479` atau dekatkan gas pemantik | • Gauge 270° warna merah terang (1,479 PPM)<br>• Warning Banner: *"Katup Ditutup Otomatis — Bahaya Kebocoran Gas"*<br>• Switch katup otomatis beralih ke *"Gas Diputus (Tertutup)"*<br>• Tombol *"Bisukan Alarm"* aktif |
| **SS-3** | **Daily Operational Schedule & RTC Config** | Masuk ke Tab *"Jadwal"* / *"Schedule"* pada aplikasi | • Jadwal buka-tutup toko (misal: 08:00 - 21:00)<br>• Toggles: *"Auto-Lock di luar jam operasional"*<br>• Status sinkronisasi hardware RTC DS3231 (sinkron lokal) |
| **SS-4** | **Incident Audit Log & History** | Masuk ke Tab *"Riwayat"* / *"History"* | • Daftar riwayat kronologis:<br>  - *DARURAT — Kebocoran Gas (Otomatis ditutup)*<br>  - *Auto-Lock Terjadwal (21:00)*<br>  - *Kendali Manual Operator*<br>• Tombol *"Ekspor CSV"* di pojok kanan atas |
| **SS-5** | **Real-Hardware QR Pairing & Safety Check** | Buka dialog *"Tambah Unit Baru"* / QR Scanner | • Reticle / target kamera pemindai QR kustom<br>• Validasi keamanan: Menampilkan status bahwa unit harus *"Online & Powered On"* sebelum bisa terhubung (mencegah pairing halu/fiktif) |

### 2. Hardware & Mechanical Setup Photos (Physical Device)
| No | Asset Name | Sudut Pengambilan (Camera Angle) | Elemen Kunci yang Harus Terlihat |
|:---|:---|:---|:---|
| **HW-1** | **Plug-On Custom 3D Casing on LPG Regulator** | Close-up 45° angle pada tabung gas LPG 3 kg | • Casing 3D print kokoh menjepit leher regulator standar SNI<br>• Servo motor TD8120MG (metal gear) terpasang di atas tuas pemutar regulator tanpa memotong selang (non-invasive)<br>• Mekanisme plug-on (bisa dilepas pasang manual dengan tangan) |
| **HW-2** | **Full IoT Controller Box & Sensors** | Top-down atau flat-lay view | • Mikrokontroler ESP32 DevKit V1<br>• Sensor MQ-6 terkalibrasi<br>• Modul RTC DS3231 dengan coin cell battery<br>• Active buzzer alarm 12V & jalur adaptor daya |

---

## Part 2: Slide-by-Slide Content (English — APICTA 2026 Format)

---

### Slide 01: Title Slide (Innovation Name)
- **Title**: **SIGAS**
- **Subtitle**: Smart IoT Gas Autonomous Safety & Multi-Unit Protection System for Culinary MSMEs
- **Tagline**: *"Non-Invasive, Edge-Autonomous Fire Prevention Protecting Micro-Kitchen Clusters"*
- **Event**: Road to APICTA 2026 / developerday.id
- **Category**: Tertiary / High School Innovation / IoT & Applied Tech
- **Product Demo Video**: `https://s.id/sigas-demo` *(Demo Shortlink per APICTA Guidelines)*
- **Team**: SMKN Team Indonesia
- **Presenter Notes**:  
  *"Good morning distinguished judges of APICTA. We are proud to present SIGAS, an end-to-end, non-invasive IoT gas safety solution that automatically cuts off leaking LPG cylinders at the physical valve level in less than 15 seconds, safeguarding grassroots culinary food stalls and culinary centers from catastrophic fire hazards."*

---

### Slide 02: Problem Statement
- **Header**: **Problem Statement**
- **Slide Content (Paragraph Format following Template)**:

In today's food industry, micro-culinary businesses (UMKM Kuliner) rely heavily on 3 kg LPG cylinders for 12 to 16 continuous hours daily in cramped kitchen kiosks. But unfortunately, safety protocols in traditional food centers are rarely adequate to prevent catastrophic gas leaks.

Gas leaks and fires pose severe threats to grassroots vendors. In our field interviews in Purwokerto Selatan, 100% of respondents experienced gas smells, loose seals, or damaged hoses—risking up to IDR 19M (~$1,200 USD) in asset loss per kiosk, excluding damage to neighboring stalls.

What's more concerning is that vendors routinely leave regulators clamped after closing hours. When stalls shut down for the night, operators turn off the stove knobs but leave regulators pressurized. If a micro-crack develops overnight, flammable gas silently accumulates inside the locked kiosk.

On the other hand, conventional gas and smoke detectors fail to address the core danger. They merely emit a high-pitched buzzing alarm to an empty room, leaving the gas flowing continuously until a single spark ignites an uncontrollable fire.

- **Presenter Notes**:  
  *"In our ground field research with local food stall owners in Purwokerto, 100% had experienced leaking seals or smelling gas. When night falls, kiosks are locked, but regulators remain pressurized. Once gas escapes near electrical sparks, a single kiosk blaze spreads within minutes across dense food court clusters. Conventional sensors only sound a buzzer to an empty kitchen; they do not physically shut off the gas."*

---

### Slide 03: Target User & Market
- **Header**: **Target User & Market**
- **Slide Content (Structured following Template)**:

1. Primary Beneficiaries (Micro Culinary Vendors)
● Segments: Street food vendors, warung makan, noodle kiosks, night market stalls.
● Needs: Affordable fire protection, zero pipe alteration, automatic valve cut-off during unattended night hours.

2. Paying Customers (Culinary Hubs & Canteen Managers)
● Segments: Food court managers, culinary center operators (sentra UMKM), cloud kitchen clusters, vocational school canteens.
● Needs: Centralized digital safety supervision across 10–50 rented stalls, compliance enforcement, and fire liability prevention.

3. Geographic Focus
● Primary: Indonesia (over 4.5 million culinary MSMEs relying on subsidized 3 kg LPG cylinders).
● Expansion Potential: Southeast Asia (similar dense street-food culture and identical gas cylinder safety challenges).

4. Demographics
● Age: 20–55 years old
● Profile: Food stall owners, cook assistants, and commercial food court administrators managing shared utility spaces.

- **Presenter Notes**:  
  *"Our B2B model targets culinary center operators and cooperatives rather than individual struggling vendors alone. A single food court manager manages 20 to 50 stalls; protecting the entire cluster mitigates their commercial liability, making the purchasing decision swift and economically justifiable."*

---

### Slide 04: Proposed Solution
- **Header**: **Proposed Solution**
- **Slide Content (Paragraph & Goals following Template)**:

To address the severe fire hazards and unattended gas leaks in culinary MSMEs, our proposed solution is to develop SIGAS (Smart IoT Gas Autonomous Safety)—a non-invasive, edge-autonomous robotic cut-off actuator paired with a centralized multi-unit mobile monitoring application that physically shuts off LPG regulators before fires can ignite, without requiring gas pipe modifications or technical expertise.

End goal, empower vendors and food center managers to:
● Prevent off-hours kitchen fire catastrophes through automated daily regulator cut-offs.
● Achieve immediate mechanical shut-off within 15 seconds of gas detection, even during power or internet outages.
● Centrally monitor multi-kiosk gas safety and operational compliance in real time through an intuitive mobile dashboard.

- **Presenter Notes**:  
  *"SIGAS bridges the gap between expensive $800 industrial solenoid systems that require cutting gas pipes, and cheap standalone alarms that can't take action. By clamping non-invasively onto standard certified regulators, we preserve the original gas system while granting it robotic automated shutoff and cloud monitoring."*

---

### Slide 05: Key Features & Tech Stack
- **Header**: **Key Features & Tech Stack**
- **Slide Content (Two-Column Layout following Template)**:

*(Left Column — Key Features)*:
● **Non-Invasive Mechanical Valve Cut-Off**  
High-torque robotic servo rotates standard LPG regulator levers to 0° within 15 seconds without cutting hoses or altering gas pipes.

● **Edge-Autonomous Decision Engine**  
ESP32 firmware processes moving-average filtered gas readings and executes emergency cut-offs locally, independent of internet or cloud uptime.

● **Offline RTC Shift Scheduling**  
DS3231 hardware real-time clock automatically locks regulators during closing hours directly from local non-volatile flash memory (NVS).

● **Multi-Unit Cluster Telemetry**  
Centralized Android dashboard displays real-time 270° radial gas metrics, environmental data, and chronological incident audit logs.

*(Right Column — Tech Stack Breakdown)*:
**Frontend (Mobile App)**
● Flutter 3 & Dart
● Provider (State Management)
● Custom 270° Radial Painter & QR Camera Scanner

**Backend & Cloud**
● Firebase Realtime Database
● Firebase Cloud Messaging (FCM Push Alerts)

**IoT Hardware & Actuation**
● ESP32 DevKit V1 (240MHz Dual-Core)
● Calibrated MQ-6 LPG Sensor + Moving Average Filter
● TD8120MG 20 kg·cm Metal-Gear Servo & DS3231 RTC Module

- **Presenter Notes**:  
  *"Our architecture is built on an offline-first paradigm. All safety-critical interlocks—threshold comparison, moving average filtration, and time schedules—run inside the ESP32 firmware. Cloud connectivity is used for telemetry, multi-unit monitoring, and notifications, ensuring safety is never compromised if the internet disconnects."*

---

### Slide 06: Screenshots or Product Demo
- **Header**: **Screenshots or Product Demo**
- **Slide Content (Card Paragraph on Left + Visuals on Right following Template)**:

**SIGAS Smart Kitchen Safety**  
*(Left Content Card — Paragraph Format)*:  
This integrated IoT ecosystem is designed to help micro-culinary vendors and food center managers protect their physical assets and lives with ease. It combines a non-invasive robotic servo actuator that clamps onto existing LPG regulators with a sleek mobile dashboard featuring 270° radial gas monitoring, automated operational shift scheduling, and confirmed remote valve override controls. Whether you are a solo warung owner or managing a bustling 30-stall food court, SIGAS empowers you to maintain complete kitchen fire safety—without requiring any plumbing modifications or technical expertise.

*(Right Visual Space — Phone Screenshots & Hardware Photo)*:  
• SS-1: Normal Kitchen State (35 PPM, Green Radial Gauge, Status Normal)  
• SS-2: Emergency Cutoff State (1,479 PPM, Red Warning Banner, Valve Auto-Closed)  
• HW-1: 3D-Printed Servo Mount clamped securely over 3kg LPG cylinder regulator  
• Shortlink to Video Walkthrough: **`https://s.id/sigas-demo`**

- **Presenter Notes**:  
  *"Here you see the actual working prototype. The mobile app offers an intuitive experience for non-technical stall operators. On the left is our live dashboard showing normal gas levels at 35 PPM; on the right is the instant cut-off screen triggered within seconds of an LPG spike, accompanied by real hardware servo rotation."*

---

### Slide 07: Competitive Advantage
- **Header**: **Competitive Advantage**
- **Slide Content (Numbered Sentences following Template)**:

1. **Non-Invasive Plug-On Design,** Clamps directly onto standard LPG regulators without cutting gas hoses, preserving safety certifications with instant manual hand release.
2. **Edge-Autonomous Safety,** Built-in ESP32 and RTC clock execute physical shut-offs in under 15 seconds—even during complete power or internet blackouts.
3. **Multi-Unit Cluster Supervision,** Food court managers can monitor and protect 10–50 kitchen stalls simultaneously from a single centralized mobile dashboard.
4. **Affordable Protection,** Delivers automated robotic valve cut-off at IDR 850K (~$55 USD)—less than one-tenth the cost of expensive industrial systems.

- **Presenter Notes**:  
  *"Compared to standalone alarm sensors that merely beep while the stove burns, or industrial solenoid systems costing hundreds of dollars and voiding safety warranties by cutting gas pipes, SIGAS is non-invasive, preserves existing certified regulators, works offline, and costs less than 10% of an industrial rig."*

---

### Slide 08: Current Status & Development Plan
- **Header**: **Current Status & Development Plan**
- **Slide Content (Two-Column format following Template)**:

*(Left Column — Current Status)*:
**Current Status (TRL 6 Prototype)**
● **Working Prototype:** ESP32, MQ-6 sensor, and 20kg servo mounted on 3D plug-on casing.
● **Smart Firmware:** 10Hz moving average filter, RTC scheduling, and NVS flash memory.
● **Mobile App:** Flutter 3 dashboard with real-time Firebase syncing and QR pairing.
● **Field Validated:** Surveyed and verified with 3 culinary MSMEs in Purwokerto.

*(Right Column — Development Plan & Deliverables)*:
**Testing & Pilot Plan (4–8 Weeks)**
● 500-cycle mechanical endurance test on brass regulator levers
● Deploy 5 pilot units across vocational school canteens
● Transition 3D casing to flame-retardant injection-molded ABS/PC

**Deliverables:**
● Mechanical endurance & torque calibration logs
● Beta feedback summary from canteen vendors
● Safety audit & certification checklist

- **Presenter Notes**:  
  *"SIGAS currently stands at Technology Readiness Level 6. The complete hardware-firmware-mobile loop is verified and functional. Our next phase focuses on rigorous cyclic endurance tests and deploying pilot units in partner canteens."*

---

### Slide 09: Business Model
- **Header**: **Business Model**
- **Slide Content (Two-Column format following Template)**:

Revenue Streams
● Hardware Direct Unit Sales:
  Direct B2B sales of SIGAS kits (MSRP IDR 850,000 / ~$55 USD; direct BOM IDR 549,780; healthy 35.3% contribution margin).
● Safety-as-a-Service (SaaS Subscription):
  IDR 25,000/stall/month for multi-unit food court management dashboard, SMS emergency alerts, and quarterly calibration.
● Replacement Accessories & Adapters:
  Modular 3D mounts tailored for various regional commercial regulator geometries.

Distribution Channels
● Direct outreach to culinary centers, food courts, and market cooperatives (Koperasi Pedagang).
● Partnership programs with municipal vocational education & MSME agencies (Dinas Koperasi & UMKM).
● Online B2B platforms and authorized LPG equipment distributors.

- **Presenter Notes**:  
  *"Our unit economics are exceptionally lean. At an MSRP of $55, our contribution margin is over 35%, and equipment tooling costs break even after selling just two devices. For culinary cluster operators, spending $55 to insure an $800 stall asset is an unbeatable investment."*

---

### Slide 10: Impact Plan
- **Header**: **Impact Plan**
- **Slide Content (Subtitle, Goal Paragraph, and Target Impact following Template)**:

Improve Culinary MSME Fire Safety & Asset Resilience

Goal: Protect vulnerable food micro-entrepreneurs from catastrophic fire disasters by automating mechanical regulator cut-offs and establishing centralized safety monitoring.

Target Impact:
● 0% unattended off-hours kitchen fires across deployed food court clusters
● 100% mechanical shut-off reliability within 15 seconds during gas leak incidents
● Protect over IDR 12.5M (~$800 USD) in vulnerable vendor assets per protected stall
● Prevent devastating fire contagion across dense commercial market clusters

- **Presenter Notes**:  
  *"Beyond technology, SIGAS delivers concrete social impact. We protect underprivileged micro-entrepreneurs whose entire life savings are tied to their cooking carts. Furthermore, SIGAS embodies the peak potential of vocational high school students building market-ready, deep-tech solutions."*

---

### Slide 11: Roadmap & Future Direction
- **Header**: **Roadmap & Future Direction**
- **Subtitle**: *Here’s our deployment and scalability roadmap for culinary MSME protection*
- **Slide Content (Paragraph per Timeline following Template)**:

**0–6 Months (Pilot & Validation)**  
Goal: Validate 500-cycle valve wear test, deploy 10 pilot units in Purwokerto canteens, and file national safety patents.

**6–12 Months (Cluster Rollout)**  
Goal: Launch B2B web management portal, partner with local MSME agencies, and produce flame-retardant injection-molded casings.

**12–18 Months (B2B Scaling)**  
Goal: Scale user base through B2B institutional deals with municipal food courts and integrate NB-IoT for off-grid stalls.

**18–24 Months (Regional Trust)**  
Goal: Build trust across 5 major culinary metro hubs in Java, grow recurring SaaS revenue, and create a certified safety ecosystem.

**2+ Years (ASEAN Expansion)**  
Goal: Adapt modular mounts for Vietnam, Thailand, and Philippines, becoming the leading culinary IoT safety platform in Southeast Asia.

- **Presenter Notes**:  
  *"Our roadmap starts with local validation in Central Java, transitions to industrial injection molding within 12 months, and expands into regional Southeast Asian markets where millions of street vendors face identical fire hazards."*

---

### Slide 12: Team Profile & Contact
- **Header**: **Team Profile & Contact Information**
- **Team Composition**:
  - **Team Leader & Embedded IoT Engineer**:
    - Focus: ESP32 Firmware architecture, NVS scheduling, sensor filtration algorithms & circuit design.
    - Contact: `[Leader Name]` | Phone: `[+62 8XX-XXXX-XXXX]` | Email: `[leader@email.com]`
  - **Mobile Software Developer**:
    - Focus: Flutter mobile application, Firebase Realtime Database integration, UI/UX interaction design.
    - Contact: `[Developer Name]` | Phone: `[+62 8XX-XXXX-XXXX]` | Email: `[dev@email.com]`
  - **Mechanical & Product Designer**:
    - Focus: 3D CAD modeling, non-invasive regulator mount engineering, user survey & economic analysis.
    - Contact: `[Designer Name]` | Phone: `[+62 8XX-XXXX-XXXX]` | Email: `[design@email.com]`
  - **Faculty / Mentoring Advisor**:
    - Supervising Teacher / Mentor — Vocational High School (SMK)
- **Institution**: Vocational High School (SMK) — Central Java, Indonesia
- **Official Inquiries**: `project.sigas@gmail.com` | GitHub: `github.com/Hanif-127/sigas-iot`
- **Presenter Notes**:  
  *"Our multidisciplinary team combines embedded systems engineering, cross-platform mobile development, and precision mechanical design. We are eager to bring Indonesian grassroots innovation to the international APICTA stage."*

---

### Slide 13: References
- **Header**: **References & Technical Literature**
- **Safety Standards & Regulatory Guidelines**:
  - Kementerian Energi dan Sumber Daya Mineral Republik Indonesia (2020) *‘Hindari Kecelakaan Saat Memasak, Jangan Lupa Periksa Selang dan Regulator LPG’*, Ditjen Migas ESDM.
  - OSHA (Occupational Safety and Health Administration) (2021) *‘Liquefied Petroleum Gas (L.P.G.)’*, Chemical Database, US Department of Labor.
  - NIOSH (National Institute for Occupational Safety and Health) (2019) *‘L.P.G.’*, NIOSH Pocket Guide to Chemical Hazards.
- **Academic Research & Prior IoT Studies**:
  - Amran, A.C., Khairuhisham, K.H.S., Basar, M.F. et al. (2025) *‘A Smart IoT Framework for Continuous Monitoring and Proactive Prevention of LPG Gas Leaks in Domestic Environments’*, IEEE Xplore. DOI: 10.1109/icsgrc65918.2025.11159687.
  - Mahesh, N., Pradeep, N., Srinithi, K. et al. (2025) *‘Smart Gas Leakage Detector with Auto Cut-Off Regulator using IoT’*, IEEE ICSCPS. DOI: 10.1109/icscds65426.2025.11166850.
  - Shaputra, A., Andriani, T., Jaya, A. et al. (2023) *‘Rancang bangun alat pendeteksi kebocoran gas LPG berbasis Internet of Things (IoT) dengan penutup katup otomatis menggunakan motor servo’*, ALTRON, 2(2).
  - Valencia, V., Purnama, L.P., Tjong, C. et al. (2022) *‘Rancang bangun alat pendeteksi kebocoran gas LPG berbasis Internet of Things dengan katup regulator otomatis’*, Techne, 21(2).
- **Presenter Notes**:  
  *"Thank you very much. All technical designs, thresholds, and sensor methodologies are grounded in international safety literature and peer-reviewed IoT publications. We are now open for questions and feedback."*
