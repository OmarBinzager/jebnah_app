import 'package:flutter/material.dart';
import 'package:iconify_flutter_plus/iconify_flutter_plus.dart';

/// Soft, rounded Iconify SVGs matching Jebnah Web (`solar:*`) and Figma Mobile Redesign.
class JebnahIcons {
  JebnahIcons._();

  // ── Bottom Navigation ──────────────────────────────────────────────────────

  /// Soft rounded pentagon home (filled) with inner horizontal dash (matches Figma)
  static const String homeFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" fill-rule="evenodd" clip-rule="evenodd" '
      'd="M10.173 2.866a3 3 0 0 1 3.654 0l6 4.6A3 3 0 0 1 21 9.85V18a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3V9.85a3 3 0 0 1 1.173-2.384l6-4.6ZM9 16.25a.75.75 0 0 0 0 1.5h6a.75.75 0 0 0 0-1.5H9Z"/>'
      '</svg>';

  /// Soft rounded pentagon home (outlined)
  static const String homeLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="M3.75 10.224c0-1.08.506-2.098 1.367-2.748l5.25-3.96a2.7 2.7 0 0 1 3.266 0l5.25 3.96a3.45 3.45 0 0 1 1.367 2.748V17.5a3 3 0 0 1-3 3H6.75a3 3 0 0 1-3-3v-7.276Z"/>'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" d="M9.5 16.5h5"/>'
      '</svg>';

  /// 2x2 rounded squares grid (outlined)
  static const String categoriesLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="3.5" y="3.5" width="7" height="7" rx="2.2"/>'
      '<rect x="13.5" y="3.5" width="7" height="7" rx="2.2"/>'
      '<rect x="3.5" y="13.5" width="7" height="7" rx="2.2"/>'
      '<rect x="13.5" y="13.5" width="7" height="7" rx="2.2"/>'
      '</g></svg>';

  /// 2x2 rounded squares grid (filled)
  static const String categoriesFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="currentColor">'
      '<rect x="3.5" y="3.5" width="7.2" height="7.2" rx="2.3"/>'
      '<rect x="13.3" y="3.5" width="7.2" height="7.2" rx="2.3"/>'
      '<rect x="3.5" y="13.3" width="7.2" height="7.2" rx="2.3"/>'
      '<rect x="13.3" y="13.3" width="7.2" height="7.2" rx="2.3"/>'
      '</g></svg>';

  /// Soft rounded shopping bag with inner smile handle (outlined)
  static const String ordersLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M5.2 9.5a2.5 2.5 0 0 1 2.49-2.25h8.62a2.5 2.5 0 0 1 2.49 2.25l.8 8A3 3 0 0 1 16.61 20.8H7.39a3 3 0 0 1-2.99-3.3l.8-8Z"/>'
      '<path d="M9 11.2a3 3 0 0 0 6 0"/>'
      '<path d="M8.8 7.25V6.5a3.2 3.2 0 0 1 6.4 0v.75"/>'
      '</g></svg>';

  /// Soft rounded shopping bag with inner smile handle (filled)
  static const String ordersFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" fill-rule="evenodd" clip-rule="evenodd" '
      'd="M8.25 6.5a3.75 3.75 0 0 1 7.5 0v.75h.56a3 3 0 0 1 2.98 2.7l.78 7.8a3.25 3.25 0 0 1-3.23 3.57H7.16a3.25 3.25 0 0 1-3.23-3.57l.78-7.8a3 3 0 0 1 2.98-2.7h.56V6.5Zm1.5.75h4.5V6.5a2.25 2.25 0 0 0-4.5 0v.75Zm0 3.75a.75.75 0 0 0-1.5 0 3.75 3.75 0 0 0 7.5 0 .75.75 0 0 0-1.5 0 2.25 2.25 0 0 1-4.5 0Z"/>'
      '</svg>';

  /// Soft rounded heart (outlined)
  static const String heartLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="M12 20.25s-7.75-4.65-8.9-10.1C2.35 6.6 5.05 3.75 8.3 3.75c1.78 0 3.07.88 3.7 1.85.63-.97 1.92-1.85 3.7-1.85 3.25 0 5.95 2.85 5.2 6.4-1.15 5.45-8.9 10.1-8.9 10.1Z"/>'
      '</svg>';

  /// Soft rounded heart (filled)
  static const String heartFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" '
      'd="M12 20.5c-.26 0-.52-.07-.75-.2C10.8 20.03 3 15.3 1.85 9.85 1.03 5.95 4.02 2.75 7.75 2.75c1.82 0 3.27.84 4.25 2.02.98-1.18 2.43-2.02 4.25-2.02 3.73 0 6.72 3.2 5.9 7.1-1.15 5.45-8.95 10.18-9.4 10.45-.23.13-.49.2-.75.2Z"/>'
      '</svg>';

  /// Soft rounded user profile (outlined)
  static const String userLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="12" cy="8" r="3.75"/>'
      '<path d="M5 19.25c0-2.9 3.13-4.75 7-4.75s7 1.85 7 4.75"/>'
      '</g></svg>';

  /// Soft rounded user profile (filled)
  static const String userFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<circle cx="12" cy="8" r="4" fill="currentColor"/>'
      '<path fill="currentColor" d="M12 14c-4.42 0-8 2.02-8 4.75 0 .69.56 1.25 1.25 1.25h13.5c.69 0 1.25-.56 1.25-1.25C20 16.02 16.42 14 12 14Z"/>'
      '</svg>';

  // ── Header, Search & Actions ───────────────────────────────────────────────

  /// Soft rounded bell (outlined)
  static const String bellLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M18.75 9.75a6.75 6.75 0 1 0-13.5 0c0 3.75-1.5 5.4-1.5 5.4h16.5s-1.5-1.65-1.5-5.4Z"/>'
      '<path d="M13.9 18.75a2.1 2.1 0 0 1-3.8 0"/>'
      '</g></svg>';

  /// Soft rounded bag for header
  static const String bagLine = ordersLine;
  static const String bagFill = ordersFill;

  /// Soft rounded search magnifier (outlined, NOT filled)
  static const String search =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="11.2" cy="11.2" r="7.2"/>'
      '<path d="m19.8 19.8-3.3-3.3"/>'
      '</g></svg>';

  /// Soft rounded camera for visual search (outlined, NOT filled)
  static const String camera =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M3.25 9.5A2.75 2.75 0 0 1 6 6.75h1.35a1.5 1.5 0 0 0 1.25-.67l.6-.9A1.5 1.5 0 0 1 10.45 4.5h3.1a1.5 1.5 0 0 1 1.25.68l.6.9a1.5 1.5 0 0 0 1.25.67H18a2.75 2.75 0 0 1 2.75 2.75v7.75A2.75 2.75 0 0 1 18 20H6a2.75 2.75 0 0 1-2.75-2.75V9.5Z"/>'
      '<circle cx="12" cy="13.2" r="3.1"/>'
      '</g></svg>';

  /// Rounded shopping cart (filled) for quick-add squircle button
  static const String cartFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" d="M3.25 4a.75.75 0 0 0 0 1.5h1.4l2.06 8.24a2.75 2.75 0 0 0 2.67 2.08h7.47a2.75 2.75 0 0 0 2.68-2.12l1.2-5.15a1.75 1.75 0 0 0-1.7-2.15H6.54l-.4-1.58A1.75 1.75 0 0 0 4.44 4H3.25Z"/>'
      '<circle cx="9.5" cy="19.25" r="1.5" fill="currentColor"/>'
      '<circle cx="17" cy="19.25" r="1.5" fill="currentColor"/>'
      '</svg>';

  /// Rounded star (filled)
  static const String starFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" d="M11.12 3.1a1 1 0 0 1 1.76 0l2.36 4.42a1 1 0 0 0 .74.52l4.93.83a1 1 0 0 1 .55 1.69l-3.49 3.55a1 1 0 0 0-.27.86l.74 4.94a1 1 0 0 1-1.44 1.04l-4.47-2.21a1 1 0 0 0-.88 0l-4.47 2.21a1 1 0 0 1-1.44-1.04l.74-4.94a1 1 0 0 0-.27-.86L2.72 10.56a1 1 0 0 1 .55-1.69l4.93-.83a1 1 0 0 0 .74-.52l2.18-4.42Z"/>'
      '</svg>';

  /// Rounded chat bubble (filled) for floating support FAB
  static const String chatFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" fill-rule="evenodd" clip-rule="evenodd" '
      'd="M12 3.25c-5.11 0-9.25 3.63-9.25 8.1 0 2.02.85 3.86 2.25 5.28l-.78 2.86a.85.85 0 0 0 1.11 1.02l3.15-1.15c1.08.38 2.27.59 3.52.59 5.11 0 9.25-3.63 9.25-8.1S17.11 3.25 12 3.25ZM8.5 9.8a.85.85 0 0 0 0 1.7h7a.85.85 0 0 0 0-1.7h-7Zm0 3.4a.85.85 0 0 0 0 1.7h4.5a.85.85 0 0 0 0-1.7H8.5Z"/>'
      '</svg>';

  /// Rounded timer / stopwatch (outlined)
  static const String timerLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="12" cy="13.5" r="7.25"/>'
      '<path d="M12 10v3.5l2.2 1.4"/>'
      '<path d="M9.5 3.25h5"/>'
      '<path d="M12 3.25v3"/>'
      '</g></svg>';

  /// Rounded check circle (filled)
  static const String checkCircleFill =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="currentColor" fill-rule="evenodd" clip-rule="evenodd" '
      'd="M12 2.75a9.25 9.25 0 1 0 0 18.5 9.25 9.25 0 0 0 0-18.5Zm4.03 7.28a.75.75 0 0 0-1.06-1.06l-4.22 4.22-1.72-1.72a.75.75 0 1 0-1.06 1.06l2.25 2.25a.75.75 0 0 0 1.06 0l4.75-4.75Z"/>'
      '</svg>';

  /// Rounded filter sliders (outlined)
  static const String filter =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M4 7h10"/>'
      '<circle cx="17" cy="7" r="2"/>'
      '<path d="M20 17H10"/>'
      '<circle cx="7" cy="17" r="2"/>'
      '</g></svg>';

  /// Soft rounded vertical sort arrows (تصفية ⇅)
  static const String sortArrows =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M8 6v12m0 0-3-3m3 3 3-3"/>'
      '<path d="M16 18V6m0 0-3 3m3-3 3 3"/>'
      '</g></svg>';

  /// Soft rounded star (outlined)
  static const String starLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="m12 3.5 2.4 4.85 5.35.78-3.87 3.77.91 5.33L12 15.7l-4.79 2.53.91-5.33-3.87-3.77 5.35-.78L12 3.5Z"/>'
      '</svg>';

  /// Soft rounded flame (الأكثر مبيعاً)
  static const String flameLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="M12.5 3.5c.8 2.6-.7 4.4-2.1 5.8-1.4 1.4-2.4 2.7-2.4 4.7a4.5 4.5 0 0 0 9 0c0-3.3-2.2-5.4-4.5-10.5Z"/>'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" '
      'd="M10.5 15.5a2 2 0 0 0 4 0"/>'
      '</svg>';

  /// Soft rounded new badge (وصل حديثاً)
  static const String newBadgeLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M12 3.2 14.3 5l2.9-.2.9 2.8 2.4 1.6-.8 2.8.8 2.8-2.4 1.6-.9 2.8-2.9-.2L12 20.8 9.7 19l-2.9.2-.9-2.8-2.4-1.6.8-2.8-.8-2.8 2.4-1.6.9-2.8 2.9.2L12 3.2Z"/>'
      '<path d="m9.5 12 1.7 1.7 3.5-3.5"/>'
      '</g></svg>';

  /// Soft arrow up & down
  static const String arrowUp =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" '
      'd="M12 19V5m0 0-5 5m5-5 5 5"/>'
      '</svg>';

  static const String arrowDown =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" '
      'd="M12 5v14m0 0-5-5m5 5 5-5"/>'
      '</svg>';

  /// Soft discount tag (الأعلى تخفيضاً)
  static const String tagLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M4.5 11.2V6.5a2 2 0 0 1 2-2h4.7a2 2 0 0 1 1.41.59l6.8 6.8a2 2 0 0 1 0 2.82l-4.7 4.7a2 2 0 0 1-2.82 0l-6.8-6.8a2 2 0 0 1-.59-1.41Z"/>'
      '<circle cx="8.5" cy="8.5" r="1"/>'
      '</g></svg>';

  /// Soft rounded share icon (outlined)
  static const String shareLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="18" cy="5.5" r="2.5"/>'
      '<circle cx="6" cy="12" r="2.5"/>'
      '<circle cx="18" cy="18.5" r="2.5"/>'
      '<path d="m8.2 10.8 7.6-4.1"/>'
      '<path d="m8.2 13.2 7.6 4.1"/>'
      '</g></svg>';

  // ── Account & Profile Icons ────────────────────────────────────────────────

  static const String walletLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="3" y="5.5" width="18" height="13" rx="3"/>'
      '<path d="M15.5 12h5.5v3h-5.5a1.5 1.5 0 0 1 0-3Z"/>'
      '</g></svg>';

  static const String awardLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="12" cy="9.5" r="5.5"/>'
      '<path d="M8.8 14.2 7.5 21l4.5-2.2L16.5 21l-1.3-6.8"/>'
      '<circle cx="12" cy="9.5" r="2"/>'
      '</g></svg>';

  static const String ticketLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5h11A2.5 2.5 0 0 1 20 7.5V10a2 2 0 0 0 0 4v2.5a2.5 2.5 0 0 1-2.5 2.5h-11A2.5 2.5 0 0 1 4 16.5V14a2 2 0 0 0 0-4V7.5Z"/>'
      '<path d="M10 9v6"/>'
      '</g></svg>';

  static const String locationLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M12 20.5s6.5-5.3 6.5-10.5a6.5 6.5 0 1 0-13 0c0 5.2 6.5 10.5 6.5 10.5Z"/>'
      '<circle cx="12" cy="10" r="2.2"/>'
      '</g></svg>';

  static const String boxLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="3.5" y="4.5" width="17" height="15" rx="2.5"/>'
      '<path d="M3.5 9.5h17"/>'
      '<path d="M9.5 13.5h5"/>'
      '</g></svg>';

  static const String moonLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5Z"/>'
      '</svg>';

  static const String globeLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<circle cx="12" cy="12" r="8.5"/>'
      '<path d="M3.8 12h16.4"/>'
      '<path d="M12 3.5a12.5 12.5 0 0 1 0 17a12.5 12.5 0 0 1 0-17Z"/>'
      '</g></svg>';

  static const String headsetLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M4.5 13v-1a7.5 7.5 0 0 1 15 0v1"/>'
      '<rect x="3.5" y="12.5" width="3.2" height="5" rx="1.5"/>'
      '<rect x="17.3" y="12.5" width="3.2" height="5" rx="1.5"/>'
      '<path d="M19 17.5a3 3 0 0 1-3 3h-3"/>'
      '</g></svg>';

  static const String shieldCheckLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M12 3.5 5 6.5v5.2c0 4.6 3 8.1 7 9.3 4-1.2 7-4.7 7-9.3V6.5l-7-3Z"/>'
      '<path d="m9.2 12.2 1.9 1.9 3.8-3.8"/>'
      '</g></svg>';

  static const String giftLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="3.5" y="8" width="17" height="4" rx="1"/>'
      '<path d="M5 12v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-7"/>'
      '<path d="M12 8v13"/>'
      '<path d="M12 8H8.5a2 2 0 1 1 0-4C10.5 4 12 8 12 8Zm0 0h3.5a2 2 0 1 0 0-4C13.5 4 12 8 12 8Z"/>'
      '</g></svg>';

  static const String mailLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="3.5" y="5.5" width="17" height="13" rx="2.5"/>'
      '<path d="m4.5 7 7.5 5.5L19.5 7"/>'
      '</g></svg>';

  static const String phoneLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<path fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" '
      'd="M6.5 4h3l1.5 4-2 1.5a11 11 0 0 0 5.5 5.5L16 13l4 1.5v3a2 2 0 0 1-2.2 2A14.5 14.5 0 0 1 4.5 6.2 2 2 0 0 1 6.5 4Z"/>'
      '</svg>';

  static const String logoutLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M14.5 7V5.5A2 2 0 0 0 12.5 3.5h-6a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2V17"/>'
      '<path d="M9.5 12h10m0 0-3-3m3 3-3 3"/>'
      '</g></svg>';

  static const String trashLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M4.5 6.5h15"/>'
      '<path d="M9.5 4h5"/>'
      '<path d="M6.5 6.5l1 12a2 2 0 0 0 2 1.8h5a2 2 0 0 0 2-1.8l1-12"/>'
      '</g></svg>';

  static const String editLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/>'
      '</g></svg>';

  static const String copyLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="9" y="9" width="11" height="11" rx="2"/>'
      '<path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>'
      '</g></svg>';

  static const String truckLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M3 6h11v9H3z"/>'
      '<path d="M14 9h4l3 3v3h-7V9z"/>'
      '<circle cx="7" cy="17.5" r="2"/>'
      '<circle cx="17.5" cy="17.5" r="2"/>'
      '</g></svg>';

  static const String cardLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
      '<rect x="2.5" y="5" width="19" height="14" rx="2.5"/>'
      '<path d="M2.5 10h19"/>'
      '<path d="M6.5 15h4"/>'
      '</g></svg>';

  static const String bagAddLine =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
      '<g fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="M6 8h12l1 12H5L6 8z"/>'
      '<path d="M9 8V6a3 3 0 0 1 6 0v2"/>'
      '<path d="M12 12v4m-2-2h4"/>'
      '</g></svg>';
}

/// Reusable Iconify icon widget matching Web's `<Icon />` helper.
class JebnahIcon extends StatelessWidget {
  final String icon;
  final double size;
  final Color? color;

  const JebnahIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Iconify(
      icon,
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}
