import 'package:hive/hive.dart';

import 'menu_item.dart';

/// Urutan read HARUS sama persis dengan urutan write.
class MenuItemAdapter extends TypeAdapter<MenuItem> {
  @override
  final int typeId = 0;

  @override
  MenuItem read(BinaryReader reader) {
    return MenuItem(
      id: reader.readString(),
      name: reader.readString(),
      description: reader.readString(),
      price: reader.readDouble(),
      stock: reader.readInt(),
      photoUrl: reader.readString(),
      category: reader.readString(),
      isHot: reader.readBool(),
      isActive: reader.readBool(),
      createdAt: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, MenuItem obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.description);
    writer.writeDouble(obj.price);
    writer.writeInt(obj.stock);
    writer.writeString(obj.photoUrl);
    writer.writeString(obj.category);
    writer.writeBool(obj.isHot);
    writer.writeBool(obj.isActive);
    writer.writeInt(obj.createdAt);
  }
}
