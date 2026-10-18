import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MascotDecorationScreen extends StatefulWidget {
  final int initialCoins;

  const MascotDecorationScreen({super.key, required this.initialCoins});

  @override
  State<MascotDecorationScreen> createState() => _MascotDecorationScreenState();
}

class _MascotDecorationScreenState extends State<MascotDecorationScreen> {
  late int _coins;
  late Set<String> _purchasedItems;

  final List<Item> _accessories = [
    Item(name: 'Baseball Cap', price: 150),
    Item(name: 'Party Hat', price: 225),
    Item(name: 'Headphones', price: 270),
    Item(name: 'Glasses', price: 255),
    Item(name: 'Antennae Upgrade', price: 360),
    Item(name: 'Bow Tie', price: 180),
    Item(name: 'Colorful Scarf', price: 225),
    Item(name: 'Jacket/Vest', price: 330),
    Item(name: 'Wristbands', price: 150),
    Item(name: 'Hover Boots', price: 450),
  ];

  final List<Item> _roomDecors = [
    Item(name: 'Futuristic Tech Lab', price: 540),
    Item(name: 'Cozy Room with Plants', price: 450),
    Item(name: 'Space Station/Galaxy', price: 600),
    Item(name: 'Minimalist Modern Style', price: 390),
    Item(name: 'Nature Inspired Scene', price: 420),
    Item(name: 'Robot Charging Station', price: 330),
    Item(name: 'Bean Bag/Futuristic Chair', price: 270),
    Item(name: 'Neon Lights/LED Strips', price: 300),
    Item(name: 'Floating Holograms/Orbs', price: 345),
    Item(name: 'Achi’s Robot Friends', price: 390),
  ];

  @override
  void initState() {
    super.initState();
    _coins = widget.initialCoins;
    _purchasedItems = <String>{};
    _loadPurchasedData();
  }

  Future<void> _loadPurchasedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCoins = prefs.getInt('coins');
    final savedPurchased = prefs.getStringList('purchasedItems');

    setState(() {
      _coins = savedCoins ?? _coins;
      _purchasedItems = savedPurchased?.toSet() ?? <String>{};
    });
  }

  Future<void> _savePurchasedData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coins', _coins);
    await prefs.setStringList('purchasedItems', _purchasedItems.toList());
  }

  Future<void> _confirmPurchase(Item item) async {
    if (_purchasedItems.contains(item.name)) {
      _showSnackBar('You already own ${item.name}!');
      return;
    }

    if (_coins < item.price) {
      _showSnackBar('Not enough coins to purchase this item!');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Purchase'),
        content: Text('Do you want to buy "${item.name}" for ${item.price} coins?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Buy')),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _coins -= item.price;
        _purchasedItems.add(item.name);
      });
      await _savePurchasedData();
      _showSnackBar('You purchased ${item.name} for ${item.price} coins!');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  Widget _buildItemCard(Item item) {
    final bool isPurchased = _purchasedItems.contains(item.name);
    final isLightMode = Theme.of(context).brightness == Brightness.light;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        title: Text(
          item.name,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Price: ${item.price} coins',
          style: TextStyle(
            color: Colors.grey[800],
          ),
        ),
        trailing: ElevatedButton(
          onPressed: isPurchased ? null : () => _confirmPurchase(item),
          style: ElevatedButton.styleFrom(
            backgroundColor: isPurchased
                ? Colors.grey
                : isLightMode
                ? Colors.black
                : Colors.deepPurple,
          ),
          child: Text(
            isPurchased ? 'Owned' : 'Buy',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    Navigator.pop(context, {'coins': _coins, 'purchasedItems': _purchasedItems.toList()});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Decorate Mascot Achi'),
        backgroundColor: Colors.deepPurple,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'Coins: $_coins',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 12),
          _sectionTitle('Accessories'),
          ..._accessories.map(_buildItemCard),

          const SizedBox(height: 24),
          _sectionTitle('Room Decorations'),
          ..._roomDecors.map(_buildItemCard),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }
}

class Item {
  final String name;
  final int price;

  Item({required this.name, required this.price});
}


