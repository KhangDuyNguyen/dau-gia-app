import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/features/auction/auction_validators.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/services/auction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 19, 10);

  AuctionModel make(
    String id, {
    String title = 'Sản phẩm',
    String category = 'Điện tử',
    int price = 100000,
    Duration endsIn = const Duration(hours: 1),
    String status = AuctionStatus.active,
    DateTime? createdAt,
    int bidCount = 0,
  }) {
    return AuctionModel(
      id: id,
      title: title,
      description: 'mô tả',
      category: category,
      startingPrice: price,
      currentPrice: price,
      bidIncrement: 10000,
      sellerId: 'seller',
      sellerName: 'Đạt',
      startTime: now.subtract(const Duration(hours: 1)),
      endTime: now.add(endsIn),
      status: status,
      createdAt: createdAt,
      bidCount: bidCount,
    );
  }

  group('AuctionModel', () {
    test('effectiveStatusAt: phiên active quá giờ được tính là ended', () {
      expect(make('a').effectiveStatusAt(now), AuctionStatus.active);
      expect(
        make('b', endsIn: const Duration(minutes: -1)).effectiveStatusAt(now),
        AuctionStatus.ended,
      );
      expect(
        make('c', status: AuctionStatus.cancelled).effectiveStatusAt(now),
        AuctionStatus.cancelled,
      );
    });

    test('canOwnerModify chỉ đúng với chủ phiên, chưa có bid, còn mở', () {
      expect(make('a').canOwnerModify('seller', now), isTrue);
      expect(make('a').canOwnerModify('other', now), isFalse);
      expect(make('a').canOwnerModify(null, now), isFalse);
      expect(make('a', bidCount: 1).canOwnerModify('seller', now), isFalse);
      expect(
        make('a', status: AuctionStatus.cancelled).canOwnerModify('seller', now),
        isFalse,
      );
      expect(
        make(
          'a',
          endsIn: const Duration(seconds: -1),
        ).canOwnerModify('seller', now),
        isFalse,
      );
    });

    test('phiên đã hủy không còn nhận giá', () {
      expect(make('a', status: AuctionStatus.cancelled).isEndedAt(now), isTrue);
    });

    test('startPrice/minStep là tên khác của startingPrice/bidIncrement', () {
      final a = make('a', price: 500000);
      expect(a.startPrice, 500000);
      expect(a.minStep, 10000);
    });
  });

  group('AuctionFilter.apply', () {
    final items = [
      make(
        '1',
        title: 'Đồng hồ cổ Seiko',
        category: 'Đồ sưu tầm',
        price: 300000,
        endsIn: const Duration(hours: 5),
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      make(
        '2',
        title: 'iPhone 13',
        price: 8000000,
        endsIn: const Duration(minutes: 30),
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      make(
        '3',
        title: 'Laptop Dell',
        price: 5000000,
        endsIn: const Duration(hours: 2),
        createdAt: now,
      ),
      make('4', title: 'Đồng hồ treo tường', endsIn: const Duration(hours: -1)),
      make('5', title: 'Sách', status: AuctionStatus.cancelled),
    ];

    List<String> ids(AuctionFilter f) =>
        f.apply(items, now).map((a) => a.id).toList();

    test('tìm theo tên không phân biệt hoa thường và dấu', () {
      expect(ids(const AuctionFilter(keyword: 'dong ho')), ['4', '1']);
      expect(ids(const AuctionFilter(keyword: 'IPHONE')), ['2']);
      expect(ids(const AuctionFilter(keyword: 'Đồng  Hồ cổ')), ['1']);
    });

    test('lọc theo trạng thái dùng trạng thái thực tế', () {
      expect(ids(const AuctionFilter(status: AuctionStatus.active)), [
        '2',
        '3',
        '1',
      ]);
      expect(ids(const AuctionFilter(status: AuctionStatus.ended)), ['4']);
      expect(ids(const AuctionFilter(status: AuctionStatus.cancelled)), ['5']);
    });

    test('lọc theo danh mục', () {
      expect(ids(const AuctionFilter(category: 'Đồ sưu tầm')), ['1']);
    });

    test('sắp xếp', () {
      const active = AuctionFilter(status: AuctionStatus.active);
      expect(ids(active.copyWith(sort: AuctionSort.priceLowToHigh)), [
        '1',
        '3',
        '2',
      ]);
      expect(ids(active.copyWith(sort: AuctionSort.priceHighToLow)), [
        '2',
        '3',
        '1',
      ]);
      expect(ids(active.copyWith(sort: AuctionSort.newest)), ['3', '2', '1']);
    });

    test('copyWith có thể xóa danh mục/trạng thái về null', () {
      const f = AuctionFilter(category: 'Sách', status: AuctionStatus.ended);
      final cleared = f.copyWith(clearCategory: true, clearStatus: true);
      expect(cleared.category, isNull);
      expect(cleared.status, isNull);
      expect(cleared, const AuctionFilter());
    });
  });

  test('normalizeSearchText bỏ dấu tiếng Việt', () {
    expect(normalizeSearchText('  Đồng HỒ   Cổ  '), 'dong ho co');
    expect(normalizeSearchText('Áo khoác Ưu đãi'), 'ao khoac uu dai');
  });

  group('AuctionValidators', () {
    test('parseMoney chấp nhận dấu chấm/phẩy và ký hiệu tiền', () {
      expect(AuctionValidators.parseMoney('1.500.000'), 1500000);
      expect(AuctionValidators.parseMoney('1,500,000 ₫'), 1500000);
      expect(AuctionValidators.parseMoney('abc'), isNull);
    });

    test('tên và mô tả', () {
      expect(AuctionValidators.title(''), isNotNull);
      expect(AuctionValidators.title('ab'), isNotNull);
      expect(AuctionValidators.title('iPhone 13'), isNull);
      expect(AuctionValidators.description('ngắn'), isNotNull);
      expect(AuctionValidators.description('Mô tả đủ dài để hợp lệ'), isNull);
    });

    test('danh mục phải thuộc danh sách', () {
      expect(AuctionValidators.category(null), isNotNull);
      expect(AuctionValidators.category('Xe hơi'), isNotNull);
      expect(AuctionValidators.category(AppConstants.categories.first), isNull);
    });

    test('giá khởi điểm và bước giá', () {
      expect(AuctionValidators.startPrice(''), isNotNull);
      expect(AuctionValidators.startPrice('500'), isNotNull);
      expect(AuctionValidators.startPrice('100.000'), isNull);
      expect(AuctionValidators.minStep('0', '100000'), isNotNull);
      expect(AuctionValidators.minStep('200000', '100000'), isNotNull);
      expect(AuctionValidators.minStep('10000', '100000'), isNull);
    });

    test('thời gian kết thúc từ 5 phút đến 30 ngày', () {
      expect(AuctionValidators.endTime(null, now), isNotNull);
      expect(
        AuctionValidators.endTime(now.add(const Duration(minutes: 2)), now),
        isNotNull,
      );
      expect(
        AuctionValidators.endTime(now.add(const Duration(days: 31)), now),
        isNotNull,
      );
      expect(
        AuctionValidators.endTime(now.add(const Duration(days: 1)), now),
        isNull,
      );
    });

    test('URL ảnh không bắt buộc nhưng phải là http(s)', () {
      expect(AuctionValidators.imageUrl(''), isNull);
      expect(AuctionValidators.imageUrl('ftp://x.com/a.jpg'), isNotNull);
      expect(AuctionValidators.imageUrl('https://picsum.photos/200'), isNull);
    });
  });
}
