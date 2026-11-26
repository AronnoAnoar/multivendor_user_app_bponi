
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:foodeshibd_multivendor/common/widgets/no_internet_screen_widget.dart';
import 'package:foodeshibd_multivendor/features/auth/controllers/auth_controller.dart';
import 'package:foodeshibd_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:foodeshibd_multivendor/features/notification/domain/models/notification_body_model.dart';
import 'package:foodeshibd_multivendor/features/splash/controllers/splash_controller.dart';
import 'package:foodeshibd_multivendor/features/splash/domain/models/deep_link_body.dart';
import 'package:foodeshibd_multivendor/helper/address_helper.dart';
import 'package:foodeshibd_multivendor/util/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  final NotificationBodyModel? notificationBody;
  final DeepLinkBody? linkBody;

  const SplashScreen({
    super.key,
    required this.notificationBody,
    required this.linkBody,
  });

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final GlobalKey<ScaffoldState> _globalKey =
  GlobalKey<ScaffoldState>();

  StreamSubscription<List<ConnectivityResult>>?
  _onConnectivityChanged;

  bool _firstTime = true;

  static const Color _splashBackgroundColor =
  Color(0xFFE64D21);

  @override
  void initState() {
    super.initState();

    _onConnectivityChanged =
        Connectivity().onConnectivityChanged.listen(
              (List<ConnectivityResult> result) {
            final bool isConnected =
                result.contains(ConnectivityResult.wifi) ||
                    result.contains(ConnectivityResult.mobile) ||
                    result.contains(ConnectivityResult.ethernet);

            if (!_firstTime && mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    backgroundColor:
                    isConnected ? Colors.green : Colors.red,
                    duration: Duration(
                      seconds: isConnected ? 3 : 6000,
                    ),
                    content: Text(
                      isConnected
                          ? 'connected'.tr
                          : 'no_connection'.tr,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );

              if (isConnected) {
                _route();
              } else {
                Get.to(() => const NoInternetScreen());
              }
            }

            _firstTime = false;
          },
        );

    Get.find<SplashController>().initSharedData();

    final address = AddressHelper.getAddressFromSharedPref();

    if (address != null &&
        (address.zoneIds == null || address.zoneData == null)) {
      AddressHelper.clearAddressFromSharedPref();
    }

    final authController = Get.find<AuthController>();

    if (authController.isGuestLoggedIn() ||
        authController.isLoggedIn()) {
      Get.find<CartController>().getCartDataOnline();
    }

    _route();
  }

  @override
  void dispose() {
    _onConnectivityChanged?.cancel();
    super.dispose();
  }

  void _route() {
    Get.find<SplashController>().getConfigData(
      handleMaintenanceMode: false,
      notificationBody: widget.notificationBody,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _globalKey,
      backgroundColor: _splashBackgroundColor,
      body: GetBuilder<SplashController>(
        builder: (splashController) {
          if (!splashController.hasConnection) {
            return NoInternetScreen(
              child: SplashScreen(
                notificationBody: widget.notificationBody,
                linkBody: widget.linkBody,
              ),
            );
          }

          return Container(
            color: _splashBackgroundColor,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Center logo and brand name
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              Images.logo,
                              width: 100,
                              height: 100,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(height: 8),

                            Image.asset(
                              Images.logoName,
                              width: 155,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),

                      // Bottom tagline
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 42,
                        child: const Text(
                          'Everything you need,\nbrought closer.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
