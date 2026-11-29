import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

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

  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Data pendidikan berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institusi: ${_institution.trim()}'),
                Text('Deskripsi: ${_description.trim()}'),
                Text('Jenjang: ${_levels[_level]}'),
                Text('Tahun Mulai: ${_startYear.trim()}'),
                Text(
                  'Tahun Selesai: '
                  '${_endYear.trim().isEmpty ? "Masih berlangsung" : _endYear.trim()}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Tutup'),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _institution = "";
                  _description = "";
                  _level = _defaultLevel;
                  _startYear = "";
                  _endYear = "";
                });
                _formKey.currentState!.reset();
              },
            ),
          ],
        );
      },
    );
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
                    setState(() {
                      _institution = value ?? "";
                    });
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
                    setState(() {
                      _description = value ?? "";
                    });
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
                  // initialValue dibuat konstan agar reset() selalu kembali ke default.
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
                    setState(() {
                      _level = newValue ?? _defaultLevel;
                    });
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
                    setState(() {
                      _startYear = value ?? "";
                    });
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
                    setState(() {
                      _endYear = value ?? "";
                    });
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
                    onPressed: () {
                      // Dialog hanya muncul jika semua validator lolos.
                      if (_formKey.currentState!.validate()) {
                        _showSummaryDialog();
                      }
                    },
                    child: const Text(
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
