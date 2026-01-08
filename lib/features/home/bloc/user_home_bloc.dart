import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tes/shared/models/announcement.dart';
import 'package:tes/shared/models/bill.dart';
import 'package:tes/shared/models/room.dart';
import 'package:tes/shared/services/auth_service.dart';
import 'package:tes/shared/services/dummy_service.dart';
import 'package:tes/shared/services/locator.dart';

part 'user_home_event.dart';
part 'user_home_state.dart';
part 'user_home_bloc.freezed.dart';

/// BLoC ini mengelola state untuk halaman utama pengguna (baik penghuni maupun tamu).
class UserHomeBloc extends Bloc<UserHomeEvent, UserHomeState> {
  final AuthService _authService = getIt<AuthService>();
  final DummyService _dummyService = getIt<DummyService>();

  UserHomeBloc() : super(const UserHomeState.initial()) {
    on<LoadUserHomeData>(_onLoadData);
  }

  /// Menangani event untuk memuat data yang relevan untuk halaman utama pengguna.
  Future<void> _onLoadData(
    LoadUserHomeData event,
    Emitter<UserHomeState> emit,
  ) async {
    emit(const UserHomeState.loading());
    try {
      final user = _authService.currentUser;
      if (user == null) {
        // Treat as guest: load announcements and show all rooms instead of error.
        final announcements = _dummyService.getLatestAnnouncements();
        final latestAnnouncement = announcements.isNotEmpty
            ? announcements.first
            : null;
        final allRooms = _dummyService.rooms;
        emit(
          UserHomeState.loaded(
            isTenant: false,
            latestAnnouncement: latestAnnouncement,
            userRoom: null,
            latestBill: null,
            allRooms: allRooms,
          ),
        );
        return;
      }

      // Ambil data umum seperti pengumuman terbaru.
      final announcements = _dummyService.getLatestAnnouncements();
      final latestAnnouncement = announcements.isNotEmpty
          ? announcements.first
          : null;

      // Tentukan apakah pengguna adalah seorang penghuni (tenant) atau hanya tamu.
      final bool isTenant = user.roomId != null;
      Room? userRoom;
      Bill? latestBill;
      List<Room> allRooms = [];

      // Muat data yang berbeda berdasarkan peran pengguna.
      if (isTenant) {
        // Jika penghuni, muat data kamar dan tagihan spesifik mereka.
        userRoom = _dummyService.findRoom(user.roomId!);
        latestBill = _dummyService.getLatestBillForUser(user.id);
      } else {
        // Jika tamu, muat daftar semua kamar yang tersedia.
        allRooms = _dummyService.rooms;
      }

      // Kirim state `loaded` dengan data yang sesuai.
      emit(
        UserHomeState.loaded(
          isTenant: isTenant,
          latestAnnouncement: latestAnnouncement,
          userRoom: userRoom,
          latestBill: latestBill,
          allRooms: allRooms,
        ),
      );
    } catch (e) {
      emit(UserHomeState.error('Gagal memuat data: ${e.toString()}'));
    }
  }
}
