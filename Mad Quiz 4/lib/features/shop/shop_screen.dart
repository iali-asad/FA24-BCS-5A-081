import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../core/storage_manager.dart';
import '../../models/shop_model.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int coins = StorageManager.getCoins();
  String equippedBall = StorageManager.getEquippedBall();
  String equippedPaddle = StorageManager.getEquippedPaddle();
  List<String> purchased = StorageManager.getPurchasedItems();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('GAME MARKET & SKINS', style: TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: AppColors.neonYellow, size: 20),
                const SizedBox(width: 6),
                Text('$coins', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('BALL SKINS', style: TextStyle(color: AppColors.neonCyan, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: ShopData.ballSkins.length,
              itemBuilder: (context, index) {
                final item = ShopData.ballSkins[index];
                bool isPurchased = purchased.contains(item.id);
                bool isEquipped = equippedBall == item.id;

                return _itemCard(item, isPurchased, isEquipped, () => _handleItemAction(item));
              },
            ),
            const SizedBox(height: 24),
            const Text('BOUNCER PADDLE SKINS', style: TextStyle(color: AppColors.neonPink, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: ShopData.paddleSkins.length,
              itemBuilder: (context, index) {
                final item = ShopData.paddleSkins[index];
                bool isPurchased = purchased.contains(item.id);
                bool isEquipped = equippedPaddle == item.id;

                return _itemCard(item, isPurchased, isEquipped, () => _handleItemAction(item));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(ShopItemModel item, bool isPurchased, bool isEquipped, VoidCallback onTap) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEquipped ? AppColors.neonGreen : item.primaryColor,
          width: isEquipped ? 2.5 : 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(item.icon, color: item.primaryColor, size: 36),
          Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isEquipped ? AppColors.neonGreen : item.primaryColor,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(32),
              padding: EdgeInsets.zero,
            ),
            onPressed: onTap,
            child: Text(
              isEquipped
                  ? 'EQUIPPED'
                  : isPurchased
                      ? 'EQUIP'
                      : 'BUY ${item.price} COINS',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _handleItemAction(ShopItemModel item) {
    bool isPurchased = purchased.contains(item.id);
    if (isPurchased) {
      setState(() {
        if (item.type == 'ball') {
          equippedBall = item.id;
          StorageManager.setEquippedBall(item.id);
        } else {
          equippedPaddle = item.id;
          StorageManager.setEquippedPaddle(item.id);
        }
      });
    } else {
      if (coins >= item.price) {
        setState(() {
          coins -= item.price;
          StorageManager.setCoins(coins);
          StorageManager.addPurchasedItem(item.id);
          purchased.add(item.id);
          if (item.type == 'ball') {
            equippedBall = item.id;
            StorageManager.setEquippedBall(item.id);
          } else {
            equippedPaddle = item.id;
            StorageManager.setEquippedPaddle(item.id);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name} unlocked & equipped!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough coins!')));
      }
    }
  }
}
