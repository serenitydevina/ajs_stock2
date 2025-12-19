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
}
