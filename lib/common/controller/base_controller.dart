import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:untitled/common/extensions/font_extension.dart';
import 'package:untitled/screens/sheets/confirmation_sheet.dart';
import 'package:untitled/utilities/const.dart';
import 'package:url_launcher/url_launcher.dart';

class BaseController extends GetxController {
  static var share = BaseController();
  RxBool isLoading = false.obs;

  void startLoading() {
    if (Get.isDialogOpen == true) return; // prevent multiple loaders
    isLoading.value = true;
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(color: cPrimary),
      ),
      barrierDismissible: false,
    );
  }

  void stopLoading() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    isLoading.value = false;
  }

  void materialSnackBar(
    String title, {
    SnackBarType type = SnackBarType.info,
    String? message,
    Function()? onCompletion,
  }) {
    if (Get.context == null) return;

    var color = type == SnackBarType.success ? cGreen : (type == SnackBarType.error ? cRed : cBlack);

    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        content: Text(
          title.tr,
          style: MyTextStyle.gilroySemiBold(size: 15, color: cWhite),
        ),
        backgroundColor: color,
        duration: const Duration(milliseconds: 2500),
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }

  void showSnackBar(
    String title, {
    SnackBarType type = SnackBarType.info,
    String? message,
    Function()? onCompletion,
  }) {
    materialSnackBar(title, type: type, message: message, onCompletion: onCompletion);
  }

  void showConfirmationSheet({
    required desc,
    required buttonTitle,
    required onTap,
  }) {
    Get.bottomSheet(
      ConfirmationSheet(
        desc: desc,
        buttonTitle: buttonTitle,
        onTap: onTap,
      ),
      isScrollControlled: true,
    );
  }

  void handleURL({required String url}) async {
    var urlString = url;
    if (!urlString.startsWith('http')) {
      urlString = 'https://$urlString';
    }
    final Uri uri = Uri.parse(urlString);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $uri');
    }
  }

  Future<String> getPath() async {
    Directory? directory = await (Platform.isAndroid ? getExternalStorageDirectory() : getApplicationDocumentsDirectory());
    return directory?.path ?? '';
  }
}

enum SnackBarType { info, error, success }
