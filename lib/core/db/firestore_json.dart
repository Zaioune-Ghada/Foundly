import 'package:cloud_firestore/cloud_firestore.dart';

/// Converts Firestore values into JSON-safe values so they can be persisted in
/// the local database, and back again.
///
/// Kept deliberately small: only the types Foundly actually stores are handled
/// (timestamps, geopoints, document references, maps and lists).
dynamic encodeFirestoreValue(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) {
    return {'__t': 'ts', 'ms': value.millisecondsSinceEpoch};
  }
  if (value is DateTime) {
    return {'__t': 'dt', 'ms': value.millisecondsSinceEpoch};
  }
  if (value is GeoPoint) {
    return {'__t': 'geo', 'lat': value.latitude, 'lng': value.longitude};
  }
  if (value is DocumentReference) {
    return {'__t': 'ref', 'path': value.path};
  }
  if (value is Map) {
    return value.map((key, val) => MapEntry('$key', encodeFirestoreValue(val)));
  }
  if (value is Iterable) {
    return value.map(encodeFirestoreValue).toList();
  }
  if (value is num || value is String || value is bool) return value;
  return '$value';
}

dynamic decodeFirestoreValue(dynamic value) {
  if (value is Map) {
    final type = value['__t'];
    if (type == 'ts' || type == 'dt') {
      final ms = value['ms'];
      if (ms is num) {
        return DateTime.fromMillisecondsSinceEpoch(ms.toInt());
      }
    }
    if (type == 'geo') {
      return GeoPoint(
        (value['lat'] as num?)?.toDouble() ?? 0,
        (value['lng'] as num?)?.toDouble() ?? 0,
      );
    }
    if (type == 'ref') {
      return FirebaseFirestore.instance.doc('${value['path']}');
    }
    return value.map(
      (key, val) => MapEntry('$key', decodeFirestoreValue(val)),
    );
  }
  if (value is List) {
    return value.map(decodeFirestoreValue).toList();
  }
  return value;
}

Map<String, dynamic> encodeFirestoreMap(Map<String, dynamic> data) {
  return encodeFirestoreValue(data) as Map<String, dynamic>;
}

Map<String, dynamic> decodeFirestoreMap(Map<String, dynamic> data) {
  return decodeFirestoreValue(data) as Map<String, dynamic>;
}
