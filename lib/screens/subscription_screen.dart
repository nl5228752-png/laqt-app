import 'package:flutter/material.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الباقات وحصص الذكاء الاصطناعي'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Current Plan Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, primaryColor.withOpacity(0.8)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(Icons.workspace_premium_rounded, size: 48, color: Colors.amber),
                  SizedBox(height: 12),
                  Text(
                    'حسابك الحالي: الباقة المجانية (Free)',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'الحصة اليومية: 5 عمليات تحليل وتلخيص بالذكاء الاصطناعي/يومياً (تتجدد تلقائياً)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'اختر الباقة المناسبة لاحتياجاتك:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),

            // Free Plan Card
            _buildPlanCard(
              context: context,
              title: 'الباقة المجانية (Free)',
              price: 'مجاناً للأبد',
              features: [
                'حفظ غير محدود أوفلاين على الجهاز',
                '5 عمليات تلخيص بالذكاء الاصطناعي يومياً',
                'البحث النصي العادي في المحتوى المحفوظ',
                'التصنيف التلقائي الأساسي',
              ],
              isCurrent: true,
              isPro: false,
            ),
            const SizedBox(height: 16),

            // Pro Plan Card
            _buildPlanCard(
              context: context,
              title: 'باقة المحترفين (Pro)',
              price: '\$4.99 / شهرياً',
              features: [
                'تحليل وتلخيص ذكي غير محدود ⚡',
                'البحث الدلالي بالمعنى (Vector Semantic Search)',
                'تفريغ وتحليل التسجيلات الصوتية الطويلة والفيديوهات',
                'مزامنة سحابية مشفرة وفورية عبر كافة أجهزتك',
                'دعم فني وتحديثات نمطية أولوية',
              ],
              isCurrent: false,
              isPro: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required BuildContext context,
    required String title,
    required String price,
    required List<String> features,
    required bool isCurrent,
    required bool isPro,
  }) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Card(
      elevation: isPro ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isPro ? primaryColor : Colors.grey.shade200,
          width: isPro ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isPro ? primaryColor : Colors.black87,
                  ),
                ),
                const Spacer(),
                if (isPro)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('موصى بها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isPro ? primaryColor : Colors.grey.shade700,
              ),
            ),
            const Divider(height: 24),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: isPro ? Colors.green : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        f,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isCurrent
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('سيتم فتح بوابة الدفع الآمنة للتحديث إلى باقة Pro')),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPro ? primaryColor : Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  isCurrent ? 'الباقة الحالية' : 'الترقية إلى باقة Pro ⚡',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
