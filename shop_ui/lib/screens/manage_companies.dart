import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/models/TourismCompany.dart';
import 'package:shop_ui/widgets/app_drawer.dart';

class ManageTourismCompaniesScreen extends StatefulWidget {
  const ManageTourismCompaniesScreen({super.key});

  @override
  State<ManageTourismCompaniesScreen> createState() => _ManageTourismCompaniesScreenState();
}

class _ManageTourismCompaniesScreenState extends State<ManageTourismCompaniesScreen> {
  List<TourismCompany> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    _companies = await DBHelper.instance.getAllTourismCompanies();
    setState(() {});
  }

  void _showCompanyDialog({TourismCompany? company}) {
    final nameController = TextEditingController(text: company?.name ?? '');
    final percentageController = TextEditingController(text: company?.percentage.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(company == null ? tr("add_company") : tr("edit_company")),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: tr("name")),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: percentageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: tr("percentage")),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr("cancel")),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
              onPressed: () async {
                final name = nameController.text.trim();
                final percentage = double.tryParse(percentageController.text) ?? 0.0;

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(tr("name_required")),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final newCompany = TourismCompany(id: company?.id, name: name, percentage: percentage);
                bool success = false;

                try {
                  if (company == null) {
                    await DBHelper.instance.insertTourismCompany(newCompany);
                  } else {
                    await DBHelper.instance.updateTourismCompany(newCompany);
                  }
                  success = true;
                } catch (e) {
                  success = false;
                }


                Navigator.pop(context);

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(company == null
                          ? tr("company_added_successfully")
                          : tr("company_updated_successfully")),
                      backgroundColor: Colors.green,
                    ),
                  );
                  await _loadCompanies();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(tr("company_save_failed")),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(tr("save")),
            ),
          ],
        );
      },
    );
  }

  void _deleteCompany(int id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tr("delete_company")),
        content: Text(tr("confirm_delete_company")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr("cancel")),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr("delete")),
          )
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteTourismCompany(id);
      await _loadCompanies();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        title: Text(
          tr("manage_tourism_companies"),
          style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: () {
              final current = context.locale;
              context.setLocale(current.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
            },
          )
        ],
      ),
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset('assets/images/background2.jpg', fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(tr("add_company")),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () => _showCompanyDialog(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _companies.isEmpty
                      ? Center(child: Text(tr("no_companies")))
                      : ListView.builder(
                          itemCount: _companies.length,
                          itemBuilder: (_, index) {
                            final company = _companies[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 4,
                              child: ListTile(
                                title: Text(company.name),
                                subtitle: Text('${tr("percentage")}: ${company.percentage.toStringAsFixed(2)}%'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.orange),
                                      onPressed: () => _showCompanyDialog(company: company),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteCompany(company.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}