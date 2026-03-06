import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/ambience.dart';

class AmbienceRepository {
  static const _assetPath = 'assets/data/ambiences.json';

  Future<List<Ambience>> loadAmbiences() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => Ambience.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Ambience?> findById(String id) async {
    final ambiences = await loadAmbiences();
    try {
      return ambiences.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
