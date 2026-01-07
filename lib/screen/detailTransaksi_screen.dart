import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/screen/detail_info_transaksi_screen.dart';
import 'package:ajs_stock2/screen/tambahTransaksiKeluar_screen.dart';
import 'package:ajs_stock2/screen/tambahTransaksiMasuk_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class DetailTransaksiScreen extends StatefulWidget {
  final String role;

  const DetailTransaksiScreen({super.key, required this.role});

  @override
  State<DetailTransaksiScreen> createState() => _DetailTransaksiScreenState();
}

class _DetailTransaksiScreenState extends State<DetailTransaksiScreen> {
  JenisTransaksi? tempSelectedJenis;
  DateTime? tempStartDate;
  DateTime? tempEndDate;

  JenisTransaksi? selectedJenis;
  DateTime? startDate;
  DateTime? endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Transaksi', style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          /// ================= FILTER (SCROLL) =================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // DropdownButtonFormField2<JenisTransaksi?>(
                  //   value: tempSelectedJenis,
                  //   isExpanded: true,
                  //   dropdownStyleData: const DropdownStyleData(
                  //     maxHeight: 250,
                  //     useRootNavigator: true,
                  //     useSafeArea: true,
                  //     //direction: DropdownDirection.textDirection,
                  //   ),
                  //   decoration: const InputDecoration(
                  //     border: OutlineInputBorder(),
                  //   ),
                  //   items: [
                  //     const DropdownMenuItem(
                  //       value: null,
                  //       child: Text('Semua'),
                  //     ),
                  //     ...JenisTransaksi.values.map(
                  //       (e) => DropdownMenuItem(
                  //         value: e,
                  //         child: Text(e.label),
                  //       ),
                  //     ),
                  //   ],
                  //   onChanged: (value) {
                  //     setState(() => tempSelectedJenis = value);
                  //   },
                  // ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.filter_list),
                    label:  Text(tempSelectedJenis?.label ?? 'Semua'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:const Color.fromRGBO(193, 18, 31, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final result =
                          await showModalBottomSheet<JenisTransaksi?>(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) {
                              return SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      title: const Text('Semua'),
                                      onTap: () => Navigator.pop(context, null),
                                    ),
                                    ...JenisTransaksi.values.map(
                                      (e) => ListTile(
                                        title: Text(e.label),
                                        onTap: () => Navigator.pop(context, e),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );

                      if (result != null || result == null) {
                        setState(() => tempSelectedJenis = result);
                      }
                    },
                    //child: Text(tempSelectedJenis?.label ?? 'Semua'),
                  ),

                  const SizedBox(height: 8),

                  /// FILTER TANGGAL
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(193, 18, 31, 1),
                            // shape: RoundedRectangleBorder(
                            //   borderRadius: BorderRadius.circular(8),
                            // ),
                            minimumSize: const Size(double.infinity, 48),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: tempStartDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => tempStartDate = picked);
                            }
                          },
                          child: Text(
                            tempStartDate == null
                                ? 'Tanggal Awal'
                                : formatDate(tempStartDate!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(193, 18, 31, 1),
                            // shape: RoundedRectangleBorder(
                            //   borderRadius: BorderRadius.circular(8),
                            // ),
                            minimumSize: const Size(double.infinity, 48),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: tempEndDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() => tempEndDate = picked);
                            }
                          },
                          child: Text(
                            tempEndDate == null
                                ? 'Tanggal Akhir'
                                : formatDate(tempEndDate!),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(193, 18, 31, 1),
                            // shape: RoundedRectangleBorder(
                            //   borderRadius: BorderRadius.circular(8),
                            // ),
                            minimumSize: const Size(double.infinity, 48),
                            foregroundColor: Colors.white,
                          ),
                    onPressed: () {
                      if (tempStartDate != null &&
                          tempEndDate != null &&
                          tempStartDate!.isAfter(tempEndDate!)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Tanggal awal tidak boleh lebih besar',
                            ),
                          ),
                        );
                        return;
                      }

                      setState(() {
                        selectedJenis = tempSelectedJenis;
                        startDate = tempStartDate;
                        endDate = tempEndDate;
                      });
                    },
                    child: const Text('Cari'),
                  ),

                  TextButton(
                    onPressed: () {
                      setState(() {
                        tempSelectedJenis = null;
                        tempStartDate = null;
                        tempEndDate = null;
                        selectedJenis = null;
                        startDate = null;
                        endDate = null;
                      });
                    },
                    child: const Text('Reset Filter', style: TextStyle(color: Colors.black),),
                  ),
                ],
              ),
            ),
          ),

          /// ================= LIST TRANSAKSI =================
          StreamBuilder<QuerySnapshot>(
            stream: buildQuery().snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(child: Text('Tidak ada transaksi')),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final Timestamp ts = data['tanggalTransaksi'] as Timestamp;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ListTile(
                      title: Text(data['kode'] ?? ''),
                      subtitle: Text(formatTimestamp(ts)),
                      tileColor:
                          data['jenisTransaksi'] == 'masuk'
                              ? const Color.fromRGBO(102, 155, 188, 1)
                              : const Color.fromRGBO(193, 18, 31, 1),
                      titleTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      subtitleTextStyle: const TextStyle(color: Colors.white),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => DetailInfoTransaksiScreen(
                                  transaksi: Transaksi.fromDocument(
                                    docs[index],
                                  ),
                                  role: widget.role,
                                ),
                          ),
                        );
                      },
                    ),
                  );
                }, childCount: docs.length),
              );
            },
          ),
        ],
      ),
      floatingActionButton: widget.role == 'pimpinan' || widget.role == 'admin' ? buildSpeedDial() : null,
    );
  }

  /// ================= QUERY =================
  Query buildQuery() {
    Query query = FirebaseFirestore.instance
        .collection('Transaksi')
        .orderBy('tanggalTransaksi', descending: true);

    if (selectedJenis != null) {
      query = query.where('jenisTransaksi', isEqualTo: selectedJenis!.value);
    }

    if (startDate != null) {
      query = query.where(
        'tanggalTransaksi',
        isGreaterThanOrEqualTo: Timestamp.fromDate(
          DateTime(startDate!.year, startDate!.month, startDate!.day),
        ),
      );
    }

    if (endDate != null) {
      query = query.where(
        'tanggalTransaksi',
        isLessThanOrEqualTo: Timestamp.fromDate(
          DateTime(endDate!.year, endDate!.month, endDate!.day, 23, 59, 59),
        ),
      );
    }

    return query;
  }

  /// ================= FORMAT =================
  String formatTimestamp(Timestamp timestamp) {
    return formatDate(timestamp.toDate());
  }

  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// ================= SPEED DIAL =================
  SpeedDial buildSpeedDial() {
    return SpeedDial(
      icon: Icons.settings,
      activeIcon: Icons.close,
      backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
      foregroundColor: Colors.white,
      children: [
        SpeedDialChild(
          child: const Icon(Icons.inbox, color: Colors.white),
          backgroundColor: const Color.fromRGBO(193, 18, 31, 1),
          label: 'Barang Masuk',
          labelBackgroundColor: const Color.fromRGBO(193, 18, 31, 1),
          labelStyle: const TextStyle(color: Colors.white),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TambahTransaksiMasukScreen()),
            );
          },
        ),
        SpeedDialChild(
          child: const Icon(Icons.outbox, color: Colors.white),
          backgroundColor: const Color.fromRGBO(193, 18, 31, 1),
          labelBackgroundColor: const Color.fromRGBO(193, 18, 31, 1),
          label: 'Barang Keluar',
          labelStyle: const TextStyle(color: Colors.white),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TambahtransaksikeluarScreen()),
            );
          },
        ),
      ],
    );
  }
}
