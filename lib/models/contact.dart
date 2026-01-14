class Contact {
  final int? id;
  final String contactId;
  final String name;
  final String? profilePic;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final bool isSynced;

  Contact({
    this.id,
    required this.contactId,
    required this.name,
    this.profilePic,
    this.lastMessage,
    this.lastMessageTime,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contactId': contactId,
      'name': name,
      'profilePic': profilePic,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      contactId: map['contactId'],
      name: map['name'],
      profilePic: map['profilePic'],
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.parse(map['lastMessageTime'])
          : null,
      isSynced: map['isSynced'] == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'profilePic': profilePic,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime,
    };
  }
}
