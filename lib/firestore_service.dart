import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference garage =
    FirebaseFirestore.instance.collection('cars');

    Future<void> addCar(String name, int model) async {
      try {
        await garage.add({
          'car': name,
          'model': model,
          'log': Timestamp.now(),
        });
      } on FirebaseException catch (e) {
        throw Exception('Firestore error: ${e.message}');
      }
    }

    Stream<QuerySnapshot> listCars() {
      final carList = garage.orderBy('model',
      descending: true).snapshots();
      return carList;
    }

    Future<void> updateCar(String carID, String name, int model) {
      return garage.doc(carID).update({
        'car': name,
        'model': model,
        'logmod': Timestamp.now(),
      });
    }

    Future<void> deleteCar(String carID) {
      return garage.doc(carID).delete();
    }
}