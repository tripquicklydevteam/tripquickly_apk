import 'dart:typed_data';

import 'package:flutter/widgets.dart' show StringCharacters;

class UserProfile {
  const UserProfile({
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.email = '',
    this.gender,
    this.birthDate,
    this.photo,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String? gender;
  final DateTime? birthDate;

  /// The image file, or null when there is no photo.
  final Uint8List? photo;

  String get fullName => '$firstName $lastName'.trim();

  /// "RB" for Rahul Bera, from the first and the last word of the name.
  String get initials {
    final words = fullName.split(RegExp(r'\s+'));
    if (words.first.isEmpty) return '';
    return [
      words.first,
      if (words.length > 1) words.last,
    ].map((word) => word.characters.first.toUpperCase()).join();
  }
}

class Traveller {
  const Traveller({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
  });

  final String id;
  final String name;
  final int age;
  final String gender;

  bool get isChild => age < 12;
}

/// Why TQ Coins came in or were used.
enum CoinReason {
  welcome('Welcome bonus'),
  referral('Referral bonus'),
  used('Used on booking'),
  refund('Booking cancelled - amount credited');

  const CoinReason(this.title);

  final String title;
}

/// One line of the TQ Coin history. Coins used are negative.
class CoinEntry {
  const CoinEntry({
    required this.reason,
    required this.details,
    required this.coins,
    required this.date,
  });

  final CoinReason reason;

  /// Such as the booking they were used on.
  final String details;
  final int coins;
  final DateTime date;

  String get title => reason.title;
}

enum NoticeKind { booking, payment, coins, offer }

class AppNotice {
  const AppNotice({
    required this.kind,
    required this.title,
    required this.message,
    required this.date,
    this.bookingId,
    this.isRead = false,
  });

  final NoticeKind kind;
  final String title;
  final String message;
  final DateTime date;
  final String? bookingId;
  final bool isRead;

  AppNotice get read => AppNotice(
    kind: kind,
    title: title,
    message: message,
    date: date,
    bookingId: bookingId,
    isRead: true,
  );
}

/// Written by the user. New reviews wait for the team's approval.
class Review {
  const Review({
    required this.bookingId,
    required this.listingId,
    required this.listingTitle,
    required this.stars,
    required this.text,
    required this.date,
  });

  final String bookingId;
  final String listingId;
  final String listingTitle;
  final int stars;
  final String text;
  final DateTime date;
}

class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.amount,
    required this.minimum,
  });

  final String code;
  final String title;
  final int amount;

  /// Smallest booking value it can be used on.
  final int minimum;
}
