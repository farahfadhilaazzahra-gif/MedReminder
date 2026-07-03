import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/obat_cubit.dart';
import '../models/obat.dart';
import '../services/notification_service.dart';

class AddObatPage extends StatefulWidget {
  final Obat? obat;

  const AddObatPage({super.key, this.obat});

  @override
  State<AddObatPage> createState() => _AddObatPageState();
}

class _AddObatPageState extends State<AddObatPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController dosisController = TextEditingController();

  int frequency = 1;

  List<TimeOfDay> reminderTimes = [
    const TimeOfDay(hour: 8, minute: 0),
  ];

  @override
  void initState() {
    super.initState();

    if (widget.obat != null) {
      namaController.text = widget.obat!.namaObat;
      dosisController.text = widget.obat!.dosis;

      try {
        final savedTimes = widget.obat!.waktu.split(',');

        reminderTimes = savedTimes.map((item) {
          final parts = item.trim().split(':');

          return TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }).toList();

        if (reminderTimes.isEmpty) {
          reminderTimes = [
            const TimeOfDay(hour: 8, minute: 0),
          ];
        }

        frequency = reminderTimes.length.clamp(1, 3).toInt();

        reminderTimes = reminderTimes.take(frequency).toList();
      } catch (_) {
        frequency = 1;
        reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
        ];
      }
    }
  }

  Future<void> pickTime(int index) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: reminderTimes[index],
    );

    if (selectedTime != null) {
      setState(() {
        reminderTimes[index] = selectedTime;
      });
    }
  }

  void changeFrequency(int value) {
    setState(() {
      frequency = value;

      if (value == 1) {
        reminderTimes = reminderTimes.take(1).toList();
      }

      if (value == 2) {
        while (reminderTimes.length < 2) {
          reminderTimes.add(
            const TimeOfDay(hour: 20, minute: 0),
          );
        }

        reminderTimes = reminderTimes.take(2).toList();
      }

      if (value == 3) {
        while (reminderTimes.length < 3) {
          if (reminderTimes.length == 1) {
            reminderTimes.add(
              const TimeOfDay(hour: 14, minute: 0),
            );
          } else {
            reminderTimes.add(
              const TimeOfDay(hour: 20, minute: 0),
            );
          }
        }

        reminderTimes = reminderTimes.take(3).toList();
      }
    });
  }

  Future<void> saveData() async {
    if (namaController.text.trim().isEmpty ||
        dosisController.text.trim().isEmpty ||
        reminderTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama obat, dosis, dan waktu minum harus diisi.'),
        ),
      );
      return;
    }

    final waktuObat = reminderTimes.map((time) {
      final jam = time.hour.toString().padLeft(2, '0');
      final menit = time.minute.toString().padLeft(2, '0');

      return '$jam:$menit';
    }).join(', ');

    final obat = Obat(
      id: widget.obat?.id,
      namaObat: namaController.text.trim(),
      dosis: dosisController.text.trim(),
      waktu: waktuObat,
      status: widget.obat?.status ?? 0,
    );

    try {
      await NotificationService.cancelAll();

      if (widget.obat == null) {
        context.read<ObatCubit>().addObat(obat);
      } else {
        context.read<ObatCubit>().updateObat(obat);
      }

      final now = DateTime.now();

      for (int index = 0; index < reminderTimes.length; index++) {
        final time = reminderTimes[index];

        DateTime scheduledTime = DateTime(
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        );

        if (!scheduledTime.isAfter(now)) {
          scheduledTime = scheduledTime.add(
            const Duration(days: 1),
          );
        }

        final notificationId =
            DateTime.now().millisecondsSinceEpoch + (index * 1000);

        await NotificationService.scheduleNotification(
          id: notificationId,
          title: 'Halo! Waktunya Minum Obat',
          body:
              '${namaController.text.trim()} (${dosisController.text.trim()})',
          scheduledTime: scheduledTime,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.obat == null
                ? 'Obat berhasil disimpan.'
                : 'Obat berhasil diperbarui.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan obat: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    dosisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.obat == null ? 'Tambah Obat' : 'Edit Obat'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: namaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Obat',
                  prefixIcon: Icon(Icons.medication),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dosisController,
                decoration: const InputDecoration(
                  labelText: 'Dosis',
                  prefixIcon: Icon(Icons.local_pharmacy),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Frekuensi Minum Obat',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('1× sehari'),
                    selected: frequency == 1,
                    selectedColor: Colors.deepPurple.shade100,
                    onSelected: (_) => changeFrequency(1),
                  ),
                  ChoiceChip(
                    label: const Text('2× sehari'),
                    selected: frequency == 2,
                    selectedColor: Colors.deepPurple.shade100,
                    onSelected: (_) => changeFrequency(2),
                  ),
                  ChoiceChip(
                    label: const Text('3× sehari'),
                    selected: frequency == 3,
                    selectedColor: Colors.deepPurple.shade100,
                    onSelected: (_) => changeFrequency(3),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Atur Waktu Minum Obat',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(reminderTimes.length, (index) {
                final time = reminderTimes[index];

                final jam = time.hour.toString().padLeft(2, '0');
                final menit = time.minute.toString().padLeft(2, '0');

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => pickTime(index),
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        'Waktu ke-${index + 1}: $jam:$menit',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: saveData,
                  child: Text(
                    widget.obat == null ? 'Simpan Obat' : 'Update Obat',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}