import 'package:farzan_alsadad/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http; // استيراد http
import 'dart:convert'; // لاستخدام json.encode
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart'; // إضافة Firebase Firestore

class OtpPage extends StatefulWidget {
  final String name;
  final String phone;

  const OtpPage({required this.name, required this.phone, super.key});

  @override
  _OtpPageState createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());
  List<TextEditingController> controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  bool isLoading = false;
  final Color accentColor = const Color(0xFF6FD4A5);

  // رابط الخادم الوسيط الخاص بك
  final String baseUrl = 'https://otp-twilio-ser.onrender.com';

  Timer? _timer;
  int _start = 300; // 5 دقائق بالثواني
  bool _canResend = false;

  String get smsCode => controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _start = 300;
    _canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          _timer?.cancel();
          _canResend = true;
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  void _resendOtp() async {
    try {
      // استدعاء الخادم الوسيط لإعادة إرسال الرمز
      final response = await http.post(
        Uri.parse('$baseUrl/start-verification'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'phoneNumber': widget.phone}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم إعادة إرسال الرمز.')));
        _startTimer();
      } else {
        final errorData = json.decode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'فشل إعادة إرسال الرمز: ${errorData['message'] ?? 'خطأ غير معروف'}',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في الاتصال: $e')));
    }
  }

  // دالة لحفظ بيانات العميل في Firestore وإرجاع ID الوثيقة
  Future<String?> _saveClientToFirestore() async {
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;

      // إنشاء وثيقة جديدة في مجموعة clients
      DocumentReference docRef = await firestore.collection('clients').add({
        'name': widget.name,
        'phone': widget.phone,
        'createdAt': FieldValue.serverTimestamp(), // تاريخ الإضافة
        'verified': true, // تم التحقق من الرقم
      });

      print('تم حفظ بيانات العميل بنجاح في Firestore مع ID: ${docRef.id}');
      return docRef.id; // إرجاع ID الوثيقة
    } catch (e) {
      print('خطأ في حفظ البيانات: $e');
      // يمكن إضافة معالجة أخرى للخطأ هنا
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ في حفظ البيانات: $e')));
      return null;
    }
  }

  void verifyOtp() async {
    if (smsCode.length != 6) return;

    setState(() => isLoading = true);

    try {
      // استدعاء الخادم الوسيط للتحقق من الرمز
      final response = await http.post(
        Uri.parse('$baseUrl/check-verification'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'phoneNumber': widget.phone, 'code': smsCode}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          // تم التحقق بنجاح - حفظ البيانات في Firestore والحصول على ID
          String? clientId = await _saveClientToFirestore();

          if (mounted && clientId != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("تم التحقق وحفظ البيانات بنجاح!")),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder:
                    (_) => HomeScreen(
                      clientId: clientId,
                    ), // إرسال ID بدلاً من رقم الهاتف
              ),
            );
          } else if (mounted && clientId == null) {
            // في حالة فشل حفظ البيانات
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("تم التحقق ولكن فشل في حفظ البيانات"),
              ),
            );
            setState(() => isLoading = false);
          }
        } else {
          // فشل التحقق
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  responseData['message'] ??
                      "رمز OTP غير صالح. يرجى المحاولة مرة أخرى.",
                ),
              ),
            );
            setState(() => isLoading = false);
          }
        }
      } else {
        // خطأ من الخادم
        final errorData = json.decode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorData['message'] ?? "حدث خطأ أثناء التحقق"),
            ),
          );
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("حدث خطأ في الاتصال: $e")));
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final code = data?.text?.trim() ?? '';

    if (code.length == 6 && RegExp(r'^\d{6}$').hasMatch(code)) {
      for (int i = 0; i < 6; i++) {
        controllers[i].text = code[i];
      }
      focusNodes[5].unfocus();
      verifyOtp();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرمز غير صالح، يرجى التأكد من أنه مكون من 6 أرقام.'),
        ),
      );
    }
  }

  Widget buildOtpField(int index) {
    return Container(
      width: 45,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: focusNodes[index].hasFocus ? accentColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: Center(
        child: TextField(
          controller: controllers[index],
          focusNode: focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
          ),
          onChanged: (val) {
            if (val.isNotEmpty) {
              if (index < 5) {
                focusNodes[index + 1].requestFocus();
              } else {
                focusNodes[index].unfocus();
                verifyOtp();
              }
            } else if (val.isEmpty && index > 0) {
              focusNodes[index - 1].requestFocus();
            }
          },
          onEditingComplete: () {
            focusNodes[index].unfocus();
          },
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ),
    );
  }

  String _formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("التحقق من رمز OTP"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: accentColor.withOpacity(0.2),
              child: Image.asset('assets/logo.png', width: 80, height: 80),
            ),
            const SizedBox(height: 30),
            const Text(
              "أدخل رمز OTP المرسل إلى",
              style: TextStyle(fontSize: 16, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            Text(
              widget.phone,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              textDirection: TextDirection.ltr,
              children: List.generate(6, (i) => buildOtpField(i)),
            ),
            const SizedBox(height: 20),
            Text(
              'الوقت المتبقي: ${_formatTimer(_start)}',
              style: TextStyle(
                fontSize: 16,
                color: _start < 60 ? Colors.red : Colors.grey,
                fontWeight: _start < 60 ? FontWeight.bold : FontWeight.normal,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            if (_canResend)
              TextButton(
                onPressed: _resendOtp,
                child: Text(
                  "إعادة إرسال رمز OTP",
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              TextButton(
                onPressed: null,
                child: Text(
                  "إعادة إرسال رمز OTP",
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ),
            TextButton(
              onPressed: pasteFromClipboard,
              child: Text(
                "لصق الرمز من الحافظة",
                style: TextStyle(color: accentColor),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : verifyOtp,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: accentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                    isLoading
                        ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        )
                        : const Text(
                          'تحقق',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
