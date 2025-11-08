import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:waslaa/core/constant/Colors.dart';
import 'package:waslaa/controller/Home/MyOffersController.dart';
import 'package:waslaa/view/widget/Home/DealCard.dart';
import 'package:waslaa/view/widget/Home/MyofferCard.dart';
import 'package:waslaa/view/widget/Home/SearchBar.dart';

class MyOffersPage extends StatelessWidget {
  MyOffersPage({super.key});

  final MyOffersController offersController = Get.put(MyOffersController());
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: Text(
          "عروضي",
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        if (offersController.isLoading.value) {
          return Center(
            child: SpinKitFadingCircle(
              color: AppColors.primaryColor,
              size: 50.sp,
            ),
          );
        }

        final filteredDeals = offersController.deals.where((deal) {
          final title = deal['title']?.toLowerCase() ?? '';
          final description = deal['description']?.toLowerCase() ?? '';
          return title.contains(searchQuery.value) ||
              description.contains(searchQuery.value);
        }).toList();

        return RefreshIndicator(
          onRefresh: () async {
            await offersController.fetchOffers();
          },
          color: AppColors.primaryColor,
          child: filteredDeals.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 10.h),
                      child: SearchBarWADG(
                        controller: searchController,
                        onChanged: (value) {
                          searchQuery.value = value.trim().toLowerCase();
                        },
                        text: 'ابحث عن العروض',
                      ),
                    ),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text("لا توجد عروض متاحة"),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: EdgeInsets.only(bottom: 10.h),
                  itemCount: filteredDeals.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 15.w, vertical: 10.h),
                        child: SearchBarWADG(
                          controller: searchController,
                          onChanged: (value) {
                            searchQuery.value = value.trim().toLowerCase();
                          },
                          text: 'ابحث عن العروض',
                        ),
                      );
                    }

                    final deal = filteredDeals[index - 1];
                    final project = deal;

                    return MyOfferCard(
                      description: deal['description'] ?? '',
                      cost: deal['cost'] ?? 0,
                      willPay: (deal['will_paid'] is num)
                          ? (deal['will_paid'] as num).toDouble()
                          : 0.0,
                      deadline: deal['deidline'] ?? 0,
                      date: deal['date'] ?? '',
                      titile: deal['deal_name'],
                      onTap: () {
                        Get.toNamed("/AllDelasDetailsPage", arguments: project);
                      },
                    );
                  }),
        );
      }),
    );
  }
}
