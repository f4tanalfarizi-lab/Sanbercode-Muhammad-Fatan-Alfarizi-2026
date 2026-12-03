import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/data/models/order_model.dart';

class OrdersController extends GetxController {
  final List<String> filterTabs = const ['Semua', 'Diproses', 'Dikirim', 'Selesai'];

  final orders = <OrderModel>[].obs;
  final selectedTab = 0.obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  List<OrderModel> get filteredOrders {
    final tab = filterTabs[selectedTab.value];
    if (tab == 'Semua') return orders.toList();
    return orders.where((order) => order.status == tab).toList();
  }

  @override
  void onInit() {
    super.onInit();
    initOrderStream();
    ever(AuthService.to.currentUserId, (_) => initOrderStream());
  }

  void selectTab(int index) => selectedTab.value = index;

  void initOrderStream() {
    _ordersSubscription?.cancel();
    orders.clear();
    errorMessage.value = '';

    final userId = AuthService.to.currentUserId.value;
    if (userId.isEmpty) {
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    _ordersSubscription = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen(
          (snapshot) {
            final fetched = snapshot.docs
                .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
                .toList();
            fetched.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            orders.assignAll(fetched);
            isLoading.value = false;
          },
          onError: (_) {
            errorMessage.value = 'Gagal memuat riwayat pesanan. Periksa koneksi internetmu.';
            isLoading.value = false;
          },
        );
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
