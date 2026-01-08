import 'package:tes/features/rooms/models/room.dart';
import 'package:tes/data/services/room_service.dart';

abstract class RoomRepository {
  Future<List<Room>> getRooms();
}

class RoomRepositoryImpl implements RoomRepository {
  final RoomService _service;

  RoomRepositoryImpl(this._service);

  @override
  Future<List<Room>> getRooms() {
    return _service.fetchRooms();
  }
}
