enum JenisTransaksi {
  masuk,
  keluar,
}

extension JenisTransaksiLabel on JenisTransaksi {
  String get label {
    switch (this) {
      case JenisTransaksi.masuk:
        return 'Barang Masuk';
      case JenisTransaksi.keluar:
        return 'Barang Keluar';
    }
  }
  String get kode{
    switch (this) {
      case JenisTransaksi.masuk:
        return 'IN';
      case JenisTransaksi.keluar:
        return 'OUT';
    }
  }
}
