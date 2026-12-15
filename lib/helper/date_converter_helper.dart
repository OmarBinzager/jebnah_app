import 'package:flutter/material.dart';
import '../features/splash/providers/splash_provider.dart';
import '../localization/language_constraints.dart';
import '../main.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DateConverterHelper {
  static String _localeCode([BuildContext? context]) {
    final BuildContext? ctx = context ?? Get.context;
    if (ctx != null) {
      try {
        return Localizations.localeOf(ctx).languageCode;
      } catch (_) {}
    }
    return Intl.defaultLocale ?? 'ar';
  }

  static String formatDate(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd hh:mm:ss').format(dateTime);
  }

  static String estimatedDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy', _localeCode()).format(dateTime);
  }

  static String slotDate(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd').format(dateTime);
  }

  static DateTime convertStringToDatetime(String dateTime) {
    return DateFormat("yyyy-MM-ddTHH:mm:ss.SSS").parse(dateTime, true);
  }

  static String localDateToIsoStringAMPM(
    DateTime dateTime,
    BuildContext context,
  ) {
    return DateFormat(
      '${_timeFormatter(context)} | d-MMM-yyyy ',
      _localeCode(context),
    ).format(dateTime.toLocal());
  }

  static DateTime isoStringToLocalDate(String dateTime) {
    return DateFormat(
      'yyyy-MM-ddTHH:mm:ss.SSS',
    ).parse(dateTime, true).toLocal();
  }

  static String isoStringToLocalTimeOnly(String dateTime) {
    return DateFormat('HH:mm').format(isoStringToLocalDate(dateTime));
  }

  static String isoStringToLocalTimeWithAMPMOnly(String dateTime) {
    return DateFormat('hh:mm a', _localeCode()).format(isoStringToLocalDate(dateTime));
  }

  static String isoStringToLocalTimeWithAmPmAndDay(String dateTime) {
    return DateFormat('hh:mm a, EEE', _localeCode()).format(isoStringToLocalDate(dateTime));
  }

  static String stringToStringTime(String dateTime, BuildContext context) {
    DateTime inputDate = DateFormat('HH:mm:ss').parse(dateTime);
    return DateFormat(_timeFormatter(context), _localeCode(context)).format(inputDate);
  }

  static String isoStringToLocalAMPM(String dateTime) {
    return DateFormat('a', _localeCode()).format(isoStringToLocalDate(dateTime));
  }

  static String isoStringToLocalDateOnly(String dateTime) {
    return DateFormat('dd MMM, yyyy', _localeCode()).format(isoStringToLocalDate(dateTime));
  }

  static String localDateToIsoString(DateTime dateTime) {
    return DateFormat('yyyy-MM-ddTHH:mm:ss.SSS').format(dateTime.toUtc());
  }

  static String isoDayWithDateString(String dateTime) {
    return DateFormat(
      'EEE, MMM d, yyyy',
      _localeCode(),
    ).format(isoStringToLocalDate(dateTime));
  }

  static String convertTimeRange(
    String start,
    String end,
    BuildContext context,
  ) {
    DateTime startTime = DateFormat('HH:mm:ss').parse(start);
    DateTime endTime = DateFormat('HH:mm:ss').parse(end);
    final String locale = _localeCode(context);
    return '${DateFormat(_timeFormatter(context), locale).format(startTime)} - ${DateFormat(_timeFormatter(context), locale).format(endTime)}';
  }

  static DateTime stringTimeToDateTime(String time) {
    return DateFormat('HH:mm:ss').parse(time);
  }

  static String _timeFormatter(BuildContext context) {
    return Provider.of<SplashProvider>(
              context,
              listen: false,
            ).configModel!.timeFormat ==
            '24'
        ? 'HH:mm'
        : 'hh:mm a';
  }

  static String getDateToDateDifference(
    DateTime dateTime,
    BuildContext context,
  ) {
    String differenceValue = estimatedDate(dateTime);
    int day = DateTime.now().difference(dateTime).inDays;
    int month = (day / 30).round();
    if (day == 0) {
      differenceValue = getTranslated('today', context);
    } else if (day == 1) {
      differenceValue = getTranslated('yesterday', context);
    } else if (day < 30) {
      differenceValue =
          '$day ${getTranslated('days', context)} ${getTranslated('ago', context)}';
    } else if (month < 12) {
      differenceValue =
          '$month ${getTranslated(month > 1 ? 'months' : 'month', context)} ${getTranslated('ago', context)}';
    }

    return differenceValue;
  }
}
