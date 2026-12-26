import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context context) {
        return [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Kissan App - Technical Documentation', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                pw.Text('US-11 Implementation', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Paragraph(
            text: 'US-11: Wholesaler Enterprise Profile & Warehouse/Depot Management',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
          ),
          pw.Divider(thickness: 2, color: PdfColors.green800),
          pw.SizedBox(height: 10),

          pw.Header(level: 1, text: '1. Feature Overview'),
          pw.Paragraph(
            text: 'The Wholesaler Enterprise Profile & Warehouse/Depot Management feature (US-11) enables bulk wholesalers to register, manage, and monitor multiple storage facilities and depots. It includes automatic capacity calculation based on confirmed incoming (received) and outgoing (dispatched) stock movements, multi-warehouse capacity allocation, and a real-time summary card integrated into the Wholesaler Dashboard.',
          ),

          pw.Header(level: 1, text: '2. Implemented Folder & File Structure'),
          pw.Paragraph(
            text: 'Following the strict MVVM architecture with Repository and Model pattern, the feature is organized as follows:',
          ),
          pw.Bullet(text: 'lib/features/wholesaler/model/warehouse_model.dart: Represents warehouse records, capacities, and calculations.'),
          pw.Bullet(text: 'lib/features/wholesaler/model/stock_movement_model.dart: Represents receiving and dispatch stock movement records.'),
          pw.Bullet(text: 'lib/features/wholesaler/repository/warehouse_repository.dart: Abstract repository interface.'),
          pw.Bullet(text: 'lib/features/wholesaler/repository/warehouse_repository_impl.dart: Concrete Firestore implementation with transactional confirmation logic.'),
          pw.Bullet(text: 'lib/features/wholesaler/viewmodel/warehouse_viewmodel.dart: ChangeNotifier ViewModel managing state and capacity summaries.'),
          pw.Bullet(text: 'lib/features/wholesaler/screens/warehouse_management_screen.dart: Warehouse list & management UI.'),
          pw.Bullet(text: 'lib/features/wholesaler/screens/add_warehouse_screen.dart: Add / Edit warehouse form screen.'),
          pw.Bullet(text: 'lib/features/wholesaler/screens/warehouse_details_screen.dart: Detailed warehouse breakdown screen.'),
          pw.Bullet(text: 'lib/features/wholesaler/screens/stock_movements_screen.dart: Receiving/dispatch recording and confirmation UI.'),
          pw.Bullet(text: 'lib/features/wholesaler_dashboard/screens/wholesaler_dashboard_screen.dart: Integrated dashboard summary card.'),

          pw.Header(level: 1, text: '3. Database Architecture & Models'),
          pw.Paragraph(
            text: 'Warehouses are stored in the `warehouses` Firestore collection indexed by `wholesalerId`. Stock movements are stored in the `stock_movements` collection linked by `warehouseId`.',
          ),
          pw.Paragraph(
            text: 'Formula for Capacity Calculation:\n• Occupied Capacity = Confirmed Received Quantity − Confirmed Dispatched Quantity\n• Available Capacity = Total Capacity − Occupied Capacity',
          ),

          pw.Header(level: 1, text: '4. Repository & Transactional Safety'),
          pw.Paragraph(
            text: 'Stock confirmation uses atomic Firestore transactions (`_firestore.runTransaction`) to ensure that:\n1. Duplicate confirmations are prevented.\n2. Receiving stock does not exceed available capacity.\n3. Dispatched stock does not exceed occupied capacity.\n4. Warehouse capacity updates and movement status changes occur atomically.',
          ),

          pw.Header(level: 1, text: '5. Navigation & UI Integration'),
          pw.Paragraph(
            text: 'Wholesalers access the feature directly via the Warehouse Overview Card on the Wholesaler Dashboard, leading to the Warehouse List, Add Warehouse form, Details view, and Stock Movement workflow.',
          ),

          pw.Divider(thickness: 1, color: PdfColors.grey400),
          pw.Paragraph(
            text: 'Generated successfully for Kissan App development team.',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ];
      },
    ),
  );

  final dir = Directory('docs');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  final file = File('docs/US-11_Warehouse_Management_Code_Explanation.pdf');
  await file.writeAsBytes(await pdf.save());
  print('PDF generated successfully at ${file.path}');
}
