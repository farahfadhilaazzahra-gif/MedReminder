class Obat {
  int? id;
  String namaObat;
  String dosis;
  String waktu;
  int status;

  Obat({
    this.id,
    required this.namaObat,
    required this.dosis,
    required this.waktu,
    required this.status,
  });

  factory Obat.fromMap(Map<String, dynamic> map) {
    return Obat(
      id: map['id'],
      namaObat: map['nama_obat'],
      dosis: map['dosis'],
      waktu: map['waktu'],
      status: map['status'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_obat': namaObat,
      'dosis': dosis,
      'waktu': waktu,
      'status': status,
    };
  }
}