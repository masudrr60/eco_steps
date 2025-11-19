import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/app_bottom_navigation.dart';
import 'eco_guides_details_screen.dart';

class EcoGuidesScreen extends StatelessWidget {
  static const String route = '/eco_guides';

  const EcoGuidesScreen({super.key});

  // Simple list of activity names
  final List<String> activities = const [
    'Recycling',
    'Tree Planting',
    'Reusable Bags',
    'Composting',
    'Water Saving',
    'Energy Saving',
    'No Plastic Use',
    'Carpooling',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eco-Friendly Activities'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: activities.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3 / 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          final activity = activities[index];
          return Card(
            color: Colors.green.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 3,
            child: InkWell(
              onTap: () {
                Get.to(() => EcoGuidesDetailsScreen(activityName: activity));
              },
              borderRadius: BorderRadius.circular(15),
              child: Center(
                child: Text(
                  activity,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }
}
