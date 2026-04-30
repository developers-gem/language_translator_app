import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../service/api_service.dart';
import 'model/profile.dart';

class ProfileController extends GetxController {

  final ApiService _apiService = ApiService();

  // Observables
  var isLoading = true.obs;
  var isPremium = false.obs;
  var userProfile = Rxn<Profile>(); // Rxn allows null initial value

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }

  Future<void> refreshData() async {
    try {
      isLoading(true);

      // 1. Fetch Profile from API
      Profile? profile = await _apiService.fetchProfile();
      userProfile.value = profile;

      // 2. Fetch Subscription from RevenueCat
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      isPremium.value = customerInfo.entitlements.all["premium"]?.isActive ?? false;

    } catch (e) {
      print("Error loading profile: $e");
    } finally {
      isLoading(false);
    }
  }
}