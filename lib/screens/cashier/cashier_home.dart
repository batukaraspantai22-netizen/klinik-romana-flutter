import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database_helper.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';

class CashierHome extends StatefulWidget {
  const CashierHome({super.key});

  @override
  State<CashierHome> createState() => _CashierHomeState();
}

class _CashierHomeState extends State<CashierHome> {
  List<Visit> _readyForBilling = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final visits = await DatabaseHelper.instance.getAllVisits();
    setState(() {
      _readyForBilling = visits.where((v) => v.status == 'CLINICALLY_COMPLETED' || v.status == 'DISPENSED').toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir - Pembayaran'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout()),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _readyForBilling.isEmpty
              ? const Center(child: Text('Tidak ada tagihan menunggu'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _readyForBilling.length,
                  itemBuilder: (context, index) {
                    final visit = _readyForBilling[index];
                    return FutureBuilder<Patient?>(
                      future: DatabaseHelper.instance.getPatientById(visit.patientId),
                      builder: (context, snapshot) {
                        final patient = snapshot.data;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(patient?.name ?? '...'),
                            subtitle: Text('Status: ${visit.status}'),
                            trailing: ElevatedButton(
                              onPressed: () => _processPayment(visit),
                              child: const Text('Bayar'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  Future<void> _processPayment(Visit visit) async {
    final invoiceId = const Uuid().v4();
    const serviceFee = 50000.0;
    double medicineFee = 0;

    final db = await DatabaseHelper.instance.database;
    final prescriptions = await db.query('prescriptions', where: 'visit_id = ?', whereArgs: [visit.id]);
    for (var p in prescriptions) {
      final meds = await db.query('medicines', where: 'id = ?', whereArgs: [p['medicine_id']]);
      if (meds.isNotEmpty) {
        medicineFee += (meds.first['price'] as double) * (p['quantity'] as int);
      }
    }

    final total = serviceFee + medicineFee;

    final invoice = Invoice(
      id: invoiceId,
      visitId: visit.id,
      serviceFee: serviceFee,
      medicineFee: medicineFee,
      total: total,
      status: 'PAID',
      createdAt: DateTime.now(),
    );
    await db.insert('invoices', invoice.toMap());
    await DatabaseHelper.instance.updateVisitStatus(visit.id, 'PAID');

    if (mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pembayaran Berhasil'),
          content: Text('Total: Rp ${total.toStringAsFixed(0)}\nJasa: Rp ${serviceFee.toStringAsFixed(0)}\nObat: Rp ${medicineFee.toStringAsFixed(0)}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          ],
        ),
      );
      _load();
    }
  }
}
