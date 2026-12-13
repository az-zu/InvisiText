enum Entity {
  name,
  email,
  phone;

  String get label => switch (this) {
    name => 'Names',
    email => 'Email addresses',
    phone => 'Phone numbers',
  };
  String get mask => '[${this.name.toUpperCase()}]';
}

class Redaction {
  Redaction(this.exactText, this.type, this.startIndex);
  final String exactText;
  final Entity type;
  final int startIndex;
  int get endIndex => startIndex + exactText.length;
  bool isSelected = false;
}
