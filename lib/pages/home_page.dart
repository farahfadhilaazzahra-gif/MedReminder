import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/obat_cubit.dart';
import '../models/obat.dart';
import '../services/notification_service.dart';
import '../services/session_service.dart';
import 'add_obat_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final userId = await SessionService.getUserId();

    if (!mounted) return;

    if (userId != null) {
      context.read<ObatCubit>().setUser(userId);
    }
  }

  Future<void> logout() async {
    await SessionService.clearUser();

    if (!mounted) return;

    context.read<ObatCubit>().clearUser();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  Future<void> openAddObatPage({Obat? obat}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddObatPage(obat: obat),
      ),
    );

    if (!mounted) return;

    await context.read<ObatCubit>().loadObat();
  }

  Future<void> deleteObat(Obat obat) async {
    if (obat.id == null) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Obat'),
          content: Text(
            'Apakah Anda yakin ingin menghapus ${obat.namaObat}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await context.read<ObatCubit>().deleteObat(obat.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${obat.namaObat} berhasil dihapus.'),
      ),
    );
  }

  Future<void> toggleStatus(Obat obat) async {
    await context.read<ObatCubit>().toggleStatus(obat);

    if (!mounted) return;

    final message = obat.status == 0
        ? '${obat.namaObat} ditandai sudah diminum.'
        : '${obat.namaObat} ditandai belum diminum.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> showTestNotification() async {
    await NotificationService.showInstantNotification(
      title: 'Reminder Obat',
      body: 'Halo! Jangan Lupa Minum Obatmu Ya!',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifikasi percobaan dikirim.'),
      ),
    );
  }

  String getFrequencyText(String waktu) {
    final jumlahWaktu = waktu
        .split(',')
        .where((item) => item.trim().isNotEmpty)
        .length;

    if (jumlahWaktu <= 1) {
      return '1× sehari';
    }

    return '$jumlahWaktu× sehari';
  }

  String getFormattedWaktu(String waktu) {
    return waktu
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FF),
      appBar: AppBar(
        title: const Text('MedReminder'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF6A5AE0),
                  Color(0xFF8E78FF),
                ],
              ),
            ),
            child: BlocBuilder<ObatCubit, List<Obat>>(
              builder: (context, listObat) {
                final sudahDiminum =
                    listObat.where((obat) => obat.status == 1).length;

                final belumDiminum =
                    listObat.where((obat) => obat.status == 0).length;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem(
                      'Total',
                      listObat.length,
                      Icons.medication,
                    ),
                    _statItem(
                      'Sudah',
                      sudahDiminum,
                      Icons.check_circle,
                    ),
                    _statItem(
                      'Belum',
                      belumDiminum,
                      Icons.access_time,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BlocBuilder<ObatCubit, List<Obat>>(
              builder: (context, listObat) {
                if (listObat.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada obat yang ditambahkan',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await context.read<ObatCubit>().loadObat();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: listObat.length,
                    itemBuilder: (context, index) {
                      final obat = listObat[index];
                      final sudahDiminum = obat.status == 1;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border(
                            left: BorderSide(
                              color: sudahDiminum
                                  ? Colors.green
                                  : Colors.deepPurple,
                              width: 5,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          obat.namaObat,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: sudahDiminum
                                              ? Colors.green.shade50
                                              : Colors.deepPurple.shade50,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          sudahDiminum
                                              ? 'Sudah diminum'
                                              : 'Belum diminum',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: sudahDiminum
                                                ? Colors.green.shade700
                                                : Colors.deepPurple,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    obat.dosis,
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.repeat,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Frekuensi: ${getFrequencyText(obat.waktu)}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          'Waktu: ${getFormattedWaktu(obat.waktu)}',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: sudahDiminum
                                      ? 'Tandai belum diminum'
                                      : 'Tandai sudah diminum',
                                  onPressed: () => toggleStatus(obat),
                                  icon: Icon(
                                    sudahDiminum
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: sudahDiminum
                                        ? Colors.green
                                        : Colors.deepPurple,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit obat',
                                  onPressed: () {
                                    openAddObatPage(obat: obat);
                                  },
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Hapus obat',
                                  onPressed: () {
                                    deleteObat(obat);
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'notif',
            backgroundColor: Colors.orange,
            tooltip: 'Tes Notifikasi',
            onPressed: showTestNotification,
            child: const Icon(Icons.notifications),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add',
            backgroundColor: Colors.deepPurple,
            tooltip: 'Tambah Obat',
            onPressed: () {
              openAddObatPage();
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _statItem(
    String title,
    int count,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
        ),
        const SizedBox(height: 5),
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}