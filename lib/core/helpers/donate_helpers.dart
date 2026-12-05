import 'package:purchases_flutter/purchases_flutter.dart';

const githubSponsorsUrl = 'https://github.com/sponsors/TheMeanCanEHdian';
const koFiUrl = 'https://ko-fi.com/tautulliremote';

Future<void> configurePurchases() async {
  await Purchases.setLogLevel(LogLevel.error);
  // Update to app-specific api keys
  await Purchases.configure(PurchasesConfiguration('WsDdfMkeAPioBSKeFnrlusHzuWOeAOLv'));
}

Future<({CustomerInfo customerInfo, Offerings offerings})> loadDonateData() async {
  return (
    customerInfo: await Purchases.getCustomerInfo(),
    offerings: await Purchases.getOfferings(),
  );
}

Future<bool> isUsAppStorefront() async {
  try {
    return (await Purchases.storefront)?.countryCode == 'USA';
  } catch (_) {
    return false;
  }
}

Future<CustomerInfo> purchaseDonatePackage(CustomerInfo currentInfo, Package package) async {
  if (currentInfo.activeSubscriptions.isNotEmpty) {
    return (await Purchases.purchase(
      PurchaseParams.package(
        package,
        productChangeInfo: StoreProductChangeInfo(currentInfo.activeSubscriptions[0]),
      ),
    )).customerInfo;
  }

  return (await Purchases.purchase(PurchaseParams.package(package))).customerInfo;
}
