import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';

class NetworkService extends GetxService {
  final RxBool isConnected = true.obs;

  Timer? _timer;

  Future<NetworkService> init() async {
    await _check();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _check());
    return this;
  }

  Future<void> _check() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      isConnected.value =
          result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      isConnected.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
