
import 'package:midtrans_sdk/midtrans_sdk.dart';

class MidtransService {
  static MidtransSDK? _sdk;

  static Future<void> initialize() async {
    if (_sdk != null) return;

    _sdk = await MidtransSDK.init(
      config: MidtransConfig(
        clientKey: 'Mid-client-3k9tCbureR5DP2tv',
        merchantBaseUrl: 'https://app.sandbox.midtrans.com',
        enableLog: true,
      ),
    );

    _sdk!.setTransactionFinishedCallback((result) {});
  }

  static Future<void> startPayment(String snapToken) async {
    if (_sdk == null) {
      await initialize();
    }

    await _sdk!.startPaymentUiFlow(
      token: snapToken,
    );
  }

  static void dispose() {
    _sdk?.removeTransactionFinishedCallback();
  }
}
