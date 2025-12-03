import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PremiumPaymentScreen extends StatefulWidget {
  @override
  State<PremiumPaymentScreen> createState() => _PremiumPaymentScreenState();
}

class _PremiumPaymentScreenState extends State<PremiumPaymentScreen> {
  double usdPrice = 0.50;
  double sypRate = 15000;
  double get sypPrice => usdPrice * sypRate;

  int userPoints = 100;
  List<String> paymentHistory = [];
  String selectedMethod = '💳 فيزا';

  void refreshExchangeRate() async {
    final url = Uri.parse('https://api.exchangerate-api.com/v4/latest/USD');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final rate = data['rates']['SYP'];

      setState(() {
        sypRate = rate.toDouble();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ تم تحديث سعر الصرف: $rate ل.س')),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ فشل في جلب سعر الصرف')));
    }
  }

  void confirmPayment() {
    if (userPoints < 50) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ لا يوجد نقاط كافية')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تأكيد الدفع'),
        content: Text(
          'هل أنت متأكد أنك تريد الدفع 50 نقطة عبر $selectedMethod؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                userPoints -= 50;
                paymentHistory.add(
                  '✅ ${DateTime.now().toLocal().toString().substring(0, 16)} - $selectedMethod',
                );
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('✅ تم الدفع بنجاح!')));
            },
            child: Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  void showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('مساعدة'),
        content: Text(
          'يمكنك الدفع باستخدام إحدى الوسائل التالية:\n\n'
          '💳 فيزا\n📱 سيريتل كاش\n📱 MTN كاش\n🏦 شام كاش\n\n'
          'إذا واجهت أي مشكلة، تواصل معنا عبر الدعم الفني.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  Widget buildPaymentOption(String label) {
    return RadioListTile(
      title: Text(label),
      value: label,
      groupValue: selectedMethod,
      onChanged: (value) {
        setState(() {
          selectedMethod = value.toString();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الدفع للإعلان المميز'),
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: showHelpDialog,
            tooltip: 'مساعدة',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Icon(Icons.star, size: 48, color: Colors.amber)),
            Center(
              child: Text(
                'ترقية إعلانك ليظهر بشكل مميز',
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 16),
            Text('السعر: \$${usdPrice.toStringAsFixed(2)}'),
            Text('ما يعادله: ${sypPrice.toStringAsFixed(0)} ل.س'),
            TextButton(
              onPressed: refreshExchangeRate,
              child: Text('🔄 تحديث سعر الصرف'),
            ),
            Divider(),
            Text('رصيد نقاطك: $userPoints'),
            Divider(),
            Text('اختر وسيلة الدفع:'),
            buildPaymentOption('💳 فيزا'),
            buildPaymentOption('📱 سيريتل كاش'),
            buildPaymentOption('📱 MTN كاش'),
            buildPaymentOption('🏦 شام كاش'),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: confirmPayment,
                icon: Icon(Icons.payment),
                label: Text('💰 ادفع الآن'),
              ),
            ),
            Divider(height: 40),
            Text(
              '📜 سجل عمليات الدفع:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            if (paymentHistory.isEmpty)
              Text('لا يوجد عمليات بعد.')
            else
              ...paymentHistory.reversed.map(
                (entry) => ListTile(title: Text(entry)),
              ),
          ],
        ),
      ),
    );
  }
}
