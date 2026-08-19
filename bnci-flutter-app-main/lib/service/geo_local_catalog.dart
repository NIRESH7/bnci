import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:bnci/model/hierarchy_node_model.dart';

/// Local Country / State / District catalog from
/// `assets/data/countries_states.json`
/// (sourced from `countries-states-cities-filtered.json`).
class GeoLocalCatalog {
  GeoLocalCatalog._();
  static final GeoLocalCatalog instance = GeoLocalCatalog._();

  static const String assetPath = 'assets/data/countries_states.json';

  List<HierarchyNodeData> _countries = [];
  final Map<int, List<HierarchyNodeData>> _statesByCountryId = {};
  final Map<int, List<HierarchyNodeData>> _districtsByStateId = {};
  final Map<int, HierarchyNodeData> _stateById = {};
  final Map<int, HierarchyNodeData> _districtById = {};
  bool _loaded = false;
  Future<void>? _loading;

  bool get isLoaded => _loaded;

  Future<void> ensureLoaded() {
    if (_loaded) return Future.value();
    _loading ??= _load().catchError((Object e, StackTrace st) {
      _loading = null;
      throw e;
    });
    return _loading!;
  }

  Future<void> _load() async {
    String raw;
    try {
      raw = await rootBundle.loadString(assetPath);
    } catch (_) {
      raw = await rootBundle.loadString('data/countries_states.json');
    }
    final list = jsonDecode(raw) as List<dynamic>;
    final countries = <HierarchyNodeData>[];
    _statesByCountryId.clear();
    _districtsByStateId.clear();
    _stateById.clear();
    _districtById.clear();

    for (final item in list) {
      final map = Map<String, dynamic>.from(item as Map);
      final countryId = map['id'] is int
          ? map['id'] as int
          : int.tryParse('${map['id']}');
      final countryName = map['name']?.toString().trim() ?? '';
      if (countryId == null || countryName.isEmpty) continue;

      countries.add(
        HierarchyNodeData(
          id: countryId,
          name: countryName,
          type: 'country',
          parentId: null,
        ),
      );

      final states = <HierarchyNodeData>[];
      final rawStates = map['states'];
      if (rawStates is List) {
        for (final s in rawStates) {
          final sm = Map<String, dynamic>.from(s as Map);
          final stateId =
              sm['id'] is int ? sm['id'] as int : int.tryParse('${sm['id']}');
          final stateName = sm['name']?.toString().trim() ?? '';
          if (stateId == null || stateName.isEmpty) continue;

          final stateNode = HierarchyNodeData(
            id: stateId,
            name: stateName,
            type: 'state',
            parentId: countryId,
          );
          states.add(stateNode);
          _stateById[stateId] = stateNode;

          final districts = <HierarchyNodeData>[];
          final rawDistricts = sm['districts'] ?? sm['cities'];
          if (rawDistricts is List) {
            for (final d in rawDistricts) {
              final dm = Map<String, dynamic>.from(d as Map);
              final districtId = dm['id'] is int
                  ? dm['id'] as int
                  : int.tryParse('${dm['id']}');
              final districtName = dm['name']?.toString().trim() ?? '';
              if (districtId == null || districtName.isEmpty) continue;
              final districtNode = HierarchyNodeData(
                id: districtId,
                name: districtName,
                type: 'district',
                parentId: stateId,
              );
              districts.add(districtNode);
              _districtById[districtId] = districtNode;
            }
          }
          districts.sort(
            (a, b) =>
                (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
          );
          _districtsByStateId[stateId] = districts;
        }
      }
      states.sort(
        (a, b) =>
            (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
      );
      _statesByCountryId[countryId] = states;
    }

    countries.sort(
      (a, b) =>
          (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
    );
    _countries = countries;
    _loaded = true;
  }

  List<HierarchyNodeData> get countries => List.unmodifiable(_countries);

  List<HierarchyNodeData> statesForCountry(int? countryId) {
    if (countryId == null) return const [];
    return List.unmodifiable(_statesByCountryId[countryId] ?? const []);
  }

  List<HierarchyNodeData> districtsForState(int? stateId) {
    if (stateId == null) return const [];
    return List.unmodifiable(_districtsByStateId[stateId] ?? const []);
  }

  HierarchyNodeData? findCountryById(int? id) {
    if (id == null) return null;
    for (final c in _countries) {
      if (c.id == id) return c;
    }
    return null;
  }

  HierarchyNodeData? findStateById(int? stateId) {
    if (stateId == null) return null;
    return _stateById[stateId];
  }

  HierarchyNodeData? findDistrictById(int? districtId) {
    if (districtId == null) return null;
    return _districtById[districtId];
  }
}
