class Routine {
  final int? id;
  final String name;
  final DateTime createdAt;

  const Routine({
    this.id,
    required this.name,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
      };

  factory Routine.fromMap(Map<String, dynamic> map) => Routine(
        id: map['id'] as int,
        name: map['name'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Routine copyWith({int? id, String? name, DateTime? createdAt}) => Routine(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
}
