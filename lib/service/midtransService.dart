import 'package:midtrans_sdk/midtrans_sdk.dart';

class MidtransService {
  static MidtransSDK? _sdk;

  static Future<void> initialize() async {
    if (_sdk != null) return;

    _sdk = await MidtransSDK.init(
      config: MidtransConfig(
        clientKey: 'Mid-client-3k9tCbureR5DP2tv',
        merchantBaseUrl: 'https://app.sandbox.midtrans.com',
      ),
    );
  }

  static Future<void> startPayment(String snapToken) async {
    if (_sdk == null) {
      await initialize();
    }

    _sdk!.startPaymentUiFlow(
      token: snapToken,
    );
  }
}
