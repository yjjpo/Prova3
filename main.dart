import 'package:flutter/material.dart';

void main() {
  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hotel',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HotelHomePage(),
    );
  }
}

class HotelRecord {
  final String guest;
  final String room;
  final String accommodation;

  const HotelRecord({
    required this.guest,
    required this.room,
    required this.accommodation,
  });
}

class HotelHomePage extends StatefulWidget {
  const HotelHomePage({super.key});

  @override
  State<HotelHomePage> createState() => _HotelHomePageState();
}

class _HotelHomePageState extends State<HotelHomePage> {
  final List<HotelRecord> _records = [
    const HotelRecord(
      guest: 'Marina',
      room: '204',
      accommodation: 'Duplo',
    ),
  ];

  Future<void> _openForm({HotelRecord? record, int? index}) async {
    final result = await Navigator.push<HotelRecord>(
      context,
      MaterialPageRoute(
        builder: (context) => HotelFormPage(record: record),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      if (index == null) {
        _records.add(result);
      } else {
        _records[index] = result;
      }
    });
  }

  void _deleteRecord(int index) {
    setState(() {
      _records.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel'),
        centerTitle: true,
      ),
      body: _records.isEmpty
          ? const Center(child: Text('Nenhum registro cadastrado.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _records.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final record = _records[index];

                return Card(
                  child: ListTile(
                    title: Text(record.guest),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Quarto: ${record.room}'),
                          Text('Tipo de acomodação: ${record.accommodation}'),
                        ],
                      ),
                    ),
                    onTap: () => _openForm(record: record, index: index),
                    trailing: IconButton(
                      tooltip: 'Excluir',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteRecord(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Novo registro'),
      ),
    );
  }
}

class HotelFormPage extends StatefulWidget {
  final HotelRecord? record;

  const HotelFormPage({super.key, this.record});

  @override
  State<HotelFormPage> createState() => _HotelFormPageState();
}

class _HotelFormPageState extends State<HotelFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _guestController;
  late final TextEditingController _roomController;
  late final TextEditingController _accommodationController;

  @override
  void initState() {
    super.initState();
    _guestController = TextEditingController(text: widget.record?.guest ?? '');
    _roomController = TextEditingController(text: widget.record?.room ?? '');
    _accommodationController = TextEditingController(
      text: widget.record?.accommodation ?? '',
    );
  }

  @override
  void dispose() {
    _guestController.dispose();
    _roomController.dispose();
    _accommodationController.dispose();
    super.dispose();
  }

  String? _validateField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Preencha este campo.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      HotelRecord(
        guest: _guestController.text.trim(),
        room: _roomController.text.trim(),
        accommodation: _accommodationController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.record != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar registro' : 'Novo registro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _guestController,
              decoration: const InputDecoration(
                labelText: 'Hóspede',
                border: OutlineInputBorder(),
              ),
              validator: _validateField,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _roomController,
              decoration: const InputDecoration(
                labelText: 'Quarto',
                border: OutlineInputBorder(),
              ),
              validator: _validateField,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _accommodationController,
              decoration: const InputDecoration(
                labelText: 'Tipo de acomodação',
                border: OutlineInputBorder(),
              ),
              validator: _validateField,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
