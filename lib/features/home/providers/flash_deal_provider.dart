import 'dart:async';
import 'package:flutter/material.dart';
import '../../../common/enums/data_source_enum.dart';
import '../../../common/models/api_response_model.dart';
import '../../../common/models/product_model.dart';
import '../../../common/reposotories/product_repo.dart';
import '../../../helper/api_checker_helper.dart';
import '../../../helper/data_sync_helper.dart';
import '../../../helper/date_converter_helper.dart';

class FlashDealProvider extends ChangeNotifier {
  final ProductRepo productRepo;
  FlashDealProvider({required this.productRepo});

  ProductModel? _flashDealModel;
  Duration? _duration;
  Timer? _timer;
  Duration? get duration => _duration;
  int? _currentIndex;
  int? get currentIndex => _currentIndex;
  ProductModel? get flashDealModel => _flashDealModel;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime? _parseEndDate(String? rawEndDate) {
    if (rawEndDate == null || rawEndDate.trim().isEmpty) return null;
    final String trimmed = rawEndDate.trim();
    try {
      // Date-only string from Laravel (e.g. "2026-12-31") -> end of that local day
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) {
        final DateTime? parsed = DateTime.tryParse(trimmed);
        if (parsed != null) {
          return DateTime(parsed.year, parsed.month, parsed.day, 23, 59, 59);
        }
      }
      final DateTime? isoParsed = DateTime.tryParse(trimmed);
      if (isoParsed != null) {
        return isoParsed.isUtc ? isoParsed.toLocal() : isoParsed;
      }
      return DateConverterHelper.isoStringToLocalDate(trimmed)
          .add(const Duration(days: 1));
    } catch (_) {
      return null;
    }
  }

  void _startCountdownFromModel() {
    final DateTime? endTime = _parseEndDate(_flashDealModel?.flashDeal?.endDate);
    _timer?.cancel();
    _timer = null;

    if (endTime == null) {
      _duration = null;
      return;
    }

    final Duration diff = endTime.difference(DateTime.now());
    _duration = diff.isNegative ? Duration.zero : diff;

    if (_duration! > Duration.zero) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_duration == null || _duration!.inSeconds <= 0) {
          _duration = Duration.zero;
          timer.cancel();
        } else {
          _duration = _duration! - const Duration(seconds: 1);
        }
        notifyListeners();
      });
    }
  }

  Future<void> getFlashDealProducts(int offset, {bool isUpdate = true}) async {
    if (offset == 1) {
      _flashDealModel = null;

      if (isUpdate) {
        notifyListeners();
      }
    }

    if (offset == 1) {
      DataSyncHelper.fetchAndSyncData(
        fetchFromLocal: () => productRepo.getFlashDeal(
          offset: offset,
          source: DataSourceEnum.local,
        ),
        fetchFromClient: () => productRepo.getFlashDeal(
          offset: offset,
          source: DataSourceEnum.client,
        ),
        onResponse: (data, _) {
          _flashDealModel = ProductModel.fromJson(data);
          _startCountdownFromModel();
          notifyListeners();
        },
      );
    } else {
      ApiResponseModel? response = await productRepo.getFlashDeal(
        offset: offset,
        source: DataSourceEnum.client,
      );
      if (response.response?.statusCode == 200) {
        final parsed = ProductModel.fromJson(response.response?.data);
        _flashDealModel?.offset = parsed.offset;
        _flashDealModel?.totalSize = parsed.totalSize;
        _flashDealModel?.flashDeal = parsed.flashDeal;
        _flashDealModel?.products?.addAll(parsed.products ?? []);
        _startCountdownFromModel();
      } else {
        ApiCheckerHelper.checkApi(response);
      }
      notifyListeners();
    }
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}
