import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:tes/features/home/rent_options_dialog.dart';
import 'package:tes/shared/models/room.dart';
import 'package:tes/shared/services/auth_service.dart';
import 'package:tes/shared/services/dummy_service.dart';
import 'package:tes/shared/services/locator.dart';

class RoomDetailScreen extends StatefulWidget {
  final Room room;

  const RoomDetailScreen({super.key, required this.room});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  late Room _currentRoom;
  // Mengambil instance service dari GetIt
  final DummyService _dummyService = getIt<DummyService>();
  final AuthService _authService = getIt<AuthService>();

  @override
  void initState() {
    super.initState();
    _currentRoom = widget.room;
  }

  String _formatCurrency(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  Future<void> _showRentDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => RentOptionsDialog(room: _currentRoom),
    );

    if (result == true && mounted) {
      // Menggunakan instance service
      final updatedRoom = _dummyService.findRoom(_currentRoom.code);
      if (updatedRoom != null) {
        setState(() {
          _currentRoom = updatedRoom;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan instance service
    final bool isAdmin = _authService.currentUser?.role == 'admin';
    final bool isOccupied = _currentRoom.tenantName != null;
    final bool isAvailable = _currentRoom.status == 'Kosong';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Stack(
                children: [
                  // Shadow text for better readability
                  Text(
                    'Kamar ${_currentRoom.code}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: Colors.black54,
                      height: 1.1,
                    ),
                  ),
                  // Main text with bright color
                  Text(
                    'Kamar ${_currentRoom.code}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: Colors.white,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: const Offset(0, 2),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              background: Hero(
                tag: 'room-image-${_currentRoom.code}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      _currentRoom.imageUrls.isNotEmpty
                          ? _currentRoom.imageUrls.first
                          : 'assets/logo/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.broken_image,
                          size: 64,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    // Gradient overlay for better text readability
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.6),
                          ],
                          stops: const [0.0, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    [
                          _buildSectionHeader('Detail Kamar'),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  Icons.aspect_ratio_outlined,
                                  'Ukuran',
                                  _currentRoom.dimensions,
                                ),
                                _buildInfoTile(
                                  Icons.paid_outlined,
                                  'Harga Sewa',
                                  _formatCurrency(_currentRoom.totalPrice),
                                ),
                                _buildInfoTile(
                                  Icons.event_available_outlined,
                                  'Status',
                                  _currentRoom.status,
                                  valueColor: isAvailable
                                      ? Colors.green.shade500
                                      : Colors.red.shade500,
                                ),
                              ],
                            ),
                          ),

                          if (isAdmin && isOccupied)
                            _buildSectionHeader('Detail Penghuni'),
                          if (isAdmin && isOccupied)
                            Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  _buildInfoTile(
                                    Icons.person_outline,
                                    'Nama',
                                    _currentRoom.tenantName!,
                                  ),
                                  _buildInfoTile(
                                    Icons.home_outlined,
                                    'Alamat Asal',
                                    _currentRoom.tenantAddress ?? 'N/A',
                                  ),
                                  _buildInfoTile(
                                    Icons.phone_outlined,
                                    'No. Telepon',
                                    _currentRoom.tenantPhone ?? 'N/A',
                                  ),
                                  _buildInfoTile(
                                    Icons.date_range_outlined,
                                    'Mulai Sewa',
                                    _currentRoom.rentStartDate ?? 'N/A',
                                  ),
                                ],
                              ),
                            ),

                          _buildSectionHeader('Fasilitas'),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  Icons.wifi,
                                  'Wi-Fi',
                                  _formatCurrency(_currentRoom.wifi),
                                ),
                                _buildInfoTile(
                                  Icons.water_drop_outlined,
                                  'Air',
                                  _formatCurrency(_currentRoom.water),
                                ),
                                _buildInfoTile(
                                  Icons.electrical_services_outlined,
                                  'Listrik',
                                  _formatCurrency(_currentRoom.electricity),
                                ),
                                if (_currentRoom.acCost > 0)
                                  _buildInfoTile(
                                    Icons.ac_unit,
                                    'AC',
                                    _formatCurrency(_currentRoom.acCost),
                                  ),
                                _buildInfoTile(
                                  Icons.bed_outlined,
                                  'Jumlah Kasur',
                                  _currentRoom.jumlahKasur.toString(),
                                ),
                                _buildInfoTile(
                                  Icons.chair_alt_outlined,
                                  'Furnitur',
                                  _currentRoom.isFurnished
                                      ? 'Ada'
                                      : 'Tidak Ada',
                                ),
                                if (_currentRoom.fasilitasTambahan != null &&
                                    _currentRoom.fasilitasTambahan!.isNotEmpty)
                                  _buildInfoTile(
                                    Icons.extension_outlined,
                                    'Fasilitas Tambahan',
                                    _currentRoom.fasilitasTambahan!,
                                  ),
                              ],
                            ),
                          ),
                        ]
                        .animate(interval: 100.ms)
                        .fade(duration: 300.ms)
                        .slideY(begin: 0.2, end: 0),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: (isAvailable && !isAdmin)
          ? Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: _showRentDialog,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Sewa Kamar Ini',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    IconData icon,
    String title,
    String value, {
    Color? valueColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: colorScheme.surface,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
