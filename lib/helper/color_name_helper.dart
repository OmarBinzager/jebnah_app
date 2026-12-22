import 'package:flutter/material.dart';

/// Translates standard English color names from the backend into Arabic
/// when the active locale is Arabic.
class ColorNameHelper {
  ColorNameHelper._();

  static const Map<String, String> _enToAr = {
    'black': 'أسود',
    'white': 'أبيض',
    'offwhite': 'أبيض مطفي',
    'ivory': 'عاجي',
    'cream': 'كريمي',
    'red': 'أحمر',
    'darkred': 'أحمر داكن',
    'crimson': 'قرمزي',
    'maroon': 'عنابي',
    'burgundy': 'عنابي',
    'wine': 'نبيتي',
    'blue': 'أزرق',
    'darkblue': 'أزرق داكن',
    'lightblue': 'أزرق فاتح',
    'skyblue': 'سماوي',
    'royalblue': 'أزرق ملكي',
    'navy': 'كحلي',
    'navyblue': 'كحلي',
    'indigo': 'نيلي',
    'teal': 'أزرق مخضر',
    'turquoise': 'فيروزي',
    'cyan': 'سماوي',
    'aqua': 'أكوا',
    'green': 'أخضر',
    'darkgreen': 'أخضر داكن',
    'lightgreen': 'أخضر فاتح',
    'mint': 'نعناعي',
    'mintgreen': 'أخضر نعناعي',
    'olive': 'زيتي',
    'olivegreen': 'زيتي',
    'forestgreen': 'أخضر غامق',
    'emerald': 'زمردي',
    'sage': 'أخضر رمادي',
    'lime': 'ليموني',
    'yellow': 'أصفر',
    'mustard': 'خردلي',
    'gold': 'ذهبي',
    'golden': 'ذهبي',
    'orange': 'برتقالي',
    'coral': 'مرجاني',
    'peach': 'خوخي',
    'apricot': 'مشمشي',
    'salmon': 'سلموني',
    'brown': 'بني',
    'darkbrown': 'بني داكن',
    'lightbrown': 'بني فاتح',
    'royalbrown': 'بني ملكي',
    'chocolate': 'شوكولاته',
    'coffee': 'قهوة',
    'camel': 'جملي',
    'tan': 'أسمر فاتح',
    'khaki': 'كاكي',
    'taupe': 'رمادي بني',
    'beige': 'بيج',
    'gray': 'رمادي',
    'grey': 'رمادي',
    'darkgray': 'رمادي داكن',
    'darkgrey': 'رمادي داكن',
    'lightgray': 'رمادي فاتح',
    'lightgrey': 'رمادي فاتح',
    'charcoal': 'فحمي',
    'silver': 'فضي',
    'pink': 'وردي',
    'hotpink': 'وردي فاقع',
    'babypink': 'وردي فاتح',
    'lightpink': 'وردي فاتح',
    'rose': 'زهري',
    'rosegold': 'زهر ذهبي',
    'blush': 'وردي هادئ',
    'fuchsia': 'فوشيا',
    'magenta': 'أرجواني',
    'purple': 'بنفسجي',
    'violet': 'بنفسجي',
    'lavender': 'لافندر',
    'lilac': 'ليلكي',
    'plum': 'برقوقي',
    'bronze': 'برونزي',
    'copper': 'نحاسي',
    'multicolor': 'متعدد الألوان',
    'multi': 'متعدد الألوان',
    'transparent': 'شفاف',
    'clear': 'شفاف',
  };

  static String _normalize(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  }

  /// Returns true if [rawName] is a known English color name.
  static bool isKnownEnglishColor(String? rawName) {
    if (rawName == null || rawName.trim().isEmpty) return false;
    return _enToAr.containsKey(_normalize(rawName));
  }

  /// Localizes [rawName] to Arabic if the current locale is Arabic and a
  /// translation exists; otherwise returns [rawName] trimmed.
  static String localize(BuildContext context, String? rawName) {
    final String trimmed = rawName?.trim() ?? '';
    if (trimmed.isEmpty) return '';

    final String langCode = Localizations.localeOf(context).languageCode;
    if (langCode != 'ar') return trimmed;

    return _enToAr[_normalize(trimmed)] ?? trimmed;
  }
}
