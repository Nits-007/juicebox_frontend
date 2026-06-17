import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/profile_model.dart';
import '../services/api_service.dart';
import '../widgets/profile_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController queryController = TextEditingController();
  final List<TextEditingController> criteriaControllers = [TextEditingController()];
  final TextEditingController limitController =
      TextEditingController(text: '100');
  int? selectedDistance;

  bool isLoading = false;

  List<ProfileModel> profiles = [];

  String csvPath = '';
  String error = '';

  Future<void> startScraping() async {
    FocusScope.of(context).unfocus();

    final activeCriteria = criteriaControllers.map((c) => c.text.trim()).where((e) => e.isNotEmpty).toList();

    if (queryController.text.trim().isEmpty || activeCriteria.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            queryController.text.trim().isEmpty
                ? 'Enter a search query'
                : 'Enter at least one criteria',
          ),
        ),
      );
      return;
    }

    final fetchLimit = int.tryParse(limitController.text);
    if (fetchLimit == null || fetchLimit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid positive number for fetch limit'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      profiles.clear();
      csvPath = '';
      error = '';
    });

    try {
      final result = await ApiService.scrape(
        query: queryController.text.trim(),
        criteria: activeCriteria,
        fetchLimit: int.parse(limitController.text),
        distance: selectedDistance,
      );

      final List data = result['data'];

      profiles = data
          .map((e) => ProfileModel.fromJson(e))
          .toList();

      final String? csvContent = result['csv_content'];
      if (csvContent != null && csvContent.isNotEmpty) {
        String fileName = 'juicebox_results_${DateTime.now().millisecondsSinceEpoch}';
        Uint8List bytes = Uint8List.fromList(utf8.encode(csvContent));
        
        String savedPath = await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          ext: 'csv',
          mimeType: MimeType.csv,
        );
        csvPath = savedPath;
      } else {
        csvPath = result['csv_file'] ?? '';
      }

      setState(() {});
    } catch (e) {
      error = e.toString();
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E293B),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'Juicebox Scraper',
                  style: GoogleFonts.poppins(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: queryController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search query',
                          hintStyle:
                              const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: Colors.black26,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...criteriaControllers.asMap().entries.map((entry) {
                        int idx = entry.key;
                        TextEditingController controller = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Criteria',
                                    hintStyle: const TextStyle(color: Colors.white54),
                                    filled: true,
                                    fillColor: Colors.black26,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              if (criteriaControllers.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                  onPressed: () {
                                    setState(() {
                                      criteriaControllers.removeAt(idx);
                                    });
                                  },
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              criteriaControllers.add(TextEditingController());
                            });
                          },
                          icon: const Icon(Icons.add_circle_outline, color: Colors.blueAccent),
                          label: const Text(
                            'Add criteria',
                            style: TextStyle(color: Colors.blueAccent, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: limitController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Fetch limit',
                          hintStyle:
                              const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: Colors.black26,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int?>(
                        value: selectedDistance,
                        dropdownColor: const Color(0xFF1E293B),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Distance Filter (Optional)',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: Colors.black26,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Any distance')),
                          DropdownMenuItem(value: 15, child: Text('Within 15 miles')),
                          DropdownMenuItem(value: 25, child: Text('Within 25 miles')),
                          DropdownMenuItem(value: 50, child: Text('Within 50 miles')),
                          DropdownMenuItem(value: 100, child: Text('Within 100 miles')),
                          DropdownMenuItem(value: 150, child: Text('Within 150 miles')),
                          DropdownMenuItem(value: 200, child: Text('Within 200 miles')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedDistance = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : startScraping,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Start Scraping',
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
                const SizedBox(height: 20),
                if (isLoading)
                  const Expanded(
                    child: Center(
                      child: SpinKitFadingCircle(
                        color: Colors.white,
                        size: 80,
                      ),
                    ),
                  ),
                if (error.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      error,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (!isLoading && profiles.isNotEmpty)
                  Expanded(
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                           child: Text(
                            'Results: ${profiles.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (csvPath.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'CSV Saved: $csvPath',
                              style: const TextStyle(
                                color: Colors.greenAccent,
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView.builder(
                            itemCount: profiles.length,
                            itemBuilder: (context, index) {
                              return ProfileCard(
                                profile: profiles[index],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}