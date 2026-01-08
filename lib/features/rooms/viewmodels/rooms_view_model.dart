import 'package:flutter/foundation.dart';
import 'package:tes/data/repositories/room_repository.dart';
import 'package:tes/features/rooms/models/room.dart';

class RoomsViewModel extends ChangeNotifier {
  final RoomRepository _repository;

  RoomsViewModel(this._repository);

  bool _loading = false;
  bool get loading => _loading;

  List<Room> _rooms = [];
  List<Room> get rooms => _rooms;

  String? _error;
  String? get error => _error;

  Future<void> loadRooms() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getRooms();
      _rooms = result;
      if (_rooms.isEmpty) _error = 'Belum ada kamar.';
    } catch (e, st) {
      debugPrint('RoomsViewModel.loadRooms error: $e\n$st');
      _error = 'Gagal memuat data: ${e.toString()}';
      _rooms = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
