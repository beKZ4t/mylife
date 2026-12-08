import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Иконки категорий, привычек и типов счетов по строковому ключу (хранится в БД).
class AppIcons {
  AppIcons._();

  static const Map<String, IconData> byKey = {
    'salary': CupertinoIcons.briefcase_fill,
    'work': CupertinoIcons.hammer_fill,
    'bonus': CupertinoIcons.star_fill,
    'gift': CupertinoIcons.gift_fill,
    'other': CupertinoIcons.circle_grid_3x3_fill,
    'grocery': CupertinoIcons.cart_fill,
    'fuel': Icons.local_gas_station_rounded,
    'taxi': CupertinoIcons.car_detailed,
    'lunch': Icons.restaurant_rounded,
    'shopping': CupertinoIcons.bag_fill,
    'fun': CupertinoIcons.film_fill,
    'utilities': CupertinoIcons.house_fill,
    'loan': CupertinoIcons.creditcard_fill,
    'installment': CupertinoIcons.calendar_badge_plus,
    'health': CupertinoIcons.heart_fill,
    'circle': CupertinoIcons.circle_fill,
    // привычки
    'check': CupertinoIcons.checkmark_alt,
    'water': Icons.water_drop_rounded,
    'gym': Icons.fitness_center_rounded,
    'walk': Icons.directions_walk_rounded,
    'book': CupertinoIcons.book_fill,
    'lang': CupertinoIcons.globe,
    'sleep': CupertinoIcons.moon_fill,
    'meditate': Icons.self_improvement_rounded,
    'food': Icons.restaurant_menu_rounded,
    'nosmoke': Icons.smoke_free_rounded,
    'code': Icons.code_rounded,
    'money': CupertinoIcons.money_dollar_circle_fill,
  };

  static const habitKeys = [
    'check', 'water', 'gym', 'walk', 'book', 'lang', 'sleep', 'meditate',
    'food', 'nosmoke', 'code', 'money', 'heart',
  ];

  static IconData of(String? key) =>
      byKey[key] ?? (key == 'heart' ? CupertinoIcons.heart_fill : CupertinoIcons.circle_fill);

  static const accountTypes = {
    'cash': 'Наличные',
    'card': 'Банковская карта',
    'bank': 'Банковский счёт',
    'savings': 'Сберегательный счёт',
    'other': 'Другое',
  };

  static IconData accountType(String t) => switch (t) {
        'cash' => CupertinoIcons.money_dollar,
        'card' => CupertinoIcons.creditcard_fill,
        'bank' => CupertinoIcons.building_2_fill,
        'savings' => CupertinoIcons.lock_shield_fill,
        _ => CupertinoIcons.square_stack_3d_up_fill,
      };

  static const defaultBanks = ['Отбасы банк', 'Kaspi Bank', 'Halyk Bank', 'Freedom Bank'];
}
