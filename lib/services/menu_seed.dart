import 'package:cloud_firestore/cloud_firestore.dart';

/// One-tap sample menu: categories + items, with photos linked automatically.
/// Only an admin can run this (Firestore rules allow admins to write the menu).
/// Cloudinary photo name (Public ID) = item id, e.g. chicken-shawarma.jpg
class MenuSeed {

  static const String cloudName = 'xwhhuxxo';

  static const Map<String, String> photoPublicIds = {};

  static String _imageUrl(String key) {
    if (key.isEmpty) return '';
    final publicId = photoPublicIds[key] ?? key;
    return 'https://res.cloudinary.com/$cloudName/image/upload/w_600,q_auto,f_jpg/$publicId.jpg';
  }

  static const List<_Cat> _categories = [
    _Cat('shawarma', 'Shawarma', 1),
    _Cat('burgers', 'Burgers', 2),
    _Cat('pizza', 'Pizza', 3),
    _Cat('rolls', 'Rolls & Sandwiches', 4),
    _Cat('desi', 'Roti Salan', 5),
    _Cat('sides', 'Fries & Sides', 6),
    _Cat('deals', 'Deals', 7),
    _Cat('drinks', 'Drinks', 8),
    _Cat('desserts', 'Desserts & Ice Cream', 9),
  ];

  static const List<_Item> _items = [
    // Shawarma
    _Item('zinger-shawarma', 'Zinger Shawarma', 'shawarma', 450,
        'Crispy zinger chicken with fresh veggies and special sauce', 'zinger-shawarma', ['bestseller']),
    _Item('chicken-shawarma', 'Chicken Shawarma', 'shawarma', 350,
        'Juicy grilled chicken, salad and garlic mayo in a soft pita', 'chicken-shawarma', []),
    _Item('chicken-cheese-shawarma', 'Chicken Cheese Shawarma', 'shawarma', 420,
        'Chicken shawarma with melted cheese and creamy sauce', 'chicken-cheese-shawarma', []),
    _Item('beef-shawarma', 'Beef Shawarma', 'shawarma', 450,
        'Tender beef strips, onions, pickles and tahini sauce', 'beef-shawarma', []),
    _Item('mutton-shawarma', 'Mutton Shawarma', 'shawarma', 550,
        'Slow cooked mutton with salad and house sauce', 'mutton-shawarma', []),
    _Item('mini-shawarma', 'Mini Shawarma', 'shawarma', 200,
        'Small chicken shawarma, perfect as a quick bite', 'mini-shawarma', []),

    // Burgers
    _Item('zinger-burger', 'Zinger Burger', 'burgers', 450,
        'Crispy fried chicken fillet, lettuce and mayo in a soft bun', 'zinger-burger', ['bestseller', 'spicy']),
    _Item('beef-burger', 'Beef Burger', 'burgers', 550,
        'Juicy beef patty, cheese, lettuce, tomato and special sauce', 'beef-burger', ['bestseller']),
    _Item('double-beef-burger', 'Double Beef Burger', 'burgers', 750,
        'Two beef patties, double cheese and house sauce', 'double-beef-burger', []),
    _Item('chicken-burger', 'Chicken Burger', 'burgers', 380,
        'Grilled chicken patty with fresh veggies and mayo', 'chicken-burger', []),
    _Item('cheese-burger', 'Cheese Burger', 'burgers', 480,
        'Beef patty with a double slice of melted cheese', 'cheese-burger', []),
    _Item('double-zinger-burger', 'Double Zinger Burger', 'burgers', 650,
        'Two crispy chicken fillets, cheese and spicy mayo', 'double-zinger-burger', ['spicy']),
    _Item('bbq-burger', 'BBQ Burger', 'burgers', 580,
        'Beef patty with smoky BBQ sauce and onion rings', 'bbq-burger', []),

    // Pizza (medium)
    _Item('chicken-tikka-pizza', 'Chicken Tikka Pizza', 'pizza', 1200,
        'Tikka chicken, onions, green peppers and mozzarella', 'chicken-tikka-pizza', ['bestseller']),
    _Item('fajita-pizza', 'Fajita Pizza', 'pizza', 1250,
        'Fajita chicken, capsicum, onions and melted cheese', 'fajita-pizza', []),
    _Item('cheese-lover-pizza', 'Cheese Lover Pizza', 'pizza', 1150,
        'Extra mozzarella and cheddar on a soft crust', 'cheese-lover-pizza', []),
    _Item('pepperoni-pizza', 'Pepperoni Pizza', 'pizza', 1400,
        'Beef pepperoni with mozzarella and tomato sauce', 'pepperoni-pizza', []),
    _Item('veggie-pizza', 'Veggie Pizza', 'pizza', 1100,
        'Mushrooms, olives, capsicum, onions and cheese', 'veggie-pizza', []),

    // Rolls & sandwiches
    _Item('zinger-paratha-roll', 'Zinger Paratha Roll', 'rolls', 330,
        'Crispy zinger chicken, salad and sauce in a crispy paratha', 'zinger-paratha-roll', ['spicy']),
    _Item('chicken-paratha-roll', 'Chicken Paratha Roll', 'rolls', 300,
        'Grilled chicken, onions and chutney in a fresh paratha', 'chicken-paratha-roll', []),
    _Item('seekh-kebab-roll', 'Seekh Kebab Roll', 'rolls', 380,
        'Smoky seekh kebab, onions and mint chutney in a paratha', 'seekh-kebab-roll', []),
    _Item('malai-boti-roll', 'Malai Boti Roll', 'rolls', 400,
        'Creamy malai boti chicken with salad in a paratha', 'malai-boti-roll', []),
    _Item('club-sandwich', 'Club Sandwich', 'rolls', 450,
        'Chicken, egg, cheese and salad in toasted bread', 'club-sandwich', []),

    // Roti Salan
    _Item('chicken-karahi-half', 'Chicken Karahi (Half)', 'desi', 1200,
        'Half portion of chicken karahi cooked with tomatoes, ginger and green chillies', 'chicken-karahi-half', ['bestseller']),
    _Item('chicken-handi-half', 'Chicken Handi (Half)', 'desi', 1100,
        'Half portion of creamy chicken handi with rich spices', 'chicken-handi-half', []),
    _Item('beef-nihari', 'Beef Nihari', 'desi', 650,
        'Slow cooked beef nihari in a rich spiced gravy', 'beef-nihari', []),
    _Item('daal-mash', 'Daal Mash', 'desi', 350,
        'Creamy daal mash with a garlic and butter tadka', 'daal-mash', []),
    _Item('chicken-biryani', 'Chicken Biryani', 'desi', 450,
        'Fragrant rice layered with spiced chicken', 'chicken-biryani', []),
    _Item('roti', 'Roti', 'desi', 30, 'Fresh tandoori roti', 'roti', []),
    _Item('naan', 'Naan', 'desi', 50, 'Soft fresh naan', 'naan', []),
    _Item('plain-paratha', 'Plain Paratha', 'desi', 80, 'Crispy layered paratha', 'plain-paratha', []),

    // Fries & sides
    _Item('french-fries', 'French Fries', 'sides', 200,
        'Crispy golden fries with ketchup', 'french-fries', []),
    _Item('masala-fries', 'Masala Fries', 'sides', 230,
        'Crispy fries tossed in spicy masala', 'masala-fries', ['spicy']),
    _Item('loaded-fries', 'Loaded Fries', 'sides', 450,
        'Fries with chicken, cheese sauce and jalapenos', 'loaded-fries', ['bestseller']),
    _Item('chicken-nuggets', 'Chicken Nuggets (6 pcs)', 'sides', 380,
        'Crispy golden chicken nuggets with dip', 'chicken-nuggets', []),
    _Item('onion-rings', 'Onion Rings', 'sides', 250,
        'Crunchy battered onion rings with dip', 'onion-rings', []),

    // Deals
    _Item('burger-combo', 'Burger Combo', 'deals', 750,
        'Zinger burger, regular fries and a 345ml drink', 'burger-combo', ['bestseller']),
    _Item('shawarma-combo', 'Shawarma Combo', 'deals', 650,
        'Zinger shawarma, regular fries and a 345ml drink', 'shawarma-combo', []),
    _Item('student-deal', 'Student Deal', 'deals', 500,
        'Chicken burger and a 345ml drink', 'student-deal', []),

    // Drinks
    _Item('pepsi', 'Pepsi', 'drinks', 120, 'Chilled 345ml can', 'pepsi', []),
    _Item('coca-cola', 'Coca-Cola', 'drinks', 120, 'Chilled 345ml can', 'coca-cola', []),
    _Item('seven-up', '7UP', 'drinks', 120, 'Chilled 345ml can', 'seven-up', []),
    _Item('sprite', 'Sprite', 'drinks', 120, 'Chilled 345ml can', 'sprite', []),
    _Item('fanta', 'Fanta', 'drinks', 120, 'Chilled 345ml can', 'fanta', []),
    _Item('mountain-dew', 'Mountain Dew', 'drinks', 120, 'Chilled 345ml can', 'mountain-dew', []),
    _Item('mirinda', 'Mirinda', 'drinks', 120, 'Chilled 345ml can', 'mirinda', []),
    _Item('mineral-water', 'Mineral Water', 'drinks', 80, '500ml bottle', 'mineral-water', []),
    _Item('pepsi-1-5l', 'Pepsi 1.5L', 'drinks', 280, 'Chilled 1.5 litre bottle', 'pepsi-1-5l', []),
    _Item('mint-margarita', 'Mint Margarita', 'drinks', 250,
        'Fresh mint, lemon and soda, served chilled', 'mint-margarita', []),
    _Item('mango-shake', 'Mango Shake', 'drinks', 330,
        'Thick shake made with fresh mango and ice cream', 'mango-shake', []),
    _Item('oreo-shake', 'Oreo Shake', 'drinks', 380,
        'Creamy shake blended with Oreo biscuits', 'oreo-shake', []),
    _Item('cold-coffee', 'Cold Coffee', 'drinks', 380,
        'Chilled coffee blended with ice cream', 'cold-coffee', []),

    // Desserts & ice cream
    _Item('chocolate-brownie', 'Chocolate Brownie', 'desserts', 250,
        'Warm fudgy chocolate brownie', 'chocolate-brownie', []),
    _Item('brownie-ice-cream', 'Brownie with Ice Cream', 'desserts', 350,
        'Warm brownie topped with vanilla ice cream', 'brownie-ice-cream', ['bestseller']),
    _Item('vanilla-ice-cream', 'Vanilla Ice Cream', 'desserts', 250,
        'Two scoops of creamy vanilla ice cream', 'vanilla-ice-cream', []),
    _Item('chocolate-ice-cream', 'Chocolate Ice Cream', 'desserts', 250,
        'Two scoops of rich chocolate ice cream', 'chocolate-ice-cream', []),
    _Item('kulfi', 'Kulfi', 'desserts', 200,
        'Traditional creamy kulfi', 'kulfi', []),
    _Item('gulab-jamun', 'Gulab Jamun (2 pcs)', 'desserts', 200,
        'Soft sweet dumplings in sugar syrup', 'gulab-jamun', []),
    _Item('kheer', 'Kheer', 'desserts', 220,
        'Creamy rice pudding with nuts', 'kheer', []),
  ];

  static int get itemCount => _items.length;

  /// Writes all categories, DELETES the current menu items, and writes the
  /// sample items. Returns how many items were written.
  static Future<int> replaceMenu() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    final old = await db.collection('menu_items').get();
    for (final doc in old.docs) {
      batch.delete(doc.reference);
    }

    for (final c in _categories) {
      batch.set(
        db.collection('categories').doc(c.id),
        {'name': c.name, 'iconUrl': '', 'sortOrder': c.order},
        SetOptions(merge: true),
      );
    }

    for (final i in _items) {
      batch.set(db.collection('menu_items').doc(i.id), {
        'name': i.name,
        'description': i.description,
        'price': i.price.toDouble(),
        'imageUrl': _imageUrl(i.photoKey),
        'categoryId': i.categoryId,
        'isAvailable': true,
        'tags': i.tags,
      });
    }

    await batch.commit();
    return _items.length;
  }

  /// Only refreshes the photo links (use after uploading more photos).
  /// Keeps every other change you made to the items.
  static Future<int> updatePhotosOnly() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final i in _items) {
      batch.set(
        db.collection('menu_items').doc(i.id),
        {'imageUrl': _imageUrl(i.photoKey)},
        SetOptions(merge: true),
      );
    }
    await batch.commit();
    return _items.length;
  }
}

class _Cat {
  final String id;
  final String name;
  final int order;
  const _Cat(this.id, this.name, this.order);
}

class _Item {
  final String id;
  final String name;
  final String categoryId;
  final int price;
  final String description;
  final String photoKey;
  final List<String> tags;
  const _Item(this.id, this.name, this.categoryId, this.price, this.description,
      this.photoKey, this.tags);
}