import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/tip.dart';


class TipsService {
  Future<List<EcoTip>> loadTips() async {
    final raw = await rootBundle.loadString('assets/tips.json');
    final data = (jsonDecode(raw) as List)
        .map((e) => EcoTip.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return data;
  }
}
