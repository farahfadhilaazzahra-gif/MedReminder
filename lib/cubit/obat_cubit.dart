import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/obat.dart';
import '../services/db_service.dart';

class ObatCubit extends Cubit<List<Obat>> {
ObatCubit() : super([]);

final DBService db = DBService();

int? currentUserId;

void setUser(int userId) {
currentUserId = userId;
loadObat();
}

Future<void> loadObat() async {
if (currentUserId == null) {
emit([]);
return;
}

final data = await db.getObatByUser(currentUserId!);

final listObat = data.map((item) {
  return Obat.fromMap(item);
}).toList();

emit(listObat);

}

Future<void> addObat(Obat obat) async {
if (currentUserId == null) return;

await db.insertObat(
  namaObat: obat.namaObat,
  dosis: obat.dosis,
  waktu: obat.waktu,
  userId: currentUserId!,
);

await loadObat();

}

Future<void> updateObat(Obat obat) async {
if (obat.id == null) return;

await db.updateObat(
  id: obat.id!,
  namaObat: obat.namaObat,
  dosis: obat.dosis,
  waktu: obat.waktu,
);

await loadObat();

}

Future<void> deleteObat(int id) async {
await db.deleteObat(id);

await loadObat();

}

Future<void> toggleStatus(Obat obat) async {
if (obat.id == null) return;

final newStatus = obat.status == 0 ? 1 : 0;

await db.updateStatus(
  obat.id!,
  newStatus,
);

await loadObat();

}

void clearUser() {
currentUserId = null;
emit([]);
}
}
