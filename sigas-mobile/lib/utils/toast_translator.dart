import '../services/language_service.dart';

/// Penerjemah seluruh banner notifikasi (ToastMessage) dari SigasService ke Bahasa Inggris.
class ToastTranslator {
  static String translateTitle(String title, LanguageService lang) {
    if (!lang.isEnglish) return title;

    if (title.startsWith('Timer Masak Dimulai (')) {
      final inner = title
          .substring('Timer Masak Dimulai ('.length)
          .replaceAll(RegExp(r'\)$'), '');
      final translatedDuration = inner
          .replaceAll(' menit', ' min')
          .replaceAll(' mnt', 'm')
          .replaceAll(' dtk', 's')
          .replaceAll(' detik', ' sec');
      return 'Cooking Timer Started ($translatedDuration)';
    }

    switch (title) {
      case 'Perangkat Terhubung! 🎉':
        return 'Device Connected! 🎉';
      case 'Perangkat Terhubung':
        return 'Device Connected';
      case 'Perangkat Diperbarui':
        return 'Device Updated';
      case 'Perangkat Dihapus':
        return 'Device Removed';
      case 'DARURAT — Proteksi Gas Aktif!':
        return 'EMERGENCY — Gas Protection Active!';
      case 'Waspada Rembesan / Suhu Tinggi':
        return 'Caution: Gas Leak / High Temp';
      case 'Katup Gas Ditutup':
        return 'Gas Valve Closed';
      case 'Katup Gas Dibuka':
        return 'Gas Valve Opened';
      case 'Aksi Ditolak: Interlock Keamanan!':
        return 'Action Rejected: Safety Interlock!';
      case 'Buzzer Dibisukan':
        return 'Buzzer Muted';
      case 'Sistem Direset Normal':
        return 'System Reset to Normal';
      case 'Perintah Reset Dikirim':
        return 'Reset Command Sent';
      case 'Timer Dibatalkan':
        return 'Timer Cancelled';
      case 'Timer Masak Aktif':
        return 'Cooking Timer Active';
      case 'Timer Masak Dijeda':
        return 'Cooking Timer Paused';
      case 'Timer Masak Dilanjutkan':
        return 'Cooking Timer Resumed';
      case 'Timer Ditolak: Kondisi Bahaya!':
        return 'Timer Rejected: Hazard Detected!';
      case 'Timer Masak Selesai':
        return 'Cooking Timer Finished';
      case 'Timer Masak Selesai (00:00)':
        return 'Cooking Timer Finished (00:00)';
      case 'Timer Masak Selesai (00:00)!':
        return 'Cooking Timer Finished (00:00)!';
      case 'Jadwal Operasional Aktif':
        return 'Operating Schedule Active';
      case 'Jadwal Dinonaktifkan':
        return 'Schedule Disabled';
      case 'Jadwal Dihapus':
        return 'Schedule Deleted';
      case 'Gagal Pairing':
        return 'Pairing Failed';
      case 'Belum Ada Perangkat':
        return 'No Device Connected';
      case 'Gagal Mengirim Perintah':
        return 'Command Failed';
      case 'Mode Toko Tutup':
        return 'Store Closing Mode';
      case 'Skenario: Dapur Normal':
        return 'Scenario: Normal Kitchen';
      case 'Skenario: Rembesan Gas':
        return 'Scenario: Gas Seepage';
      case 'Darurat Kebocoran Gas':
        return 'Gas Leak Emergency';
      case 'Darurat Overheat / Api':
        return 'Overheat / Fire Emergency';
      case 'Simulasi Kalibrasi MQ-6':
        return 'MQ-6 Calibration Simulation';
      case 'Perangkat Offline':
        return 'Device Offline';
      case 'Kalibrasi MQ-6 Dikirim':
        return 'MQ-6 Calibration Sent';
      case 'Sistem Siaga & Terkalibrasi':
        return 'System Armed & Calibrated';
      case 'Perangkat Offline / Menunggu Sinyal':
        return 'Device Offline / Awaiting Signal';
      case 'PIN Keamanan Diperbarui':
        return 'Security PIN Updated';
      case 'Akses Karyawan Diaktifkan':
        return 'Staff Access Enabled';
      case 'Akses Karyawan Ditutup':
        return 'Staff Access Disabled';
      case 'Akses Anggota Dicabut':
        return 'Member Access Revoked';
      case 'Akses Ditolak (Karyawan)':
        return 'Access Denied (Staff Role)';
      case 'Akses Dibatasi':
        return 'Access Restricted';
      case 'Kepemilikan Dipindahkan':
        return 'Ownership Transferred';
      case 'Akses Unit Dicabut':
        return 'Unit Access Revoked';
      case 'Gagal Sinkronisasi Jadwal ke Cloud':
        return 'Schedule Sync Failed';
      case 'Gagal Menonaktifkan Jadwal di Cloud':
        return 'Failed to Disable Schedule';
      default:
        return title;
    }
  }

  static String translateMessage(String message, LanguageService lang) {
    if (!lang.isEnglish) return message;

    // 1. Pesan statis exact match
    switch (message) {
      case 'Unit U-07 berhasil dipasangkan. Anda dapat memantau dan mengendalikan katup langsung di aplikasi.':
        return 'Unit U-07 successfully paired. You can monitor and control the valve directly in the app.';
      case 'Waktu masak habis! Aliran gas kompor telah ditutup secara otomatis.':
        return 'Cooking time ended! Stove gas flow has been shut off automatically.';
      case 'Aliran gas kompor otomatis ditutup untuk keamanan.':
        return 'Stove gas flow closed automatically for kitchen safety.';
      case 'Katup gas tidak dapat dibuka karena sensor mendeteksi kebocoran gas atau api.':
        return 'Gas valve cannot be opened because sensors detect a gas leak or fire hazard.';
      case 'Aliran gas regulator berhasil dimatikan secara manual.':
        return 'Regulator gas flow successfully turned off manually.';
      case 'Aliran gas dibuka kembali untuk operasional dapur.':
        return 'Gas flow opened for kitchen operations.';
      case 'Alarm lokal dapur telah dibisukan. Segera periksa sumber gas.':
        return 'Local kitchen alarm muted. Please check the gas source promptly.';
      case 'Kondisi dapur telah dinormalkan dan katup dibuka kembali.':
        return 'Kitchen status normalized and valve reopened.';
      case 'Kondisi dapur aman, gas mengalir normal.':
        return 'Kitchen status is safe; gas is flowing normally.';
      case 'Kadar gas 275 PPM melewati batas waspada (200 PPM).':
        return 'Gas level 275 PPM exceeded warning threshold (200 PPM).';
      case 'Gas pekat 680 PPM! Aliran gas otomatis diputus (<0.2s) & alarm sirine aktif.':
        return 'High gas leak 680 PPM! Gas flow auto-cut (<0.2s) & siren alarm triggered.';
      case 'Suhu kompor 68°C berbahaya! Aliran gas dipadamkan otomatis.':
        return 'Dangerous stove temperature 68°C! Gas supply automatically shut off.';
      case 'Aliran gas otomatis dikunci di luar jam operasional dapur UMKM.':
        return 'Gas flow automatically locked outside kitchen operating hours.';
      case 'Tidak dapat memulai timer masak saat sensor mendeteksi kebocoran gas atau suhu kritis.':
        return 'Cannot start cooking timer while sensors detect a gas leak or critical temperature.';
      case 'Aliran gas dibuka. Kompor akan dimatikan otomatis saat waktu mencapai 00:00.':
        return 'Gas flow opened. Stove will shut off automatically when timer reaches 00:00.';
      case 'Timer masak telah direset kembali ke 00:00.':
        return 'Cooking timer has been reset to 00:00.';
      case 'ESP32 sedang menstabilkan pemanas sensor di udara bersih (sekitar 5–15 detik).':
        return 'Stabilizing gas sensor heater in clean air (approx. 5–15 seconds).';
      case 'Penguncian otomatis jam operasional telah dinonaktifkan.':
        return 'Automatic operating hours locking has been disabled.';
      case 'Jadwal berhasil dihapus dan disinkronkan.':
        return 'Schedule deleted and synchronized.';
      case 'Silakan hubungkan unit alat SIGAS terlebih dahulu.':
        return 'Please connect a SIGAS hardware unit first.';
      case 'MQ-6 terkalibrasi, namun sensor suhu DHT22 belum terdeteksi.':
        return 'Gas sensor calibrated, but the temperature sensor was not detected.';
      case 'Hanya Pemilik unit yang dapat mengubah jadwal operasional.':
        return 'Only the unit Owner can modify the operating schedule.';
      case 'Hanya Pemilik unit yang dapat menghapus jadwal operasional.':
        return 'Only the unit Owner can delete the operating schedule.';
      case 'Hanya Pemilik unit yang dapat mengubah nama dan ikon perangkat.':
        return 'Only the unit Owner can rename or change the device icon.';
    }

    // 2. Pesan dinamis dengan parameter
    final pinUpdatedMatch = RegExp(
      r'^PIN unit (.+) berhasil diganti & diamankan\.$',
    ).firstMatch(message);
    if (pinUpdatedMatch != null) {
      return 'Security PIN for unit ${pinUpdatedMatch.group(1)} updated and secured.';
    }

    final staffOpenMatch = RegExp(
      r'^Karyawan sekarang dapat memindai/pairing unit (.+) sebagai Staf\.$',
    ).firstMatch(message);
    if (staffOpenMatch != null) {
      return 'Staff members can now scan/pair unit ${staffOpenMatch.group(1)} as Staff.';
    }

    final staffCloseMatch = RegExp(
      r'^Pairing akun baru untuk unit (.+) kini dikunci khusus Pemilik\.$',
    ).firstMatch(message);
    if (staffCloseMatch != null) {
      return 'New account pairing for unit ${staffCloseMatch.group(1)} is now Owner-only.';
    }

    final staffRevokedMatch = RegExp(
      r'^Akun karyawan berhasil dihapus dari unit (.+)\.$',
    ).firstMatch(message);
    if (staffRevokedMatch != null) {
      return 'Staff account access revoked from unit ${staffRevokedMatch.group(1)}.';
    }
    final pinVerifiedMatch = RegExp(
      r'^Unit (.+) berhasil diverifikasi dengan PIN keamanan\.$',
    ).firstMatch(message);
    if (pinVerifiedMatch != null) {
      return 'Unit ${pinVerifiedMatch.group(1)} verified with security PIN.';
    }

    final onlinePairMatch = RegExp(
      r'^Unit (.+) berhasil diverifikasi online dan dipasangkan ke akun Anda\.$',
    ).firstMatch(message);
    if (onlinePairMatch != null) {
      return 'Unit ${onlinePairMatch.group(1)} verified online and paired to your account.';
    }

    final renamedMatch = RegExp(
      r'^Nama perangkat berhasil diubah menjadi "(.+)"\.$',
    ).firstMatch(message);
    if (renamedMatch != null) {
      return 'Device name changed to "${renamedMatch.group(1)}".';
    }

    final removedMatch = RegExp(
      r'^Unit "(.+)" telah diputuskan dari akun Anda\.$',
    ).firstMatch(message);
    if (removedMatch != null) {
      return 'Unit "${removedMatch.group(1)}" has been unlinked from your account.';
    }

    final emergencyMatch = RegExp(
      r'^Unit (.+) mendeteksi kondisi kritis \((.+)\)\. Katup diputus instan!$',
    ).firstMatch(message);
    if (emergencyMatch != null) {
      return 'Unit ${emergencyMatch.group(1)} detected critical levels (${emergencyMatch.group(2)}). Valve shut off immediately!';
    }

    final warningMatch = RegExp(
      r'^Unit (.+) membaca (.+)\. Segera periksa selang & kompor\.$',
    ).firstMatch(message);
    if (warningMatch != null) {
      return 'Unit ${warningMatch.group(1)} reads ${warningMatch.group(2)}. Please inspect the hose and stove promptly.';
    }

    final resetCmdMatch = RegExp(
      r'^Memulihkan status darurat ESP32 \((.+)\)\. Pastikan sumber gas sudah aman & berventilasi\.$',
    ).firstMatch(message);
    if (resetCmdMatch != null) {
      return 'Restoring emergency status (${resetCmdMatch.group(1)}). Ensure the gas source is safe & ventilated.';
    }

    final timerPausedMatch = RegExp(
      r'^Hitung mundur dijeda sementara pada (.+)\.$',
    ).firstMatch(message);
    if (timerPausedMatch != null) {
      return 'Countdown paused at ${timerPausedMatch.group(1)}.';
    }

    final timerResumedMatch = RegExp(
      r'^Hitung mundur dilanjutkan dari (.+)\.$',
    ).firstMatch(message);
    if (timerResumedMatch != null) {
      return 'Countdown resumed from ${timerResumedMatch.group(1)}.';
    }

    final simCalibrateMatch = RegExp(
      r'^Baseline udara bersih unit (.+) disegarkan ke R0 optimal\.$',
    ).firstMatch(message);
    if (simCalibrateMatch != null) {
      return 'Clean-air baseline for unit ${simCalibrateMatch.group(1)} refreshed to optimal level.';
    }

    final offlineCalibrateMatch = RegExp(
      r'^Pastikan alat (.+) menyala dan terhubung Wi-Fi sebelum mengirim perintah kalibrasi\.$',
    ).firstMatch(message);
    if (offlineCalibrateMatch != null) {
      return 'Ensure unit ${offlineCalibrateMatch.group(1)} is powered on and connected to Wi-Fi before sending calibration.';
    }

    final scheduleSavedMatch = RegExp(
      r'^Jadwal jam operasional (.+?) berhasil disimpan & (diaktifkan|disinkronkan)\.$',
    ).firstMatch(message);
    if (scheduleSavedMatch != null) {
      final range = lang.formatScheduleClocksInText(scheduleSavedMatch.group(1)!);
      final suffix = scheduleSavedMatch.group(2) == 'disinkronkan'
          ? 'saved & synced.'
          : 'saved & activated.';
      return 'Operating schedule ($range) $suffix';
    }

    final transferOwnerMatch = RegExp(
      r'^Peran Pemilik unit (.+) telah dialihkan ke anggota terpilih\. Anda kini berperan sebagai Karyawan\.$',
    ).firstMatch(message);
    if (transferOwnerMatch != null) {
      return 'Owner role for unit ${transferOwnerMatch.group(1)} transferred to the selected member. You are now a Staff member.';
    }

    final accessRevokedMatch = RegExp(
      r'^Pemilik telah mencabut akses akun Anda pada unit (.+)\.$',
    ).firstMatch(message);
    if (accessRevokedMatch != null) {
      return 'The Owner has revoked your account access to unit ${accessRevokedMatch.group(1)}.';
    }

    final cmdDeniedMatch = RegExp(
      r'^Akses kendali unit (.+?) ditolak Firebase \(permission-denied\)\..*$',
    ).firstMatch(message);
    if (cmdDeniedMatch != null) {
      return 'Control access for unit ${cmdDeniedMatch.group(1)} was denied by Firebase (permission-denied). Check Owner/UID in Manage Devices or ensure Firebase Rules are published.';
    }

    final cmdSendFailedMatch = RegExp(
      r'^Perintah ke unit (.+) gagal terkirim\. Pastikan alat menyala & koneksi internet stabil\.$',
    ).firstMatch(message);
    if (cmdSendFailedMatch != null) {
      return 'Command to unit ${cmdSendFailedMatch.group(1)} failed to send. Ensure the unit is powered on and your internet connection is stable.';
    }

    final schedDeniedMatch = RegExp(
      r'^Perubahan jadwal (.+?) ditolak Firebase \(permission-denied\)\..*$',
    ).firstMatch(message);
    if (schedDeniedMatch != null) {
      return 'Schedule update for unit ${schedDeniedMatch.group(1)} was denied by Firebase (permission-denied). Check Owner UID in Manage Devices or ensure Firebase Rules are published.';
    }

    final schedSendFailedMatch = RegExp(
      r'^Gagal mengirim jadwal ke alat (.+?): (.+)$',
    ).firstMatch(message);
    if (schedSendFailedMatch != null) {
      return 'Failed to send schedule to unit ${schedSendFailedMatch.group(1)}: ${schedSendFailedMatch.group(2)}';
    }

    final schedDisableFailedMatch = RegExp(
      r'^Ditolak server atau jaringan bermasalah \((.+)\)\.$',
    ).firstMatch(message);
    if (schedDisableFailedMatch != null) {
      return 'Request rejected by server or network issue (${schedDisableFailedMatch.group(1)}).';
    }

    final diagSuccessMatch = RegExp(
      r'^Unit (.+) aktif, terhubung ke Cloud, dan sensor telah diselaraskan\.$',
    ).firstMatch(message);
    if (diagSuccessMatch != null) {
      return 'Unit ${diagSuccessMatch.group(1)} is active, connected to Cloud, and sensors are calibrated.';
    }

    final diagOfflineMatch = RegExp(
      r'^Unit (.+) tidak merespons heartbeat terbaru\. Pastikan alat menyala dan terhubung Wi-Fi\.$',
    ).firstMatch(message);
    if (diagOfflineMatch != null) {
      return 'Unit ${diagOfflineMatch.group(1)} did not respond to the latest heartbeat. Ensure it is powered on and connected to Wi-Fi.';
    }

    final cmdFailedMatch = RegExp(
      r'^Perintah ke unit (.+) gagal terkirim atau ditolak aksesnya\. Pastikan unit terhubung & akun terdaftar pada unit\.$',
    ).firstMatch(message);
    if (cmdFailedMatch != null) {
      return 'Command to unit ${cmdFailedMatch.group(1)} failed or was denied. Ensure the unit is connected and your account has access.';
    }

    if (message.contains('berhasil disimpan ke RTC')) {
      return message
          .replaceAll('Sinkronisasi jam operasional', 'Operating hours sync')
          .replaceAll('berhasil disimpan ke RTC.', 'saved & synced.');
    }
    if (message.contains('Gas otomatis diputus')) {
      return message.replaceAll('Gas otomatis diputus', 'Gas automatically cut off');
    }

    return message;
  }
}
