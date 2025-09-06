import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Map<String, dynamic>? school;
  Map<String, dynamic>? report;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }
Future<void> _logout() async {
  await Supabase.instance.client.auth.signOut();
  if (mounted) {
    Navigator.pushReplacementNamed(context, '/login'); // نرجع لصفحة تسجيل الدخول
  }
}


  Future<void> _loadData() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        setState(() {
          error = "لم يتم تسجيل الدخول";
          loading = false;
        });
        return;
      }

      final schoolData = await Supabase.instance.client
          .from('schools')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final reportData = await Supabase.instance.client
          .from('school_reports')
          .select()
          .eq('school_id', user.id)
          .maybeSingle();

      setState(() {
        school = schoolData;
        report = reportData;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = "حدث خطأ أثناء تحميل البيانات";
        loading = false;
      });
    }
  }

  Widget _buildCard(IconData icon, String title, String value, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withOpacity(0.13),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title,
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
                fontWeight: FontWeight.w600)),
        trailing: Text(value,
            style: TextStyle(
                fontSize: 18,
                color: color,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo')),
      ),
    );
  }

  Widget _buildStudentsChart() {
    final active = report!['active_students'] ?? 0;
    final inactive = report!['inactive_students'] ?? 0;
    final graduates = report!['graduates'] ?? 0;
    final withdrawn = report!['withdrawn'] ?? 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text("📊 توزيع الطلاب",
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor)),
            const SizedBox(height: 18),
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 38,
                  sections: [
                    PieChartSectionData(
                      color: Colors.green,
                      value: active.toDouble(),
                      title: "نشطين",
                      radius: 55,
                      titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.red,
                      value: inactive.toDouble(),
                      title: "غير نشطين",
                      radius: 55,
                      titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.teal,
                      value: graduates.toDouble(),
                      title: "متخرجين",
                      radius: 55,
                      titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.orange,
                      value: withdrawn.toDouble(),
                      title: "منسحبين",
                      radius: 55,
                      titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceChart() {
    final income = (report!['total_income'] ?? 0).toDouble();
    final expenses = (report!['total_expenses'] ?? 0).toDouble();
    final net = (report!['net_balance'] ?? 0).toDouble();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text("💰 التحليل المالي",
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor)),
            const SizedBox(height: 18),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: [income, expenses, net].reduce((a, b) => a > b ? a : b) * 1.2 + 1,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 0:
                              return const Text("الدخل",
                                  style: TextStyle(fontSize: 13));
                            case 1:
                              return const Text("المصروفات",
                                  style: TextStyle(fontSize: 13));
                            case 2:
                              return const Text("الرصيد",
                                  style: TextStyle(fontSize: 13));
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(toY: income, color: Colors.blue, width: 20, borderRadius: BorderRadius.circular(6)),
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(toY: expenses, color: Colors.orange, width: 20, borderRadius: BorderRadius.circular(6)),
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(toY: net, color: Colors.green, width: 20, borderRadius: BorderRadius.circular(6)),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(shadowColor: Colors.black54,
        title: Text(school?['name'] ?? "المدرسة",style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,fontSize: 18),),
        centerTitle: true,
        backgroundColor:Colors.teal,
        elevation: 5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "تحديث البيانات",
            onPressed: loading ? null : _loadData,
          ),
              IconButton(
      icon: const Icon(Icons.logout, color: Colors.white),
      onPressed: _logout,
      tooltip: "تسجيل خروج",
    ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 12),
                        Text(error!, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text("إعادة المحاولة"),
                          onPressed: _loadData,
                        ),
                      ],
                    ),
                  )
                : (school == null || report == null)
                    ? const Center(child: Text("⚠️ لا توجد بيانات متاحة"))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Card(
                            color: Colors.blue.shade50,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                            child: ListTile(
                              leading: const Icon(LucideIcons.shieldCheck, color: Colors.blue),
                              title: const Text("حالة الاشتراك"),
                              subtitle: Text(school!['subscription_status'] ?? "غير معروف"),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "مرحباً ${school!['name'] ?? ''} 👋",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo[900],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text("إحصائيات الطلاب", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.indigo)),
                          const SizedBox(height: 8),
                          _buildCard(LucideIcons.users, "عدد الطلاب", "${report!['total_students']}", Colors.indigo),
                          _buildCard(LucideIcons.userCheck, "طلاب نشطين", "${report!['active_students']}", Colors.green),
                          _buildCard(LucideIcons.userX, "طلاب غير نشطين", "${report!['inactive_students']}", Colors.red),
                          _buildCard(LucideIcons.graduationCap, "المتخرجين", "${report!['graduates']}", Colors.teal),
                          _buildCard(LucideIcons.userMinus, "المنسحبين", "${report!['withdrawn']}", Colors.orange),
                          _buildStudentsChart(),
                          const Divider(height: 40, thickness: 1.2),
                          Text("المالية", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.purple)),
                          const SizedBox(height: 8),
                          _buildCard(LucideIcons.wallet, "إجمالي الأقساط", "${report!['total_annual_fees']} د.ع", Colors.purple),
                          _buildCard(LucideIcons.banknote, "المبلغ المدفوع", "${report!['total_paid']} د.ع", Colors.green),
                          _buildCard(LucideIcons.creditCard, "المتبقي", "${report!['total_remaining']} د.ع", Colors.red),
                          _buildFinanceChart(),
                        ],
                      ),
      ),
    );
  }
}
