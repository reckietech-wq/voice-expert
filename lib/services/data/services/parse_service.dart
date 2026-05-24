import 'dart:convert';

class ParseService {
  // Parse a single object
  T? parseObject<T>(
    var data,
    T Function(Map<String, dynamic>) fromJsonFunction,
  ) {
    if (data == null || data.isEmpty) return null;

    try {
      if (data.runtimeType == String) {
        data = jsonDecode(data);
      }
      Map<String, dynamic> json = data as Map<String, dynamic>;
      return fromJsonFunction(json);
    } catch (e) {
      return null;
    }
  }

  // Parse a list of objects
  List<T> parseLists<T>(
      dynamic list,
      T Function(
        Map<String, dynamic>,
      ) fromJson) {
    List<T> objects = [];
    try {
      if (list.runtimeType == String) {
        list = jsonDecode(list);
      }

      final data = (list).cast<Map<String, dynamic>>();
      for (Map<String, dynamic> map in data) {
        objects.add(fromJson(map));
      }

      return objects;
    } catch (e) {
      return <T>[];
    }
  }
}
