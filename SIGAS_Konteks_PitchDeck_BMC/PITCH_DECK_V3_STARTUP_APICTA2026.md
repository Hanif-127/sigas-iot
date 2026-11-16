# SIGAS (Sistem Integrasi Gas Aman) — Pitch Deck Presentation Guide
**Competition**: APICTA 2026 Selection  
**Track**: Tertiary / School Project / IoT & Digital Innovation  
**Standard**: 17 Slides | Clean, Punchy English | Real Hardware V3.0  
**Generated Presentation**: [`SIGAS_PitchDeck_APICTA2026_V3_Startup.pptx`](./SIGAS_PitchDeck_APICTA2026_V3_Startup.pptx)  

---

## 1. Core Visual Hero
Semua slide utama (Slide 1, 5, 6, 7, 10, 11) menggunakan render 3D resmi perangkat keras V3.0:  
👉 **`01_SIGAS_Exploded_Assembly_V3.png`** (Exploded view lengkap menampilkan boks bertingkat hex-sejajar, katup solenoid kuningan 2W-025-08 inline, PCB ESP32, layar OLED 0.96", buzzer piezo, nepel selang gas SNI, dan braket universal).

Semua proporsi gambar (aspect ratio $1,40:1$) telah disetel presisi agar **tidak gepeng, tidak lonjong, dan tidak berantakan**.

---

## 2. Slide-by-Slide Content (Bahasa Ringkas, Bersih, Sesuai Versi Asli)

### Slide 01: Title Slide
* **Visual**: `01_SIGAS_Exploded_Assembly_V3.png` (di sisi kiri) + Mobile App Trio (`image4.png`, `image5.png`).
* **Header**: NextGen Team · SMK Telkom Purwokerto
* **Title**: **SIGAS**
* **Subtitle**: **SMART INTEGRATED GAS SECURITY**
* **Subtext**: *Autonomous LPG leak protection and valve cut-off for culinary micro-enterprises*
* **Presenter Notes**:
  > *"SIGAS: Smart Integrated Gas Security. Autonomous LPG Leak Mitigation & Multi-Unit IoT Valve Control for Culinary Micro-Enterprises. Presented by NextGen Team for APICTA Awards 2026, Jakarta."*

---

### Slide 02: The Problem (Field Grounding)
* **Title**: **Every food stall runs on a 3 kg LPG cylinder**
* **Subtitle**: *And most vendors have already faced a leak*
* **Key Numbers**:
  * **12–16 hours**: of LPG use every day in cramped kiosks
  * **100%**: of vendors we interviewed had gas smells, loose seals or damaged hoses
  * **IDR 19M**: potential loss per kiosk from a single fire
* **Presenter Notes**:
  > *"In today's food industry, micro-culinary businesses (UMKM Kuliner) rely heavily on 3 kg LPG cylinders for 12 to 16 continuous hours daily in cramped kitchen kiosks. In our field interviews in Purwokerto Selatan, 100% of respondents experienced gas smells, loose seals, or damaged hoses, risking up to IDR 19M in asset loss per kiosk."*

---

### Slide 03: The Danger Starts After Closing
* **Title**: **The danger starts after closing**
* **01 Regulators stay on overnight**: Stoves are off, but the regulator stays pressurized in a locked kiosk.
* **02 Detectors only beep**: Conventional alarms buzz to an empty room while gas keeps flowing.
* **Bottom Hook**: *One spark is enough to start an uncontrollable fire.*
* **Presenter Notes**:
  > *"Vendors routinely leave regulators clamped after closing hours. If a micro-crack develops overnight, flammable gas silently accumulates inside the locked kiosk. Conventional detectors only emit a high-pitched alarm to an empty room without stopping the gas flow."*

---

### Slide 04: Who We Protect (Target Users)
* **Title**: **Who we protect**
* **Subtitle**: *From a single warung to a 50-stall food court*
* **Segments**:
  * **Culinary MSMEs**: Street food vendors, warung, noodle kiosks, night markets
  * **Food courts & culinary centers**: Managers supervising 10–50 rented stalls
* **Stats**:
  * **4.5M+**: culinary MSMEs in Indonesia use subsidized 3 kg LPG
  * **20–55**: years old: stall owners, cooks and food court admins
  * **SEA**: next: same street-food culture and cylinder risks

---

### Slide 05: Proudly Presenting SIGAS
* **Visual**: `01_SIGAS_Exploded_Assembly_V3.png` di tengah, diapit dua layar aplikasi mobile.
* **Badge**: PROUDLY PRESENTING
* **Title**: **SIGAS** | **SMART INTEGRATED GAS SECURITY**
* **Tagline**: *Protect culinary kiosks from LPG fires while keeping owners in control.*

---

### Slide 06: SIGAS Turns The Gas Off By Itself
* **Visual**: `01_SIGAS_Exploded_Assembly_V3.png` di sebelah kiri layar ponsel.
* **Title**: **SIGAS turns the gas off by itself**
* **Subtitle**: *Automatic shut-off for LPG lines, connected to one app*
* **3 Steps**:
  * **01 Detects LPG leaks**: MQ-6 sensor checks the air 10 times a second.
  * **02 Shuts the valve in under 1 s**: A solenoid valve cuts off the gas instantly, no pipe cutting.
  * **03 Works offline, seen from one app**: Monitor and control many kiosks from a phone.

---

### Slide 07: How SIGAS Works (4-Step Flow)
* **Visual**: Hero render `01_SIGAS_Exploded_Assembly_V3.png` tepat di tengah diagram 4 langkah.
* **Title**: **How SIGAS works**
* **Subtitle**: *Four steps, from leak to locked valve*
* **Badge**: *Plug-and-play: inline on standard LPG hoses, no pipe cutting*
* **The 4 Steps**:
  * **1  Detect**: MQ-6 sensor reads the air 10 times a second
  * **2  Alert**: 12V buzzer on site and a push alert on the phone
  * **3  Cut off**: Solenoid valve cuts the gas flow to OFF in under 1 s
  * **4  Monitor**: Owners see every kiosk and control valves remotely

---

### Slide 08: One App for Every Kiosk
* **Title**: **One app for every kiosk**
* **Subtitle**: *Live gas level, alerts and remote valve control*
* **States**:
  * **Normal**: Gas level safe
  * **Early warning**: Leak starting
  * **Auto cut-off**: Valve closed automatically

---

### Slide 09: More Than An Alarm (Comparison)
* **Title**: **More than an alarm**
* **Subtitle**: *SIGAS stops the gas, not just warns about it*
* **Features Matrix**:
  * Detects LPG leak: Gas detector ✅ | SIGAS ✅
  * Local alarm: Gas detector ✅ | SIGAS ✅
  * Physically shuts off gas: Gas detector ❌ | SIGAS ✅
  * Auto-lock after closing: Gas detector ❌ | SIGAS ✅
  * Works without internet: Gas detector ✅ | SIGAS ✅
  * Monitor many kiosks: Gas detector ❌ | SIGAS ✅
* **Price & Value**:
  * **Price per kit**: **IDR 499K** (~$32 USD, under one-tenth the cost of industrial systems)
  * *Plug-and-play fits standard LPG hoses, no pipe cutting*

---

### Slide 10: Built on Proven Technology (Tech Stack)
* **Visual**: `01_SIGAS_Exploded_Assembly_V3.png` di sisi kiri.
* **Title**: **Built on proven technology**
* **HARDWARE**:
  * ESP32 DevKit V1 (dual-core, Wi-Fi/BLE)
  * MQ-6 LPG sensor (10 Hz, filtered)
  * Solenoid valve (brass 1/4", instant cut-off)
  * DS3231 RTC (schedule, battery backup)
  * 12V buzzer (on-site alarm)
* **SOFTWARE**:
  * Flutter 3 app (smooth 60 fps Android)
  * Firebase (real-time data + push alerts)
  * NVS storage (schedules kept offline)
  * QR pairing (verified devices only)
  * State machine (separate emergency interlock)

---

### Slide 11: Working Prototype at TRL 6/7
* **Visual**: Prototype hardware unit (`01_SIGAS_Exploded_Assembly_V3.png`) di bawah TRL bar.
* **Title**: **Working prototype at TRL 6**
* **Subtitle**: *Built, tested and validated with real vendors*
* **Progress**:
  * **Working prototype**: ESP32, MQ-6 and solenoid valve in a custom casing
  * **Smart firmware**: 10 Hz filtering, RTC schedule and offline memory
  * **Mobile app**: Flutter with Firebase sync and QR pairing
  * **Field validated**: Tested with 3 culinary MSMEs in Purwokerto

---

### Slide 12: Next 4–8 Weeks: Test, Pilot, Harden
* **Visual**: Gambar braket universal (`05_SIGAS_Universal_FloorWall_Bracket.png`), satellite pod MQ-6 (`06_SIGAS_Satellite_MQ6_Pod_DualMount.png`), dan boks katup V3.
* **Title**: **Next 4-8 weeks: test, pilot, harden**
* **Subtitle**: *Each step turns the prototype into a product vendors can trust*
* **3 Milestones**:
  * **Endurance test**: on brass solenoid valve $\rightarrow$ **10,000** open/close cycles
  * **Pilot deployment**: in vocational school canteens $\rightarrow$ **5** pilot units
  * **Production casing**: flame-retardant, injection-molded $\rightarrow$ **ABS/PC** casing material

---

### Slide 13: Business Model & Unit Economics
* **Title**: **Business model**
* **Subtitle**: *One-time hardware plus recurring safety service*
* **Hardware Kit**: **IDR 499K** per kit, one-time
  * Solenoid valve + LPG sensor
  * Offline auto cut-off
  * RTC auto-lock schedule
  * Mobile app access
* **RECURRING**: Safety-as-a-Service (**IDR 25K** per stall / month)
  * Multi-kiosk dashboard, SMS emergency alerts, Quarterly calibration
  * Built for 10–50 stall food courts
  * *+ Add-ons: modular mounts & cooperative micro-installments*
* **Unit Economics per kit**:
  * **44.9%** contribution margin
  * ■ BOM IDR 275K | ■ Margin IDR 224K
* **Sold Through**: Food courts & cooperatives, Dinas Koperasi & UMKM, B2B platforms & LPG distributors

---

### Slide 14: Impact We Target
* **Title**: **IMPACT WE TARGET**
* **Subtitle**: *Safer kitchens for the people who feed the city*
* **Metrics**:
  * **0%**: unattended off-hours kitchen fires in deployed clusters
  * **< 1 s**: automatic shut-off, no human needed
  * **IDR 19M**: of cooking assets protected per stall

---

### Slide 15: Roadmap
* **Title**: **Roadmap**
* **1 (0–6 months)**: Validate & pilot (10,000-cycle tests, 10 pilots, safety patent)
* **2 (6–12 months)**: B2B portal (Web portal, ABS/PC casing, MSME partners)
* **3 (12–18 months)**: Scale to food courts (Municipal deals, NB-IoT for off-grid stalls)
* **4 (18–24 months)**: 5 hubs in Java (Recurring SaaS, certified safety ecosystem)
* **5 (2+ years)**: Southeast Asia (Vietnam, Thailand and the Philippines)

---

### Slide 16: Meet the Team
* **Title**: **Meet the team**
* **Subtitle**: *NextGen Team · SMK Telkom Purwokerto*
* **Members**:
  * **Fabian Arkananta F** (Team member)
  * **Hanif Rizki Ardianto** (Team member)
  * **Arieva Ramdhan C F** (Team member)
  * **Yogi Sasongko** (Mentor)

---

### Slide 17: References
* **Title**: **References**
* Referensi standar resmi: IEEE Xplore (Amran et al. 2025, Mahesh et al. 2025), Ditjen Migas Kementerian ESDM, NIOSH, OSHA, dan SNI 7369:2012.
