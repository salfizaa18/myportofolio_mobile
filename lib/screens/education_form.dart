import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  static const int _minYear = 1950;
  static const int _maxYearAhead = 10;
  static const int _maxInstitutionLength = 255;
  static const String _defaultLevel = 'Kuliah';

  String _institution = "";
  String _description = "";
  String _level = _defaultLevel;
  String _startYear = "";
  String _endYear = "";
  bool _isSubmitting = false;

  final Map<String, String> _levels = {
    'SMA': 'Sekolah Menengah Atas',
    'Kuliah': 'Kuliah',
  };

  int get _maxYear => DateTime.now().year + _maxYearAhead;

  String? _validateStartYear(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Tahun mulai tidak boleh kosong!";
    }
    final year = int.tryParse(value.trim());
    if (year == null) {
      return "Tahun mulai harus berupa angka!";
    }
    if (year < _minYear || year > _maxYear) {
      return "Tahun mulai harus antara $_minYear dan $_maxYear!";
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    // Tahun selesai opsional: kosong berarti masih berlangsung.
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final year = int.tryParse(value.trim());
    if (year == null) {
      return "Tahun selesai harus berupa angka!";
    }
    if (year < _minYear || year > _maxYear) {
      return "Tahun selesai harus antara $_minYear dan $_maxYear!";
    }
    final start = int.tryParse(_startYear.trim());
    if (start != null && year < start) {
      return "Tahun selesai tidak boleh lebih awal dari tahun mulai!";
    }
    return null;
  }

  void _clearForm() {
    _formKey.currentState!.reset();
    setState(() {
      _institution = "";
      _description = "";
      _level = _defaultLevel;
      _startYear = "";
      _endYear = "";
    });
  }

  Future<void> _showSuccessDialog(Education created) async {
    final goToList = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Data pendidikan berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institusi: ${created.title}'),
                Text('Deskripsi: ${created.description}'),
                Text(
                  'Jenjang: '
                  '${created.categoryDisplay.isEmpty ? created.category : created.categoryDisplay}',
                ),
                Text('Periode: ${created.period}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Tutup'),
              onPressed: () => Navigator.pop(context, false),
            ),
            TextButton(
              child: const Text('Lihat Daftar'),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    _clearForm();
    if (goToList ?? false) {
      // Daftar dibuka baru sehingga data terbaru langsung dimuat dari server.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const EducationListScreen()),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final api = context.read<ApiClient>();
    final auth = context.read<AuthState>();
    final messenger = ScaffoldMessenger.of(context);

    // Pengiriman memerlukan login.
    if (!await ensureLoggedIn(context)) return;
    final token = auth.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final endText = _endYear.trim();
      final created = await api.createEducation(
        Education(
          title: _institution.trim(),
          description: _description.trim(),
          category: _level,
          startedAt: int.parse(_startYear.trim()),
          endedAt: endText.isEmpty ? null : int.parse(endText),
        ),
        token: token,
      );
      if (!mounted) return;
      await _showSuccessDialog(created);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Token tidak valid: hapus sesi lalu minta login ulang.
        await auth.logout();
        messenger.showSnackBar(
          const SnackBar(content: Text('Sesi berakhir, silakan login ulang.')),
        );
        if (!mounted) return;
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Hanya pemilik portofolio yang dapat menambah data.'),
          ),
        );
      } else if (e.statusCode == 400) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Data ditolak server (HTTP 400).')),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Gagal menambahkan data (HTTP ${e.statusCode}).'),
          ),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Nama Institusi ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: "Contoh: Universitas Indonesia",
                    labelText: "Nama Institusi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    _institution = value ?? "";
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama institusi tidak boleh kosong!";
                    }
                    if (value.trim().length > _maxInstitutionLength) {
                      return "Nama institusi maksimal $_maxInstitutionLength karakter!";
                    }
                    return null;
                  },
                ),
              ),
              // === Deskripsi ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    hintText: "Contoh: S1 Sistem Informasi",
                    labelText: "Deskripsi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    _description = value ?? "";
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Deskripsi tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),
              // === Jenjang ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Jenjang",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _defaultLevel,
                  items: _levels.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    _level = newValue ?? _defaultLevel;
                  },
                ),
              ),
              // === Tahun Mulai ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: "Contoh: 2025",
                    labelText: "Tahun Mulai",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    _startYear = value ?? "";
                  },
                  validator: _validateStartYear,
                ),
              ),
              // === Tahun Selesai (opsional) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: "Kosongkan jika masih berlangsung",
                    labelText: "Tahun Selesai",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    _endYear = value ?? "";
                  },
                  validator: _validateEndYear,
                ),
              ),
              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    // Validasi dulu; baru setelah lolos dikirim ke server.
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Simpan",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
