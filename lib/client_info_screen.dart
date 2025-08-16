import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http; // استيراد http
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert'; // لاستخدام json.encode

import 'otp_page.dart';

class ClientInfoScreen extends StatefulWidget {
  const ClientInfoScreen({super.key});

  @override
  _ClientInfoScreenState createState() => _ClientInfoScreenState();
}

class _ClientInfoScreenState extends State<ClientInfoScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  String? errorText;

  // رابط الخادم الوسيط الخاص بك
  final String baseUrl = 'https://otp-twilio-ser.onrender.com';

  bool isVerifying = false;

  final Color primaryColor = const Color(0xFF814CAF);
  final Color accentColor = const Color(0xFF6FD4A5);


  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    // أعد تعيين حالة التحقق عند الخروج من الصفحة
    // هذا يضمن إيقاف الدوران إذا غادر المستخدم الصفحة قبل اكتمال العملية
    if (isVerifying) {
      setState(() {
        isVerifying = false;
      });
    }
    super.dispose();
  }


  void validatePhone(String value) {
    final cleanValue = value.replaceAll(RegExp(r'\D'), '');

    if (cleanValue.isEmpty ||
        !cleanValue.startsWith('5') ||
        cleanValue.length != 9) {
      setState(
        () =>
            errorText = 'أدخل رقم جوال سعودي صحيح يبدأ بـ 5 ويتكون من 9 أرقام',
      );
    } else {
      setState(() => errorText = null);
    }
  }

  void submit() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final fullPhone = '+966$phone';

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال الاسم كاملاً.')),
      );
      return;
    }
    if (phone.length != 9 || !phone.startsWith('5')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الرجاء إدخال رقم جوال سعودي صحيح (9 أرقام تبدأ بـ 5).',
          ),
        ),
      );
      return;
    }
    if (errorText != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorText!)));
      return;
    }

    setState(() => isVerifying = true);

    try {
      // استدعاء الخادم الوسيط لبدء عملية التحقق
      final response = await http.post(
        Uri.parse('$baseUrl/start-verification'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'phoneNumber': fullPhone}),
      );

      if (response.statusCode == 200) {
        // إذا تم إرسال الرمز بنجاح، انتقل إلى صفحة OTP
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpPage(name: name, phone: fullPhone),
            ),
          );
        }
      } else {
        // التعامل مع الأخطاء من الخادم
        final errorData = json.decode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'فشل إرسال رمز التحقق: ${errorData['message'] ?? 'خطأ غير معروف'}',
              ),
            ),
          );
          setState(() => isVerifying = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ في الاتصال: $e')));
        setState(() => isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F4FA),
      appBar: AppBar(
        title: const Text("بيانات العميل"),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: accentColor.withOpacity(0.2),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 80,
                        height: 80,
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: nameController,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        labelText: 'الاسم الكامل',
                        labelStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 9,
                      onChanged: validatePhone,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: 'رقم الجوال',
                        labelStyle: const TextStyle(color: Colors.grey),
                        prefixText: '+966 ',
                        prefixStyle: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        errorText: errorText,
                        counterText: '',
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isVerifying ? null : submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child:
                            isVerifying
                                ? const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                )
                                : const Text(
                                  'التالي',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
