import 'package:flutter/material.dart';

class EcoGuidesDetailsScreen extends StatelessWidget {
  final String activityName;

  const EcoGuidesDetailsScreen({super.key, required this.activityName});

  static final Map<String, Map<String, String>> activityInfo = {
    'Composting': {
      'why':
      'Food waste in landfills releases methane gas, a major contributor to climate change.',
      'how':
      'Composting turns waste into nutrient-rich soil, improving garden health and reducing pollution.',
      'start':
      '1️⃣ Collect food scraps in a bin.\n2️⃣ Mix them with dry leaves or paper regularly.'
    },
    'Carpooling': {
      'why':
      'Car emissions are one of the biggest sources of air pollution and greenhouse gases.',
      'how': 'Carpooling reduces fuel use, cuts emissions, and saves money.',
      'start':
      '1️⃣ Share rides with colleagues.\n2️⃣ Use carpool apps or plan regular routes with friends.'
    },
    'Tree Planting': {
      'why':
      'Deforestation leads to carbon buildup and loss of biodiversity.',
      'how':
      'Trees absorb carbon dioxide and release oxygen, cleaning the air and supporting wildlife.',
      'start':
      '1️⃣ Join local tree drives.\n2️⃣ Plant a tree in your home or community garden.'
    },
    'Recycling Plastic': {
      'why': 'Plastic takes hundreds of years to decompose and harms ocean life.',
      'how': 'Recycling keeps plastic out of landfills and saves resources.',
      'start':
      '1️⃣ Separate recyclable items.\n2️⃣ Drop them at a recycling center regularly.'
    },
    'Saving Water': {
      'why': 'Freshwater is limited, and wasteful use causes shortages.',
      'how':
      'Water conservation keeps natural ecosystems balanced and ensures sustainability.',
      'start':
      '1️⃣ Fix leaks immediately.\n2️⃣ Turn off the tap while brushing or washing dishes.'
    },
    'Using Reusable Bags': {
      'why': 'Plastic bags pollute soil and harm wildlife.',
      'how': 'Reusable bags cut down plastic waste and reduce landfill pressure.',
      'start':
      '1️⃣ Carry cloth bags for shopping.\n2️⃣ Keep one in your backpack or car.'
    },
    'Using Public Transport': {
      'why': 'Private vehicles create traffic and heavy emissions.',
      'how': 'Public transport reduces fuel use and urban pollution.',
      'start':
      '1️⃣ Take buses or trains for daily commutes.\n2️⃣ Plan routes using transport apps.'
    },
    'Switching to LED Lights': {
      'why': 'Old bulbs consume more power and burn out faster.',
      'how': 'LEDs use less energy and last longer, reducing electricity waste.',
      'start':
      '1️⃣ Replace bulbs room by room.\n2️⃣ Choose warm-white LEDs for comfort and efficiency.'
    },
    'Reducing Food Waste': {
      'why':
      'Wasted food means wasted energy, water, and effort in production.',
      'how': 'Reducing food waste lowers methane emissions and saves resources.',
      'start': '1️⃣ Plan meals smartly.\n2️⃣ Store leftovers properly for reuse.'
    },
    'Using Solar Energy': {
      'why':
      'Burning fossil fuels for power increases CO₂ and air pollution.',
      'how':
      'Solar energy is clean and renewable, reducing greenhouse gas emissions.',
      'start': '1️⃣ Install solar panels.\n2️⃣ Use solar lamps or chargers at home.'
    },
    'Avoiding Fast Fashion': {
      'why': 'Fast fashion creates tons of textile waste and pollution.',
      'how':
      'Sustainable clothing reduces waste and supports ethical practices.',
      'start':
      '1️⃣ Buy quality clothes less often.\n2️⃣ Donate or upcycle old garments.'
    },
    'Biking or Walking': {
      'why': 'Short trips by car waste fuel and worsen air quality.',
      'how': 'Biking or walking cuts emissions and boosts your health.',
      'start':
      '1️⃣ Walk to nearby stores.\n2️⃣ Bike for short commutes instead of driving.'
    },
    'Eco-friendly Cleaning': {
      'why': 'Chemical cleaners harm water sources and aquatic life.',
      'how': 'Natural cleaners protect health and the environment.',
      'start':
      '1️⃣ Use vinegar or baking soda mixes.\n2️⃣ Avoid harsh chemical products.'
    },
    'Paperless Lifestyle': {
      'why': 'Paper waste contributes to deforestation.',
      'how':
      'Digital alternatives save trees and reduce energy use in production.',
      'start':
      '1️⃣ Use online notes and receipts.\n2️⃣ Switch to e-billing and digital forms.'
    },
    'Growing Indoor Plants': {
      'why':
      'Urban pollution reduces air quality indoors and outdoors.',
      'how':
      'Plants clean the air and reduce toxins while improving mood.',
      'start':
      '1️⃣ Start with easy plants like aloe vera.\n2️⃣ Water and sun them regularly.'
    },
  };

  @override
  Widget build(BuildContext context) {
    final data = activityInfo[activityName];

    return Scaffold(
      appBar: AppBar(
        title: Text(activityName),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: data == null
          ? const Center(child: Text('Details not available.'))
          : Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _buildSection('🌍 Why it matters', data['why']!),
            _buildSection('🍃 How it helps nature', data['how']!),
            _buildSection('✅ Easy ways to start', data['start']!),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Card(
        color: Colors.green.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green)),
              const SizedBox(height: 10),
              Text(content, style: const TextStyle(fontSize: 16, height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }
}
