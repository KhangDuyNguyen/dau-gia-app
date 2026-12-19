// Script tạo 12 phiên đấu giá mẫu để demo. Phụ trách: Đạt.
//
// Firestore rules chỉ cho tạo phiên khi đã đăng nhập và `sellerId` = uid của
// người tạo, nên script chạy như một app Flutter: đăng nhập bằng tài khoản
// demo rồi ghi dữ liệu. Tài khoản truyền qua --dart-define, KHÔNG ghi vào code.
//
// Cách chạy (máy ảo/điện thoại đang mở, đã có lib/firebase_options.dart):
//
//   flutter run -t tools/seed_auctions.dart `
//     --dart-define=SEED_EMAIL=demo@example.com `
//     --dart-define=SEED_PASSWORD=matkhau123
//
// Tài khoản phải tồn tại và đã xác minh email (đăng ký trong app trước).
// Mỗi lần chạy sẽ THÊM 12 phiên mới (endTime tính từ lúc chạy). Muốn chạy lại
// sạch thì xóa collection `auctions` trên Firebase Console trước.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dau_gia_app/core/constants/app_constants.dart';
import 'package:dau_gia_app/firebase_options.dart';
import 'package:dau_gia_app/models/auction_model.dart';
import 'package:dau_gia_app/services/firebase/firebase_auction_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

const _email = String.fromEnvironment('SEED_EMAIL');
const _password = String.fromEnvironment('SEED_PASSWORD');

/// Dữ liệu mẫu: (tên, mô tả, danh mục, giá khởi điểm, bước giá, thời lượng,
/// seed ảnh picsum). Thời lượng khác nhau để demo sắp xếp "Sắp kết thúc".
typedef SeedItem = ({
  String title,
  String description,
  String category,
  int startPrice,
  int minStep,
  Duration duration,
  String imageSeed,
});

const List<SeedItem> seedItems = [
  (
    title: 'iPhone 13 128GB xanh dương',
    description:
        'Máy chính hãng VN/A, pin 89%, ngoại hình 98%, đủ hộp sạc cáp. '
        'Không lỗi lầm, chưa sửa chữa.',
    category: 'Điện tử',
    startPrice: 8000000,
    minStep: 100000,
    duration: Duration(minutes: 30),
    imageSeed: 'iphone13',
  ),
  (
    title: 'Laptop Dell Latitude 7490 i5 8GB',
    description:
        'Core i5-8350U, RAM 8GB, SSD 256GB, màn 14" FHD. Phù hợp sinh viên '
        'học tập, lập trình nhẹ.',
    category: 'Điện tử',
    startPrice: 5500000,
    minStep: 50000,
    duration: Duration(hours: 3),
    imageSeed: 'dell7490',
  ),
  (
    title: 'Tai nghe Sony WH-1000XM4',
    description:
        'Chống ồn chủ động, pin 30 giờ, còn bảo hành 6 tháng. Tặng kèm túi '
        'đựng chính hãng.',
    category: 'Điện tử',
    startPrice: 3200000,
    minStep: 50000,
    duration: Duration(hours: 8),
    imageSeed: 'sonyxm4',
  ),
  (
    title: 'Áo khoác jean Levi\'s size M',
    description:
        'Áo khoác jean nam Levi\'s Trucker, size M, mặc vài lần, không phai '
        'màu, không rách.',
    category: 'Thời trang',
    startPrice: 450000,
    minStep: 20000,
    duration: Duration(hours: 1),
    imageSeed: 'levis',
  ),
  (
    title: 'Giày Nike Air Force 1 trắng size 42',
    description:
        'Giày chính hãng mua tại store, đi 3 lần, còn hộp và bill. Size 42 '
        '(US 8.5).',
    category: 'Thời trang',
    startPrice: 1200000,
    minStep: 50000,
    duration: Duration(days: 1),
    imageSeed: 'af1',
  ),
  (
    title: 'Túi xách da thật handmade',
    description:
        'Túi da bò thật may tay, màu nâu bò, kích thước 30x22cm, có dây đeo '
        'chéo tháo rời.',
    category: 'Thời trang',
    startPrice: 650000,
    minStep: 20000,
    duration: Duration(days: 2),
    imageSeed: 'leatherbag',
  ),
  (
    title: 'Nồi chiên không dầu Philips 4.1L',
    description:
        'Nồi chiên Philips HD9200, dung tích 4.1L, dùng 6 tháng, hoạt động '
        'tốt, vệ sinh sạch sẽ.',
    category: 'Đồ gia dụng',
    startPrice: 900000,
    minStep: 20000,
    duration: Duration(hours: 5),
    imageSeed: 'airfryer',
  ),
  (
    title: 'Máy pha cà phê Delonghi',
    description:
        'Máy pha espresso Delonghi EC685, có vòi đánh sữa, kèm tamper và '
        'ca đánh sữa inox.',
    category: 'Đồ gia dụng',
    startPrice: 2800000,
    minStep: 50000,
    duration: Duration(days: 3),
    imageSeed: 'espresso',
  ),
  (
    title: 'Bộ sách Harry Potter 7 tập (NXB Trẻ)',
    description:
        'Trọn bộ 7 tập bản tiếng Việt NXB Trẻ, giấy còn đẹp, không ghi chú, '
        'có kệ đựng.',
    category: 'Sách',
    startPrice: 700000,
    minStep: 20000,
    duration: Duration(hours: 12),
    imageSeed: 'harrypotter',
  ),
  (
    title: 'Sách "Clean Code" - Robert C. Martin',
    description:
        'Bản tiếng Anh bìa mềm, đọc một lần, như mới. Sách gối đầu giường '
        'cho lập trình viên.',
    category: 'Sách',
    startPrice: 250000,
    minStep: 10000,
    duration: Duration(days: 4),
    imageSeed: 'cleancode',
  ),
  (
    title: 'Đồng hồ cơ Seiko 5 cổ năm 1975',
    description:
        'Đồng hồ cơ Seiko 5 automatic sản xuất năm 1975, máy chạy ổn định, '
        'mặt số nguyên bản, dây da mới.',
    category: 'Đồ sưu tầm',
    startPrice: 2000000,
    minStep: 100000,
    duration: Duration(days: 5),
    imageSeed: 'seiko',
  ),
  (
    title: 'Bộ tem Việt Nam 1980-1990 (120 con)',
    description:
        'Album 120 con tem Việt Nam giai đoạn 1980-1990, nhiều chủ đề: động '
        'vật, hoa, thể thao. Tem còn mới.',
    category: 'Đồ sưu tầm',
    startPrice: 1500000,
    minStep: 50000,
    duration: Duration(days: 7),
    imageSeed: 'stamps',
  ),
  (
    title: 'Xe đạp gấp Fornix 20 inch',
    description:
        'Xe đạp gấp khung nhôm, 7 tốc độ Shimano, nặng 12kg, đã bảo dưỡng. '
        'Phù hợp đi học, đi làm.',
    category: 'Khác',
    startPrice: 1800000,
    minStep: 50000,
    duration: Duration(hours: 20),
    imageSeed: 'foldingbike',
  ),
];

/// Tạo danh sách AuctionModel từ [seedItems] (tách riêng để dễ kiểm tra).
List<AuctionModel> buildSeedAuctions({
  required String sellerId,
  required String sellerName,
  required DateTime now,
}) {
  return [
    for (final item in seedItems)
      AuctionModel(
        id: '',
        title: item.title,
        description: item.description,
        category: item.category,
        imageUrl: 'https://picsum.photos/seed/${item.imageSeed}/800/600',
        startingPrice: item.startPrice,
        currentPrice: item.startPrice,
        bidIncrement: item.minStep,
        sellerId: sellerId,
        sellerName: sellerName,
        startTime: now,
        endTime: now.add(item.duration),
        status: AuctionStatus.active,
        createdAt: now,
      ),
  ];
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final log = ValueNotifier<List<String>>([]);
  void write(String line) {
    debugPrint('[seed] $line');
    log.value = [...log.value, line];
  }

  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Seed dữ liệu đấu giá')),
        body: ValueListenableBuilder<List<String>>(
          valueListenable: log,
          builder: (_, lines, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final l in lines) Text(l)],
          ),
        ),
      ),
    ),
  );

  if (_email.isEmpty || _password.isEmpty) {
    write('Thiếu SEED_EMAIL / SEED_PASSWORD (xem hướng dẫn đầu file).');
    return;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _email,
      password: _password,
    );
    final user = cred.user!;
    final name = (user.displayName ?? '').trim().isNotEmpty
        ? user.displayName!.trim()
        : _email.split('@').first;
    write('Đăng nhập: ${user.email} (uid ${user.uid})');

    final service = FirestoreAuctionService(db: FirebaseFirestore.instance);
    final auctions = buildSeedAuctions(
      sellerId: user.uid,
      sellerName: name,
      now: DateTime.now(),
    );
    for (final a in auctions) {
      final id = await service.createAuction(a);
      write('✓ ${a.title}  →  $id');
    }
    write('Xong: đã tạo ${auctions.length} phiên. Có thể đóng app này.');
  } catch (e) {
    write('Lỗi: $e');
  }
}
