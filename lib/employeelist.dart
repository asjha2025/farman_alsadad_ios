import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

class EmployeesListScreen extends StatelessWidget {
  final String? documentId;
  final String? clientName;
  final String? clientPhone;
  final String? serviceType;
  final Color primaryColor = Color(0xFF814CAF);
  final Color accentColor = Color(0xFF6FD4A5);

  EmployeesListScreen({
    Key? key,
    this.documentId,
    this.clientName,
    this.clientPhone,
    this.serviceType,
  }) : super(key: key);

  // دالة فتح واتساب مباشرة
  Future<void> _openWhatsApp(
      BuildContext context,
      String phone,
      String message,
      ) async {
    final cleanedPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final fullPhone =
    cleanedPhone.startsWith('966') ? cleanedPhone : '966$cleanedPhone';
    final uri =
        'https://wa.me/$fullPhone?text=${Uri.encodeComponent(message )}';

    if (Platform.isAndroid) {
      try {
        final intent = AndroidIntent(
          action: 'action_view',
          data: uri,
          package: 'com.whatsapp',
        );
        await intent.launch();
      } catch (e) {
        // في حال عدم وجود واتساب، يتم فتح الرابط في المتصفح
        await launchUrl(Uri.parse(uri), mode: LaunchMode.externalApplication);
      }
    } else {
      final url = Uri.parse(uri);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('لا يمكن فتح واتساب أو المتصفح')),
        );
      }
    }
  }

  // دالة إرسال رسالة واتساب مع مربع حوار للتأكيد
  Future<void> sendWhatsAppMessage(
      BuildContext context,
      String employeeId,
      String employeeName,
      String employeePhone,
      ) async {
    // إظهار مربع حوار للتأكيد
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تأكيد الإرسال'),
          content: Text('هل تريد بالتأكيد إرسال تفاصيل العميل إلى $employeeName عبر واتساب؟'),
          actions: <Widget>[
            TextButton(
              child: Text('إلغاء'),
              onPressed: () {
                Navigator.of(context).pop(false); // إغلاق الحوار وإرجاع false
              },
            ),
            TextButton(
              child: Text('موافق'),
              onPressed: () {
                Navigator.of(context).pop(true); // إغلاق الحوار وإرجاع true
              },
            ),
          ],
        );
      },
    );

    // إذا لم يوافق المستخدم، لا تفعل شيئًا
    if (confirm != true) {
      return;
    }

    // إذا وافق المستخدم، استمر في إعداد الرسالة وإرسالها
    String message = '';
    String? currentClientId;
    String? currentClientName;
    String? currentClientPhone;
    String? currentServiceType;

    if (documentId != null) {
      // Load from funding_results
      final doc =
      await FirebaseFirestore.instance
          .collection('funding_results')
          .doc(documentId)
          .get();
      if (!doc.exists) return;
      final data = doc.data()!;

      final clientDoc =
      await FirebaseFirestore.instance
          .collection('clients')
          .doc(data['client_id'])
          .get();
      final client = clientDoc.data();

      currentClientId = data['client_id'];
      currentClientName = client?['name'] ?? 'العميل';
      currentClientPhone = client?['phone'] ?? '---';
      final String sector = data['job_type'] ?? '';
      final String salary = (data['salary'] ?? 0).toString();
      final String obligations = (data['obligations'] ?? 0).toString();
      currentServiceType = data['title'] ?? '';

      final List selectedSources = data['selected_sources'] ?? [];
      List<String> fundingNames = [];

      for (String sourceId in selectedSources) {
        final sourceDoc =
        await FirebaseFirestore.instance
            .collection('funding_sources')
            .doc(sourceId)
            .get();
        if (sourceDoc.exists) {
          fundingNames.add(sourceDoc['name'] ?? 'جهة تمويل');
        }
      }

      final String totalFunding = (data['total_funding'] ?? 0).toString();
      final String totalInstallment =
      (data['total_installment'] ?? 0).toString();
      final String netFunding = (data['net_funding'] ?? 0).toString();

      message =
      "مرحباً،\n"
          "اسم العميل: $currentClientName\n"
          "رقم الجوال: $currentClientPhone\n"
          "جهة العمل: $sector\n"
          "الراتب: $salary ر.س\n"
          "الالتزامات: $obligations ر.س\n"
          "نوع الخدمة: $currentServiceType\n"
          "جهات التمويل: ${fundingNames.join(', ')}\n"
          "إجمالي التمويل: $totalFunding ر.س\n"
          "إجمالي القسط: $totalInstallment ر.س\n"
          "صافي التمويل: $netFunding ر.س";
    } else {
      // Load from passed data directly
      currentClientName = clientName;
      currentClientPhone = clientPhone;
      currentServiceType = serviceType;
      message =
      "مرحباً،\n"
          "اسم العميل: $clientName\n"
          "رقم الجوال: $clientPhone\n"
          "نوع الخدمة: $serviceType";
    }

    // Save the message to Firestore
    await FirebaseFirestore.instance.collection('whatsapp_messages').add({
      'client_id': currentClientId,
      'employee_id': employeeId,
      'message_content': message,
      'timestamp': FieldValue.serverTimestamp(),
      'document_id':
      documentId, // Save funding_results document ID if available
      'client_name_at_send': currentClientName,
      'client_phone_at_send': currentClientPhone,
      'service_type_at_send': currentServiceType,
      'employee_phone_at_send': employeePhone,
      'employee_name_at_send': employeeName,
    });

    // فتح واتساب بعد التأكيد
    _openWhatsApp(context, employeePhone, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('قائمة الاستشاريين'),
        centerTitle: true,
        backgroundColor: accentColor,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
        FirebaseFirestore.instance
            .collection('employees')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final employees = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: employees.length,
            itemBuilder: (context, index) {
              final employeeDoc = employees[index];
              final data = employeeDoc.data() as Map<String, dynamic>;
              final employeeId = employeeDoc.id; // Get employee ID
              final employeeName = data['full_name'] ?? '';
              final employeePhone =
                  data['phone']?.replaceAll('+966 ', '') ?? '';
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primaryColor.withOpacity(0.1),
                    child: Icon(
                      data['gender'] == 'أنثى' ? Icons.female : Icons.male,
                      color: primaryColor,
                    ),
                  ),
                  title: Text(
                    employeeName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    data['phone'] ?? '',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.whatshot, color: Colors.green),
                    onPressed:
                        () => sendWhatsAppMessage(
                      context,
                      employeeId,
                      employeeName,
                      employeePhone,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
