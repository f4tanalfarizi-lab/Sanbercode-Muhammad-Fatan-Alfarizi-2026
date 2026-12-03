import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

void openAccount() {
  if (AuthService.to.isLoggedIn.value) {
    Get.bottomSheet(const AccountSheet(), isScrollControlled: true);
  } else {
    Get.toNamed(Routes.LOGIN);
  }
}

class AccountSheet extends StatelessWidget {
  const AccountSheet({super.key});

  void _confirmLogout() {
    Get.defaultDialog(
      title: 'Keluar dari Akun?',
      middleText: 'Kamu perlu masuk lagi untuk melanjutkan pemesanan.',
      textConfirm: 'Ya, Keluar',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      radius: 12,
      onConfirm: () async {
        Get.back();
        Get.back();
        await AuthService.to.logout();
        Get.snackbar(
          'Berhasil Keluar',
          'Sampai jumpa lagi di KicksStore!',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = AuthService.to;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primary,
              child: Text(
                auth.displayName.isEmpty ? '?' : auth.displayName[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              auth.displayName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              auth.currentUserEmail.value,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_user_rounded, size: 14, color: AppColors.success),
                  SizedBox(width: 6),
                  Text(
                    'Terautentikasi Firebase',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
              title: const Text('Riwayat Pesanan'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Get.back();
                Get.toNamed(Routes.ORDERS);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border_rounded, color: AppColors.primary),
              title: const Text('Wishlist Favorit'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Get.back();
                Get.toNamed(Routes.WISHLIST);
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari Akun'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                onPressed: _confirmLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
