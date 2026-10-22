/**
 * SIGAS QR Sticker Generator - Client-Side Script
 * Generates pairing QR codes & high-contrast printable labels for IoT Hardware.
 */

document.addEventListener('DOMContentLoaded', () => {
  // DOM Elements - Inputs
  const inputDeviceId = document.getElementById('input-device-id');
  const inputPin = document.getElementById('input-pin');
  const btnRandPin = document.getElementById('btn-rand-pin');
  const inputUnitName = document.getElementById('input-unit-name');
  const inputTankType = document.getElementById('input-tank-type');
  const inputLocation = document.getElementById('input-location');
  const selectQrFormat = document.getElementById('select-qr-format');
  const qrPayloadPreview = document.getElementById('qr-payload-preview');
  const selectTheme = document.getElementById('select-theme');
  const selectSize = document.getElementById('select-size');
  const checkShowAp = document.getElementById('check-show-ap');
  const checkShowInstructions = document.getElementById('check-show-instructions');

  // DOM Elements - Preview Sticker
  const stickerCard = document.getElementById('sticker-card');
  const viewDeviceId = document.getElementById('view-device-id');
  const viewPin = document.getElementById('view-pin');
  const viewUnitName = document.getElementById('view-unit-name');
  const viewTankType = document.getElementById('view-tank-type');
  const viewApInfo = document.getElementById('view-ap-info');
  const viewFooterInfo = document.getElementById('view-footer-info');
  const qrcodeContainer = document.getElementById('qrcode-canvas');

  // DOM Elements - Actions
  const btnPrint = document.getElementById('btn-print');
  const btnDownloadPng = document.getElementById('btn-download-png');
  const btnQuickSample = document.getElementById('btn-quick-sample');
  const printSheetTarget = document.getElementById('print-sheet-target');

  // Tabs & Batch Mode
  const tabButtons = document.querySelectorAll('.tab-btn');
  const tabPanes = document.querySelectorAll('.tab-pane');
  const singleWrapper = document.getElementById('single-sticker-wrapper');
  const batchWrapper = document.getElementById('batch-sheet-wrapper');
  const a4SheetContent = document.getElementById('a4-sheet-content');
  const btnGenerateBatch = document.getElementById('btn-generate-batch');
  const previewBadgeStatus = document.getElementById('preview-badge-status');

  let currentTab = 'single';
  let qrCodeInstance = null;

  /**
   * Format payload to be encoded into QR Code
   */
  function getQrPayload(deviceId, pin) {
    const format = selectQrFormat.value;
    const cleanId = deviceId.trim().toUpperCase();
    const cleanPin = pin.trim();

    if (format === 'json') {
      return JSON.stringify({ device_id: cleanId, pin: cleanPin });
    } else if (format === 'delimited') {
      return `SIGAS:${cleanId}:${cleanPin}`;
    } else {
      return cleanId;
    }
  }

  /**
   * Update Single Sticker Live View
   */
  function updateSinglePreview() {
    const deviceId = inputDeviceId.value.trim().toUpperCase() || 'U-01';
    const pin = inputPin.value.trim() || '123456';
    const unitName = inputUnitName.value.trim() || 'Unit Sensor Gas';
    const tankType = inputTankType.value;
    const location = inputLocation.value.trim();

    // Text bindings
    viewDeviceId.textContent = deviceId;
    viewPin.textContent = pin;
    viewUnitName.textContent = location ? `${unitName} (${location})` : unitName;
    viewTankType.textContent = tankType;

    // Visibility toggles
    viewApInfo.style.display = checkShowAp.checked ? 'flex' : 'none';
    viewFooterInfo.style.display = checkShowInstructions.checked ? 'flex' : 'none';

    // Theme & Size class binding
    stickerCard.className = `sticker ${selectTheme.value} ${selectSize.value}`;

    // Payload code display
    const payload = getQrPayload(deviceId, pin);
    qrPayloadPreview.textContent = payload;

    // Render QR Code (120x120px)
    qrcodeContainer.innerHTML = '';
    qrCodeInstance = new QRCode(qrcodeContainer, {
      text: payload,
      width: 110,
      height: 110,
      colorDark: '#000000',
      colorLight: '#FFFFFF',
      correctLevel: QRCode.CorrectLevel.M
    });
  }

  /**
   * Acak 6 Digit PIN
   */
  btnRandPin.addEventListener('click', () => {
    const randomPin = Math.floor(100000 + Math.random() * 900000).toString();
    inputPin.value = randomPin;
    updateSinglePreview();
  });

  /**
   * Reset default values
   */
  btnQuickSample.addEventListener('click', () => {
    inputDeviceId.value = 'U-01';
    inputPin.value = '123456';
    inputUnitName.value = 'Kompor Wok Dapur #1';
    inputTankType.value = 'Bright Gas 5.5 Kg';
    inputLocation.value = 'Kitchen Area 01';
    selectQrFormat.value = 'json';
    selectTheme.value = 'theme-industrial';
    selectSize.value = 'size-square';
    checkShowAp.checked = true;
    checkShowInstructions.checked = true;
    updateSinglePreview();
  });

  // Attach live event listeners
  [
    inputDeviceId,
    inputPin,
    inputUnitName,
    inputTankType,
    inputLocation,
    selectQrFormat,
    selectTheme,
    selectSize,
    checkShowAp,
    checkShowInstructions
  ].forEach(element => {
    element.addEventListener('input', updateSinglePreview);
    element.addEventListener('change', updateSinglePreview);
  });

  /**
   * Tab Switching: Single vs Batch
   */
  tabButtons.forEach(btn => {
    btn.addEventListener('click', () => {
      tabButtons.forEach(b => b.classList.remove('active'));
      tabPanes.forEach(p => p.classList.remove('active'));

      btn.classList.add('active');
      const targetTab = btn.getAttribute('data-tab');
      currentTab = targetTab;
      document.getElementById(`panel-${targetTab}`).classList.add('active');

      if (targetTab === 'single') {
        singleWrapper.style.display = 'flex';
        batchWrapper.style.display = 'none';
        previewBadgeStatus.textContent = 'Ukuran Skala Nyata';
        updateSinglePreview();
      } else {
        singleWrapper.style.display = 'none';
        batchWrapper.style.display = 'block';
        previewBadgeStatus.textContent = 'Lembaran Kertas A4 (Grid)';
        generateBatchStickers();
      }
    });
  });

  /**
   * Batch Sticker Generator
   */
  function generateBatchStickers() {
    const prefix = document.getElementById('batch-prefix').value.trim() || 'U-';
    const startNum = parseInt(document.getElementById('batch-start').value, 10) || 1;
    const count = parseInt(document.getElementById('batch-count').value, 10) || 6;
    const pinMode = document.getElementById('batch-pin-mode').value;
    const defaultPin = document.getElementById('batch-default-pin').value.trim() || '123456';

    a4SheetContent.innerHTML = '';

    for (let i = 0; i < count; i++) {
      const num = startNum + i;
      const formattedNum = num < 10 ? `0${num}` : `${num}`;
      const deviceId = `${prefix}${formattedNum}`;
      const pin = pinMode === 'random' 
        ? Math.floor(100000 + Math.random() * 900000).toString() 
        : defaultPin;

      const card = document.createElement('div');
      card.className = `sticker ${selectTheme.value} size-badge`;

      const qrContainerId = `batch-qr-${i}`;
      const payload = getQrPayload(deviceId, pin);

      card.innerHTML = `
        <div class="stk-header">
          <div class="stk-brand">
            <img src="sigas_logo.png" alt="SIGAS" class="stk-logo">
            <div class="stk-brand-meta">
              <div class="stk-app-name">SIGAS <span>IoT</span></div>
              <div class="stk-app-tag">GAS CUT-OFF SYSTEM</div>
            </div>
          </div>
          <div class="stk-badge-safety"><span class="stk-dot"></span> SECURE</div>
        </div>
        <div class="stk-body">
          <div class="stk-qr-container">
            <div id="${qrContainerId}" class="stk-qrcode"></div>
            <div class="stk-qr-footer-hint">SCAN VIA SIGAS APP</div>
          </div>
          <div class="stk-credentials">
            <div class="stk-field-id">
              <span class="stk-field-label">DEVICE ID</span>
              <div class="stk-field-val stk-id-val">${deviceId}</div>
            </div>
            <div class="stk-field-pin">
              <span class="stk-field-label">PAIRING PIN</span>
              <div class="stk-field-val stk-pin-val">${pin}</div>
            </div>
            <div class="stk-meta-row">
              <div class="stk-meta-item"><span class="stk-meta-k">TIPE:</span><span class="stk-meta-v">${inputTankType.value}</span></div>
            </div>
          </div>
        </div>
        <div class="stk-ap-info">
          <span>AP: <strong>SIGAS-Setup</strong> | Sandi: <strong>sigas123</strong> (Tahan Tombol 10s)</span>
        </div>
      `;

      a4SheetContent.appendChild(card);

      // Render QR in batch
      setTimeout(() => {
        new QRCode(document.getElementById(qrContainerId), {
          text: payload,
          width: 95,
          height: 95,
          colorDark: '#000000',
          colorLight: '#FFFFFF',
          correctLevel: QRCode.CorrectLevel.M
        });
      }, 20);
    }
  }

  btnGenerateBatch.addEventListener('click', generateBatchStickers);

  /**
   * Print Handler
   */
  btnPrint.addEventListener('click', () => {
    printSheetTarget.innerHTML = '';

    if (currentTab === 'single') {
      const clone = stickerCard.cloneNode(true);
      printSheetTarget.appendChild(clone);
    } else {
      const clone = a4SheetContent.cloneNode(true);
      printSheetTarget.appendChild(clone);
    }

    window.print();
  });

  /**
   * Download PNG (High Resolution)
   */
  btnDownloadPng.addEventListener('click', () => {
    if (typeof html2canvas === 'undefined') {
      alert('Library html2canvas belum dimuat.');
      return;
    }

    const targetElement = currentTab === 'single' ? stickerCard : a4SheetContent;
    const deviceId = inputDeviceId.value.trim().toUpperCase() || 'U-01';

    btnDownloadPng.disabled = true;
    btnDownloadPng.innerHTML = `Generating PNG...`;

    html2canvas(targetElement, {
      scale: 3, // 3x resolution for super crisp 300dpi printing
      useCORS: true,
      backgroundColor: null
    }).then(canvas => {
      const link = document.createElement('a');
      link.download = currentTab === 'single' 
        ? `SIGAS_STICKER_${deviceId}.png` 
        : `SIGAS_STICKERS_BATCH_A4.png`;
      link.href = canvas.toDataURL('image/png');
      link.click();

      btnDownloadPng.disabled = false;
      btnDownloadPng.innerHTML = `
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3"/></svg>
        Download PNG
      `;
    }).catch(err => {
      console.error(err);
      alert('Gagal membuat gambar PNG.');
      btnDownloadPng.disabled = false;
      btnDownloadPng.innerHTML = `Download PNG`;
    });
  });

  // Initialize view
  updateSinglePreview();
});
