import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crud/firestore_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FirestoreService dbservice = FirestoreService();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController modelController = TextEditingController();

  void showCarDialog({String? carID, String? currentName, int? currentModel}) {
    if (carID != null) {
      nameController.text = currentName ?? '';
      modelController.text = (currentModel ?? '').toString();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          carID == null ? 'Agregar Nuevo Auto' : 'Actualizar Auto',
          style: Theme.of(context).dialogTheme.titleTextStyle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nombre del Auto',
                hintText: 'Ingrese el nombre del auto',
                errorText: nameController.text.isEmpty ? 'El nombre es requerido' : null,
                prefixIcon: const Icon(Icons.directions_car),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: modelController,
              decoration: InputDecoration(
                labelText: 'Año del Modelo',
                hintText: 'Ingrese el año del modelo',
                errorText: !RegExp(r'^[12][0-9]{3}$').hasMatch(modelController.text) 
                  ? 'Ingrese un año válido (1000-2999)' : null,
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              nameController.clear();
              modelController.clear();
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && 
                  RegExp(r'^[12][0-9]{3}$').hasMatch(modelController.text)) {
                if (carID == null) {
                  dbservice.addCar(nameController.text, int.parse(modelController.text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${nameController.text} ha sido agregado'),
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(8),
                    ),
                  );
                } else {
                  dbservice.updateCar(carID, nameController.text, int.parse(modelController.text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${nameController.text} ha sido actualizado'),
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(8),
                    ),
                  );
                }
                Navigator.of(context).pop();
                nameController.clear();
                modelController.clear();
              }
            },
            child: Text(carID == null ? 'Agregar Auto' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cars")),
      floatingActionButton: FloatingActionButton(
        onPressed: showCarDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dbservice.listCars(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List carList = snapshot.data!.docs;

            return ListView.builder(
              itemBuilder: (context, index) {
                DocumentSnapshot document = carList[index];
                String carID = document.id;
                Map<String, dynamic> data =
                    document.data() as Map<String, dynamic>;
                String carName = data['car'];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(
                      carName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Modelo: ${data['model']}',
                      style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        carName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            showCarDialog(
                              carID: carID,
                              currentName: carName,
                              currentModel: data['model'] as int,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  'Confirmar Eliminación',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.warning_rounded,
                                      color: Theme.of(context).colorScheme.error,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 16),
                                    Text('¿Estás seguro que deseas eliminar $carName?'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    child: const Text('Cancelar'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      dbservice.deleteCar(carID);
                                      Navigator.of(context).pop();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('$carName ha sido eliminado'),
                                          backgroundColor: Theme.of(context).colorScheme.error,
                                          behavior: SnackBarBehavior.floating,
                                          margin: const EdgeInsets.all(8),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.error,
                                    ),
                                    child: const Text('Eliminar'),
                                  ),
                                ],
                              ),
                            );
                        }),
                      ],
                    ),
                  ),
                );
              },
              itemCount: carList.length,
            );
          } else {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "The garage is empty",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
