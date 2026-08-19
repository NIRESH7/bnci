class HierarchyNodeData {
  int? id;
  String? name;
  String? type;
  int? parentId;

  HierarchyNodeData({this.id, this.name, this.type, this.parentId});

  HierarchyNodeData.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse('${json['id']}');
    name = json['name']?.toString();
    type = json['type']?.toString();
    if (json['parentId'] != null) {
      parentId = json['parentId'] is int
          ? json['parentId']
          : int.tryParse('${json['parentId']}');
    }
  }
}
