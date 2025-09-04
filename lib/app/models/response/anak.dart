class Anak {
  int? id;
  String? nama;
  String? nik;
  String? alamat;
  int? anakKe;
  String? tanggalLahir;
  String? jenisKelamin;
  String? noKk;
  double? beratLahir;
  double? panjangLahir;
  bool? imd;
  String? namaOrtu;
  String? nikOrtu;
  String? noHpOrtu;
  String? keterangan;

  Anak({
    this.id,
    this.nama,
    this.nik,
    this.alamat,
    this.anakKe,
    this.tanggalLahir,
    this.jenisKelamin,
    this.noKk,
    this.beratLahir,
    this.panjangLahir,
    this.imd,
    this.namaOrtu,
    this.nikOrtu,
    this.noHpOrtu,
    this.keterangan,
  });

  factory Anak.fromJson(Map<String, dynamic> json) {
    final attr = json['attributes'] ?? {};
    return Anak(
      id: json['id'],
      nama: attr['nama'],
      nik: attr['nik'],
      alamat: attr['alamat'],
      anakKe: attr['anak_ke'],
      tanggalLahir: attr['tanggal_lahir'],
      jenisKelamin: attr['jenis_kelamin'],
      noKk: attr['no_kk'],
      beratLahir:
          (attr['berat_lahir'] is num) ? attr['berat_lahir'].toDouble() : null,
      panjangLahir: (attr['panjang_lahir'] is num)
          ? attr['panjang_lahir'].toDouble()
          : null,
      imd: attr['imd'] == true || attr['imd'] == '1',
      namaOrtu: attr['nama_ortu'],
      nikOrtu: attr['nik_ortu'],
      noHpOrtu: attr['no_hp_ortu'],
      keterangan: attr['keterangan'],
    );
  }
}
