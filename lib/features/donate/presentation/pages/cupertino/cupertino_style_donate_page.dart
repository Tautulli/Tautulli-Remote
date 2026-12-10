import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/helpers/donate_helpers.dart';
import '../../../../../core/helpers/legal_links_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_list_section_heading.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../widgets/cupertino/cupertino_style_donate_heading_card.dart';
import '../../widgets/cupertino/cupertino_style_donate_web_group.dart';

class CupertinoStyleDonatePage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleDonatePage({
    super.key,
    this.showBackButton = false,
    this.previousPageTitle,
  });

  static const routeName = '/donate';

  @override
  Widget build(BuildContext context) {
    return CupertinoStyleDonateView(
      showBackButton: showBackButton,
      previousPageTitle: previousPageTitle,
    );
  }
}

class CupertinoStyleDonateView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleDonateView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleDonateView> createState() => _CupertinoStyleDonateViewState();
}

class _CupertinoStyleDonateViewState extends State<CupertinoStyleDonateView> {
  CustomerInfo? _customerInfo;
  Offerings? _offerings;
  bool _showWebDonations = Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await configurePurchases();

      if (Platform.isIOS) {
        final usStorefront = await isUsAppStorefront();
        if (!mounted) return;
        setState(() => _showWebDonations = usStorefront);
      }

      final result = await loadDonateData();

      if (!mounted) return;

      setState(() {
        _customerInfo = result.customerInfo;
        _offerings = result.offerings;
      });
    } catch (_) {
      Fluttertoast.showToast(
        backgroundColor: CupertinoColors.destructiveRed,
        textColor: CupertinoColors.black,
        toastLength: Toast.LENGTH_LONG,
        msg: LocaleKeys.error_snackbar_message.tr(),
      );
    }
  }

  void _buyProduct(Package package) async {
    try {
      _customerInfo = await purchaseDonatePackage(_customerInfo!, package);

      if (!mounted) return;
      setState(() {});

      Fluttertoast.showToast(
        backgroundColor: CupertinoColors.systemPink,
        textColor: CupertinoColors.black,
        toastLength: Toast.LENGTH_LONG,
        msg: LocaleKeys.donate_thanks_snackbar_message.tr(),
      );
    } on PlatformException catch (e) {
      var errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        // User cancelled
      } else {
        Fluttertoast.showToast(
          backgroundColor: CupertinoColors.destructiveRed,
          textColor: CupertinoColors.black,
          toastLength: Toast.LENGTH_LONG,
          msg: LocaleKeys.error_snackbar_message.tr(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStylePageScaffold(
      showBackButton: widget.showBackButton,
      previousPageTitle: widget.previousPageTitle,
      middle: const Text(LocaleKeys.donate_title).tr(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            const CupertinoStyleDonateHeadingCard(),
            const Gap(8),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (_showWebDonations) const SliverToBoxAdapter(child: CupertinoStyleDonateWebGroup()),
                  if (_offerings == null)
                    const CupertinoStyleSliverFillRemaining(
                      child: Center(
                        child: CupertinoActivityIndicator(),
                      ),
                    )
                  else if (_offerings!.all.isNotEmpty)
                    SliverList.list(
                      children: [
                        CupertinoStyleListSectionHeading(LocaleKeys.donate_onetime_title.tr()),
                        CupertinoStyleListSection(
                          margin: EdgeInsets.zero,
                          children: [
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: const FaIcon(
                                FontAwesomeIcons.iceCream,
                                color: ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_cone_title.tr(),
                              subtitleText: _offerings!
                                  .getOffering('default')!
                                  .getPackage('ice_cream')!
                                  .storeProduct
                                  .priceString,
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('ice_cream')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: const FaIcon(
                                FontAwesomeIcons.pizzaSlice,
                                color: ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_slice_title.tr(),
                              subtitleText: _offerings!
                                  .getOffering('default')!
                                  .getPackage('pizza')!
                                  .storeProduct
                                  .priceString,
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('pizza')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: const FaIcon(
                                FontAwesomeIcons.burger,
                                color: ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_burger_title.tr(),
                              subtitleText: _offerings!
                                  .getOffering('default')!
                                  .getPackage('hamburger')!
                                  .storeProduct
                                  .priceString,
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('hamburger')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: const FaIcon(
                                FontAwesomeIcons.utensils,
                                color: ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_meal_title.tr(),
                              subtitleText: _offerings!
                                  .getOffering('default')!
                                  .getPackage('meal')!
                                  .storeProduct
                                  .priceString,
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('meal')!,
                              ),
                            ),
                          ],
                        ),
                        CupertinoStyleListSectionHeading(LocaleKeys.donate_recurring_title.tr()),
                        CupertinoStyleListSection(
                          margin: EdgeInsets.zero,
                          children: [
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleDollarToSlot,
                                color: _customerInfo!.activeSubscriptions.contains('subscription_tier_1')
                                    ? CupertinoColors.activeGreen
                                    : ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_tip_jar_title.tr(),
                              subtitleText:
                                  '${_offerings!.getOffering('default')!.getPackage('subscription_tier_1')!.storeProduct.priceString}/${LocaleKeys.month.tr()}',
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('subscription_tier_1')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleDollarToSlot,
                                color: _customerInfo!.activeSubscriptions.contains('subscription_tier_2')
                                    ? CupertinoColors.activeGreen
                                    : ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_big_tip_title.tr(),
                              subtitleText:
                                  '${_offerings!.getOffering('default')!.getPackage('subscription_tier_2')!.storeProduct.priceString}/${LocaleKeys.month.tr()}',
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('subscription_tier_2')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleDollarToSlot,
                                color: _customerInfo!.activeSubscriptions.contains('subscription_tier_3')
                                    ? CupertinoColors.activeGreen
                                    : ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_supporter_title.tr(),
                              subtitleText:
                                  '${_offerings!.getOffering('default')!.getPackage('subscription_tier_3')!.storeProduct.priceString}/${LocaleKeys.month.tr()}',
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('subscription_tier_3')!,
                              ),
                            ),
                            CupertinoStyleNotchedCupertinoListTile(
                              leading: FaIcon(
                                FontAwesomeIcons.circleDollarToSlot,
                                color: _customerInfo!.activeSubscriptions.contains('subscription_tier_4')
                                    ? CupertinoColors.activeGreen
                                    : ThemeHelper.cupertinoListTileIconColor,
                                size: 23,
                              ),

                              titleText: LocaleKeys.donate_patron_title.tr(),
                              subtitleText:
                                  '${_offerings!.getOffering('default')!.getPackage('subscription_tier_4')!.storeProduct.priceString}/${LocaleKeys.month.tr()}',
                              onTap: () => _buyProduct(
                                _offerings!.getOffering('default')!.getPackage('subscription_tier_4')!,
                              ),
                            ),
                          ],
                        ),
                        CupertinoButton(
                          child: const Text(
                            LocaleKeys.donate_restore_title,
                            style: TextStyle(color: CupertinoColors.systemGrey2),
                          ).tr(),
                          onPressed: () async {
                            try {
                              CustomerInfo restoredInfo = await Purchases.restorePurchases();
                              if (!mounted) return;
                              setState(() {
                                _customerInfo = restoredInfo;
                              });
                              Fluttertoast.showToast(
                                toastLength: Toast.LENGTH_LONG,
                                msg: LocaleKeys.donate_restored_snackbar_message.tr(),
                              );
                            } on PlatformException catch (_) {
                              Fluttertoast.showToast(
                                backgroundColor: CupertinoColors.destructiveRed,
                                textColor: CupertinoColors.black,
                                toastLength: Toast.LENGTH_LONG,
                                msg: LocaleKeys.error_snackbar_message.tr(),
                              );
                            }
                          },
                        ),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              launchUrlString(
                                mode: LaunchMode.externalApplication,
                                termsOfUseUrl,
                              );
                            },
                            child: const Text(
                              LocaleKeys.terms_of_use_title,
                              style: TextStyle(color: CupertinoColors.systemGrey2),
                            ).tr(),
                          ),
                        ),
                        const Gap(4),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              launchUrlString(
                                mode: LaunchMode.externalApplication,
                                privacyPolicyUrl,
                              );
                            },
                            child: const Text(
                              LocaleKeys.privacy_policy_title,
                              style: TextStyle(color: CupertinoColors.systemGrey2),
                            ).tr(),
                          ),
                        ),
                      ],
                    )
                  else
                    CupertinoStyleSliverFillRemaining(
                      child: CupertinoStyleStatusPage(
                        message: LocaleKeys.donate_load_failed_message.tr(),
                      ),
                    ),
                  SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
