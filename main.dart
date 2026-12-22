import 'package:flutter/material.dart';

void main() => runApp(const HerafiApp());

class HerafiApp extends StatelessWidget {
  const HerafiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حرفيي',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class Craftsman {
  final String name;
  final String trade;
  final String area;
  final String phone;
  bool available;

  Craftsman(this.name, this.trade, this.area, this.phone, this.available);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  String selectedTrade = 'الكل';

  final List<Craftsman> craftsmen = [
    Craftsman('يوسف .ع', 'كهربائي', 'سيدي مومن', '0600000001', true),
    Craftsman('رشيد .م', 'رصاصي', 'المعاريف', '0600000002', true),
    Craftsman('عادل .ب', 'نجار', 'البرنوصي', '0600000003', false),
  ];

  final trades = ['الكل', 'كهربائي', 'رصاصي', 'نجار'];

  void _openAddDialog() {
    final nameCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String trade = 'كهربائي';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('تسجيل حرفي جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              DropdownButton<String>(
                value: trade,
                isExpanded: true,
                items: ['كهربائي', 'رصاصي', 'نجار']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setDlg(() => trade = v!),
              ),
              TextField(
                controller: areaCtrl,
                decoration: const InputDecoration(labelText: 'الحي'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'الهاتف'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  craftsmen.add(
                    Craftsman(
                      nameCtrl.text.trim(),
                      trade,
                      areaCtrl.text.trim().isEmpty
                          ? 'غير محدد'
                          : areaCtrl.text.trim(),
                      phoneCtrl.text.trim().isEmpty
                          ? 'بدون رقم'
                          : phoneCtrl.text.trim(),
                      true,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = craftsmen.where((c) {
      final matchTrade = selectedTrade == 'الكل' || c.trade == selectedTrade;
      final q = query.trim().toLowerCase();
      final matchQuery =
          q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.area.toLowerCase().contains(q) ||
          c.trade.toLowerCase().contains(q);
      return matchTrade && matchQuery;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('دليل الحرفيين')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddDialog,
          icon: const Icon(Icons.person_add),
          label: const Text('تسجيل حرفي'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'قلب بالسمية، الحرفة أو الحي...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: trades.map((t) {
                  final active = t == selectedTrade;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(t),
                      selected: active,
                      onSelected: (_) => setState(() => selectedTrade = t),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final c = filtered[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: ListTile(
                      title: Text('${c.name} — ${c.trade}'),
                      subtitle: Text('${c.area} • ${c.phone}'),
                      trailing: Switch(
                        value: c.available,
                        onChanged: (v) => setState(() => c.available = v),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
