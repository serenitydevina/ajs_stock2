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

  String get value {
    switch (this) {
      case JenisTransaksi.masuk:
        return 'masuk';
      case JenisTransaksi.keluar:
        return 'keluar';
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
