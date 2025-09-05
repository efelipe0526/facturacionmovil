import 'package:flutter/material.dart';
import '../models.dart';
import '../utils/storage_utils.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  _ClientsScreenState createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  List<Client> clients = [];
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _idController = TextEditingController();
  String _type = 'Persona';
  int _page = 0;
  final int _itemsPerPage = 5;
  final List<String> types = ['Persona', 'Empresa'];

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    final loadedClients = await loadClients();
    setState(() {
      clients = loadedClients;
    });
  }

  void _addOrEditClient({Client? client, int? index}) {
    if (client != null) {
      _nameController.text = client.name;
      _addressController.text = client.address;
      _phoneController.text = client.phone;
      _emailController.text = client.email;
      _idController.text = client.id;
      _type = client.type;
    } else {
      _nameController.clear();
      _addressController.clear();
      _phoneController.clear();
      _emailController.clear();
      _idController.clear();
      _type = 'Persona';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(client == null ? 'Agregar Cliente' : 'Editar Cliente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.person, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: 'Dirección',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        Icon(Icons.location_on, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Teléfono',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Correo',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.email, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _idController,
                  decoration: InputDecoration(
                    labelText: 'NIT/Cédula',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.badge, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                DropdownButton<String>(
                  value: _type,
                  onChanged: (value) => setStateDialog(() {
                    _type = value!;
                  }),
                  items: types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  hint: Text('Tipo de Cliente'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final newClient = Client(
                  _nameController.text,
                  _addressController.text,
                  _phoneController.text,
                  _emailController.text,
                  _idController.text,
                  _type,
                );
                setState(() {
                  if (index == null) {
                    clients.add(newClient);
                  } else {
                    clients[index] = newClient;
                  }
                  saveClients(clients);
                });
                Navigator.pop(context);
              },
              child: Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (clients.length / _itemsPerPage).ceil();
    final List<Client> pageClients =
        clients.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Clientes')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: pageClients.length,
              itemBuilder: (context, index) {
                final client = pageClients[index];
                return Card(
                  child: ListTile(
                    title: Text(client.name),
                    subtitle: Text(
                        'NIT/Cédula: ${client.id}\nTeléfono: ${client.phone}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Color(0xFF4FC3F7)),
                          onPressed: () => _addOrEditClient(
                              client: client,
                              index: _page * _itemsPerPage + index),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              clients.removeAt(_page * _itemsPerPage + index);
                              saveClients(clients);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _page > 0 ? () => setState(() => _page--) : null,
                icon: Icon(Icons.arrow_back),
              ),
              Text('Página ${_page + 1} de $totalPages'),
              IconButton(
                onPressed: _page < totalPages - 1
                    ? () => setState(() => _page++)
                    : null,
                icon: Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditClient(),
        child: Icon(Icons.add),
      ),
    );
  }
}
