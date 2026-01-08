import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:tes/features/rooms/models/room.dart';

/// Reads room data from local asset JSON for demo purposes.
class RoomService {
  final String assetPath;

  RoomService({this.assetPath = 'assets/kamar_kost/rooms.json'});

  Future<List<Room>> fetchRooms() async {
    final jsonStr = await rootBundle.loadString(assetPath);
    final list = json.decode(jsonStr) as List<dynamic>;
    return list.map((e) => Room.fromJson(e as Map<String, dynamic>)).toList();
  }
}
