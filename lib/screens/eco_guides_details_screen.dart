import 'package:flutter/material.dart';

class EcoGuidesDetailsScreen extends StatelessWidget {
  final String activityName;

  const EcoGuidesDetailsScreen({super.key, required this.activityName});

  static final Map<String, Map<String, String>> activityInfo = {
    'Recycling': {
      'why':
      'Recycling reduces the need for extracting new raw materials, saves energy, and prevents environmental damage. It also decreases landfill waste, reducing soil and water pollution.',
      'how':
      'Recycling works by collecting used materials like plastic, paper, glass, or metal and processing them to create new products, supporting a circular economy.',
      'start':
      '1️⃣ Separate your waste into plastic, paper, glass, and metal.'
          '\n2️⃣ Clean and dry plastic containers before recycling.'
          '\n3️⃣  Avoid single-use plastics and choose recyclable items.'
    },
    'Tree Planting': {
      'why':
      'Trees absorb CO₂, release oxygen, improve air quality, prevent soil erosion, and support wildlife. Tree planting is a long-term solution against climate change.',
      'how':
      'Planting trees restores natural ecosystems, reduces heat, creates shade, and improves environmental conditions for future generations.',
      'start':
      '1️⃣ Choose climate-friendly tree species.'
          '\n2️⃣ Plant during morning or late afternoon for better growth.'
          '\n3️⃣ Water regularly in the first 2 months.'
          '\n4️⃣ Protect the sapling with bamboo sticks.'
    },

    'Reusable Bags': {
      'why':
      'Single-use plastics harm oceans, wildlife, and take centuries to decompose. Reusable bags reduce plastic pollution and environmental damage.',
      'how':
      'Switching to cloth, jute, or recycled material bags helps lower daily plastic waste and encourages sustainable habits.',
      'start':
      '1️⃣ Keep reusable bags in your backpack or bike.'
          '\n2️⃣ Carry a foldable bag for sudden shopping.'
          '\n3️⃣ Refuse plastic bags.'
          '\n4️⃣ Clean reusable bags weekly to maintain hygiene.'
    },

    'Composting': {
      'why':
      'Food waste in landfills releases methane, a greenhouse gas far stronger than CO₂. Composting eliminates this pollution and turns waste into useful fertilizer.',
      'how':
      'Composting breaks down organic waste into nutrient-rich soil, improving plant health and promoting sustainable waste management.',
      'start':
      '1️⃣ Collect fruit and vegetable scraps in a bin.'
          '\n2️⃣ Add dry leaves to balance moisture.'
          '\n3️⃣ Mix the compost weekly for airflow.'
          '\n4️⃣ Use finished compost in gardens.'
    },

    'Water Saving': {
      'why':
      'Fresh water is limited. Saving water reduces pressure on reservoirs and groundwater, protects ecosystems, and helps prevent drought.',
      'how':
      'Water saving means reducing unnecessary usage through mindful habits and efficient appliances.',
      'start':
      '1️⃣ Turn off taps while brushing or washing.'
          '\n2️⃣ Fix leaking pipes immediately.'
          '\n3️⃣ Take shorter showers (5–7 minutes).'
          '\n4️⃣ Reuse water for gardening when possible.'
    },

    'Energy Saving': {
      'why':
      'Saving energy lowers carbon emissions from power plants, reduces global warming, and helps cut electricity bills.',
      'how':
      'Energy saving includes efficient appliance use, turning off unused devices, and reducing power consumption.',
      'start':
      '1️⃣ Turn off lights, fans, and chargers when unused.'
          '\n2️⃣ Use LED bulbs instead of incandescent ones.'
          '\n3️⃣ Unplug electronics to prevent phantom energy use.'
    },

    'No Plastic Use': {
      'why':
      'Plastic pollution harms marine life, contaminates food chains, and remains in the environment for hundreds of years.',
      'how':
      'Reducing plastic use by choosing eco-friendly alternatives helps protect ecosystems and human health.',
      'start':
      '1️⃣ Use steel or glass bottles instead of plastic.'
          '\n2️⃣ Avoid plastic straws and cutlery.'
          '\n3️⃣ Choose products with minimal packaging.'
          '\n4️⃣ Switch to bamboo or wooden household items.'
    },

    'Carpooling': {
      'why':
      'Carpooling reduces traffic, saves fuel, decreases air pollution, and lowers noise levels. Fewer cars mean fewer emissions.',
      'how':
      'Sharing rides with friends or coworkers reduces environmental impact and transportation costs.',
      'start':
      '1️⃣ Plan timing with friends or colleagues.'
          '\n2️⃣ Share fuel or fare costs fairly.'
          '\n3️⃣ Use navigation apps for efficient routes.'
          '\n4️⃣ Maintain the car to reduce emissions.'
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
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green)),
              const SizedBox(height: 10),
              Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}
