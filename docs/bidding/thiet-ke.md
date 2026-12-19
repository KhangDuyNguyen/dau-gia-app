# Design Document

## Introduction

This document describes the architecture for the Bidding Module, which enables real-time auction bidding with atomic transaction guarantees, live updates, countdown timers, and automatic session closure. The design follows the existing Flutter + Firebase architecture using Provider pattern for state management, service layer for business logic, and Firestore for data persistence.

## Overview

This document describes the architecture for the Bidding Module, which enables real-time auction bidding with atomic transaction guarantees, live updates, countdown timers, and automatic session closure. The design follows the existing Flutter + Firebase architecture using Provider pattern for state management, service layer for business logic, and Firestore for data persistence.

## Architecture

### High-Level Architecture

The Bidding Module follows a layered architecture pattern:

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ BidPanel     │  │ BidHistory   │  │ Countdown    │      │
│  │ Widget       │  │ List Widget  │  │ Timer Widget │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
└─────────┼──────────────────┼──────────────────┼─────────────┘
          │                  │                  │
┌─────────┼──────────────────┼──────────────────┼─────────────┐
│         ▼                  ▼                  ▼              │
│                   State Management Layer                     │
│                   ┌──────────────────┐                       │
│                   │   BidProvider    │                       │
│                   │ (ChangeNotifier) │                       │
│                   └────────┬─────────┘                       │
└────────────────────────────┼───────────────────────────────-─┘
                             │
┌────────────────────────────┼───────────────────────────────-─┐
│                            ▼                                  │
│                    Business Logic Layer                       │
│                    ┌──────────────┐                           │
│                    │  BidService  │                           │
│                    └──────┬───────┘                           │
└───────────────────────────┼───────────────────────────────────┘
                            │
┌───────────────────────────┼───────────────────────────────────┐
│                           ▼                                    │
│                      Data Layer                                │
│         ┌──────────────────────────────────┐                  │
│         │        Firestore Database        │                  │
│         │  auctions/{id}/bids/{bidId}      │                  │
│         └──────────────────────────────────┘                  │
└────────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### Component Responsibilities

#### 1. **BidModel** (Data Model)
- Immutable data class representing a single bid
- Provides serialization/deserialization for Firestore
- Located: `lib/models/bid_model.dart`

#### 2. **BidService** (Business Logic)
- Handles all Firestore operations for bids
- Executes atomic transactions for bid placement
- Provides real-time streams for bids and auction updates
- Validates business rules before placing bids
- Located: `lib/services/bid_service.dart`

#### 3. **BidProvider** (State Management)
- Extends ChangeNotifier for reactive UI updates
- Manages loading states, error messages, and user actions
- Coordinates between UI and BidService
- Exposes streams and methods for widgets
- Located: `lib/providers/bid_provider.dart`

#### 4. **UI Widgets** (Presentation)
- **BidPanel**: Main bidding interface with quick bid button and manual input
- **BidHistoryList**: Scrollable list of previous bids
- **CountdownTimer**: Display time remaining until auction ends
- Located: `lib/features/bidding/widgets/`

## Data Models

### BidModel

```dart
/// Represents a single bid in an auction
class BidModel {
  const BidModel({
    required this.id,
    required this.auctionId,
    required this.bidderId,
    required this.bidderName,
    required this.amount,
    required this.createdAt,
  });

  final String id;           // Firestore document ID
  final String auctionId;    // Parent auction ID
  final String bidderId;     // User ID who placed the bid
  final String bidderName;   // Display name of bidder
  final int amount;          // Bid amount in VND
  final DateTime createdAt;  // Timestamp when bid was placed

  /// Deserialize from Firestore document
  factory BidModel.fromMap(Map<String, dynamic> map, String id);
  
  /// Serialize to Firestore-compatible map
  Map<String, dynamic> toMap();
  
  /// Create a copy with modified fields
  BidModel copyWith({...});
}
```

**Firestore Path**: `auctions/{auctionId}/bids/{bidId}`

**Field Mapping**:
- `id` → Document ID (not stored in document body)
- `auctionId` → String field
- `bidderId` → String field
- `bidderName` → String field
- `amount` → int field
- `createdAt` → Timestamp field

### Existing AuctionModel Integration

The module integrates with the existing `AuctionModel` which contains:
- `currentPrice`: Updated atomically when bid is placed
- `bidIncrement`: Minimum amount to increase bid
- `highestBidderId`: User ID of current highest bidder
- `highestBidderName`: Display name of highest bidder
- `bidCount`: Total number of bids placed
- `endTime`: When auction expires
- `status`: 'active', 'ended', or 'cancelled'
- `sellerId`: Owner of the auction (cannot bid on own auction)

## Service Layer Design

### BidService Interface

```dart
/// Service for bid operations and real-time updates
class BidService {
  BidService({
    required FirebaseFirestore firestore,
    required AuthService authService,
  });

  final FirebaseFirestore _firestore;
  final AuthService _authService;

  /// Place a bid on an auction with atomic transaction
  /// 
  /// Validates:
  /// - User is authenticated
  /// - User is not the seller
  /// - Auction is active
  /// - Auction has not expired
  /// - Bid amount >= currentPrice + bidIncrement
  /// 
  /// Throws BidException with Vietnamese error message on validation failure
  Future<void> placeBid({
    required String auctionId,
    required int amount,
  });

  /// Watch all bids for an auction in real-time
  /// Returns stream ordered by createdAt descending (newest first)
  /// Limited to 50 most recent bids
  Stream<List<BidModel>> watchBids(String auctionId);

  /// Watch a single auction document for real-time updates
  Stream<AuctionModel?> watchAuction(String auctionId);

  /// Close an auction by updating status to 'ended'
  /// Used for automatic closure when timer expires
  Future<void> closeAuction(String auctionId);
}
```

### Transaction Flow for Bid Placement

```
1. START TRANSACTION
   ├─ Read auction document
   ├─ Validate auction.status == 'active'
   ├─ Validate DateTime.now() < auction.endTime
   ├─ Validate amount >= auction.currentPrice + auction.bidIncrement
   ├─ Validate bidderId != auction.sellerId
   ├─ Validate user is authenticated
   │
2. IF ALL VALIDATIONS PASS
   ├─ Create new bid document at auctions/{auctionId}/bids/{bidId}
   │  └─ Fields: auctionId, bidderId, bidderName, amount, createdAt
   │
   ├─ Update auction document
   │  ├─ currentPrice = amount
   │  ├─ highestBidderId = bidderId
   │  ├─ highestBidderName = bidderName
   │  └─ bidCount = bidCount + 1
   │
3. COMMIT TRANSACTION

4. ON CONFLICT (concurrent modification)
   └─ Throw "Có người vừa đặt giá. Vui lòng thử lại"

5. ON VALIDATION FAILURE
   └─ Throw appropriate Vietnamese error message
```

### Validation Logic

```dart
// Pseudo-code for validation in transaction
Future<void> _validateBid(
  AuctionModel auction,
  int amount,
  String bidderId,
) async {
  // 1. Check auction status
  if (auction.status != 'active') {
    throw BidException('Phiên đấu giá đã kết thúc');
  }

  // 2. Check expiration time
  if (!DateTime.now().isBefore(auction.endTime)) {
    throw BidException('Phiên đấu giá đã hết hạn');
  }

  // 3. Check minimum bid amount
  final minAmount = auction.currentPrice + auction.bidIncrement;
  if (amount < minAmount) {
    throw BidException(
      'Giá đặt phải lớn hơn hoặc bằng ${Formatters.currency(minAmount)}'
    );
  }

  // 4. Check seller cannot bid on own auction
  if (bidderId == auction.sellerId) {
    throw BidException('Chủ phiên không thể đặt giá');
  }
}
```

## State Management Design

### BidProvider

```dart
/// Provider for bidding UI state and operations
class BidProvider extends ChangeNotifier {
  BidProvider(this._bidService);

  final BidService _bidService;

  // Loading state
  bool _isPlacingBid = false;
  bool get isPlacingBid => _isPlacingBid;

  // Error state
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Stream subscriptions for cleanup
  final List<StreamSubscription> _subscriptions = [];

  /// Watch bids for an auction
  Stream<List<BidModel>> watchBids(String auctionId) {
    return _bidService.watchBids(auctionId);
  }

  /// Watch auction document
  Stream<AuctionModel?> watchAuction(String auctionId) {
    return _bidService.watchAuction(auctionId);
  }

  /// Place a bid with loading state management
  Future<void> placeBid({
    required String auctionId,
    required int amount,
  }) async {
    _isPlacingBid = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bidService.placeBid(
        auctionId: auctionId,
        amount: amount,
      );
    } on BidException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('network') || 
          e.toString().contains('connection')) {
        _errorMessage = 'Không có kết nối mạng. Vui lòng kiểm tra và thử lại';
      } else {
        _errorMessage = 'Có lỗi xảy ra. Vui lòng thử lại';
      }
    } finally {
      _isPlacingBid = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Close auction (for automatic closure)
  Future<void> closeAuction(String auctionId) async {
    try {
      await _bidService.closeAuction(auctionId);
    } catch (e) {
      // Silent failure - auction will be closed by next viewer
    }
  }

  @override
  void dispose() {
    // Cancel all stream subscriptions
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}
```

## UI Component Design

### 1. BidPanel Widget

Main bidding interface displayed in `AuctionDetailScreen`.

**Responsibilities**:
- Display current price and minimum bid amount
- Provide quick bid button with calculated amount
- Provide manual bid input field
- Show loading state during bid placement
- Display error messages inline
- Disable controls when auction is not accepting bids

**UI Structure**:
```
┌─────────────────────────────────────────────────┐
│  Giá hiện tại: 1.000.000 ₫                      │
│  Giá đặt tối thiểu: 1.050.000 ₫                 │
├─────────────────────────────────────────────────┤
│  [Quick Bid: +50.000 ₫]  (Primary button)      │
├─────────────────────────────────────────────────┤
│  Hoặc nhập giá tùy chỉnh:                       │
│  ┌─────────────────────────────┐                │
│  │ TextField (number input)    │                │
│  └─────────────────────────────┘                │
│  [Đặt giá]  (Secondary button)                  │
├─────────────────────────────────────────────────┤
│  ⚠️ Error message (if any)                      │
└─────────────────────────────────────────────────┘
```

**Disable Conditions**:
- `auction.status != 'active'`
- `DateTime.now() >= auction.endTime`
- `currentUserId == auction.sellerId`
- `provider.isPlacingBid == true`

**Dart Structure**:
```dart
class BidPanel extends StatefulWidget {
  const BidPanel({
    super.key,
    required this.auction,
  });

  final AuctionModel auction;

  @override
  State<BidPanel> createState() => _BidPanelState();
}

class _BidPanelState extends State<BidPanel> {
  final _controller = TextEditingController();
  
  bool get _canBid {
    final uid = context.read<AuthProvider>().user?.uid;
    final now = DateTime.now();
    return widget.auction.status == 'active' &&
           now.isBefore(widget.auction.endTime) &&
           uid != null &&
           uid != widget.auction.sellerId;
  }

  void _onQuickBid() {
    final provider = context.read<BidProvider>();
    provider.clearError();
    final amount = widget.auction.currentPrice + widget.auction.bidIncrement;
    provider.placeBid(
      auctionId: widget.auction.id,
      amount: amount,
    );
  }

  void _onManualBid() {
    final amount = int.tryParse(_controller.text);
    if (amount == null) return;
    
    final provider = context.read<BidProvider>();
    provider.clearError();
    provider.placeBid(
      auctionId: widget.auction.id,
      amount: amount,
    ).then((_) {
      if (provider.errorMessage == null) {
        _controller.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BidProvider>(
      builder: (context, provider, _) {
        // Build UI with current state
      },
    );
  }
}
```

### 2. BidHistoryList Widget

Displays all bids in real-time, ordered by newest first.

**Responsibilities**:
- Stream bids from BidProvider
- Display bid cards with formatted information
- Highlight highest bid (first item)
- Show empty state message
- Auto-scroll to top on new bid

**UI Structure**:
```
┌─────────────────────────────────────────────────┐
│  Lịch sử đặt giá (12 lượt)                      │
├─────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────┐ │
│  │ 🏆 Nguyễn Văn A (Highest bid)              │ │
│  │ 1.500.000 ₫                                │ │
│  │ 2 phút trước                               │ │
│  └─────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────┐ │
│  │ Trần Thị B                                 │ │
│  │ 1.450.000 ₫                                │ │
│  │ 5 phút trước                               │ │
│  └─────────────────────────────────────────────┘ │
│  ...                                            │
└─────────────────────────────────────────────────┘
```

**Dart Structure**:
```dart
class BidHistoryList extends StatefulWidget {
  const BidHistoryList({
    super.key,
    required this.auctionId,
  });

  final String auctionId;

  @override
  State<BidHistoryList> createState() => _BidHistoryListState();
}

class _BidHistoryListState extends State<BidHistoryList> {
  final _scrollController = ScrollController();
  List<BidModel> _previousBids = [];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BidProvider>();
    
    return StreamBuilder<List<BidModel>>(
      stream: provider.watchBids(widget.auctionId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Không tải được lịch sử đặt giá');
        }
        
        final bids = snapshot.data ?? [];
        
        if (bids.isEmpty) {
          return const Center(
            child: Text('Chưa có lượt đặt giá nào'),
          );
        }

        // Auto-scroll to top when new bid arrives
        if (bids.length > _previousBids.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          });
        }
        _previousBids = bids;

        return ListView.builder(
          controller: _scrollController,
          itemCount: bids.length,
          itemBuilder: (context, index) {
            final bid = bids[index];
            final isHighest = index == 0;
            return _BidCard(
              bid: bid,
              isHighest: isHighest,
              isOwnBid: bid.bidderId == currentUserId,
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

class _BidCard extends StatelessWidget {
  const _BidCard({
    required this.bid,
    required this.isHighest,
    required this.isOwnBid,
  });

  final BidModel bid;
  final bool isHighest;
  final bool isOwnBid;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isHighest 
        ? Colors.amber.shade50 
        : isOwnBid 
          ? Colors.blue.shade50 
          : null,
      child: ListTile(
        leading: isHighest ? const Icon(Icons.emoji_events) : null,
        title: Text(
          bid.bidderName,
          style: TextStyle(
            fontWeight: isHighest ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(_formatRelativeTime(bid.createdAt)),
        trailing: Text(
          Formatters.currency(bid.amount),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isHighest ? Colors.orange : Colors.black87,
          ),
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }
}
```

### 3. CountdownTimer Widget

Displays time remaining until auction ends, with automatic closure.

**Responsibilities**:
- Create Flutter Timer.periodic with 1-second interval
- Calculate and display time remaining
- Format display based on duration (days, hours, minutes, seconds)
- Trigger automatic closure when time reaches zero
- Cancel timer on widget disposal

**UI Display Formats**:
- `> 1 day`: "2 ngày 03:15:09"
- `< 1 day`: "03:15:09"
- `< 1 hour`: "15:09"
- `< 1 minute`: "09s"
- `Expired`: "Đã kết thúc"

**Dart Structure**:
```dart
class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    super.key,
    required this.auction,
  });

  final AuctionModel auction;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  bool _hasTriggeredClose = false;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining();
    });
  }

  void _updateRemaining() {
    setState(() {
      _remaining = widget.auction.timeLeftAt(DateTime.now());
      
      // Trigger auto-close when time expires
      if (_remaining == Duration.zero && 
          !_hasTriggeredClose &&
          widget.auction.status == 'active') {
        _hasTriggeredClose = true;
        context.read<BidProvider>().closeAuction(widget.auction.id);
      }
    });
  }

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return 'Đã kết thúc';
    
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;

    if (days > 0) {
      return '$days ngày ${hours.toString().padLeft(2, '0')}:'
             '${minutes.toString().padLeft(2, '0')}:'
             '${seconds.toString().padLeft(2, '0')}';
    }
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
             '${minutes.toString().padLeft(2, '0')}:'
             '${seconds.toString().padLeft(2, '0')}';
    }
    
    if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:'
             '${seconds.toString().padLeft(2, '0')}';
    }
    
    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = _remaining == Duration.zero;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isExpired ? Colors.red.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.lock_clock : Icons.timer,
            color: isExpired ? Colors.red : Colors.orange,
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(_remaining),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isExpired ? Colors.red : Colors.orange.shade900,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
```

## Data Flow Diagrams

### Bid Placement Flow

```
User Input (Quick Bid / Manual Bid)
         │
         ▼
   BidPanel Widget
         │
         ▼
   BidProvider.placeBid()
         │
         ├─ Set isPlacingBid = true
         ├─ Clear errorMessage
         ├─ Call notifyListeners()
         │
         ▼
   BidService.placeBid()
         │
         ├─ Get currentUser from AuthService
         ├─ Validate user is authenticated
         │
         ▼
   Start Firestore Transaction
         │
         ├─ Read auction document
         ├─ Validate auction status
         ├─ Validate auction time
         ├─ Validate bid amount
         ├─ Validate bidder != seller
         │
         ├─ Create bid document
         ├─ Update auction document
         │
         ▼
   Commit Transaction
         │
         ├─ SUCCESS ──────────────────┐
         │                            │
         ├─ VALIDATION ERROR ─────────┤
         │   └─ Throw BidException    │
         │                            │
         ├─ TRANSACTION CONFLICT ─────┤
         │   └─ Throw Exception       │
         │                            │
         └─ NETWORK ERROR ────────────┤
             └─ Throw Exception       │
                                      │
         ┌────────────────────────────┘
         ▼
   BidProvider (catch block)
         │
         ├─ Set errorMessage (if error)
         ├─ Set isPlacingBid = false
         ├─ Call notifyListeners()
         │
         ▼
   UI Updates
         │
         ├─ Hide loading indicator
         ├─ Display error (if any)
         └─ Clear input (if success)
```

### Real-Time Updates Flow

```
Firestore Collection: auctions/{id}/bids
         │
         │ (snapshot listener)
         │
         ▼
   BidService.watchBids()
         │
         │ (Stream<List<BidModel>>)
         │
         ▼
   BidProvider.watchBids()
         │
         │ (Passthrough stream)
         │
         ▼
   BidHistoryList Widget (StreamBuilder)
         │
         ├─ Receive new bid list
         ├─ Compare with previous list
         ├─ Auto-scroll to top (if new bid)
         │
         ▼
   UI Rebuilds
         └─ Display updated bid list


Firestore Document: auctions/{id}
         │
         │ (snapshot listener)
         │
         ▼
   BidService.watchAuction()
         │
         │ (Stream<AuctionModel?>)
         │
         ▼
   BidProvider.watchAuction()
         │
         │ (Passthrough stream)
         │
         ▼
   AuctionDetailScreen (StreamBuilder)
         │
         ├─ Receive updated auction
         ├─ Update BidPanel (currentPrice, etc.)
         ├─ Update CountdownTimer
         ├─ Update highest bidder display
         │
         ▼
   UI Rebuilds
         └─ Show current auction state
```

### Countdown and Auto-Close Flow

```
CountdownTimer Widget
         │
         ├─ initState()
         │   └─ Create Timer.periodic(1 second)
         │
         ▼
   Every 1 second:
         │
         ├─ Calculate remaining = endTime - now
         ├─ setState() with new remaining
         │
         ▼
   IF remaining == Duration.zero:
         │
         ├─ Check auction.status == 'active'
         ├─ Check !hasTriggeredClose
         │
         ▼
   BidProvider.closeAuction()
         │
         ▼
   BidService.closeAuction()
         │
         ├─ Update auction document
         ├─ Set status = 'ended'
         │
         ▼
   Firestore triggers snapshot update
         │
         ▼
   All clients receive status change
         │
         ├─ BidPanel disables controls
         ├─ CountdownTimer shows "Đã kết thúc"
         └─ No more bids accepted
```

## Error Handling

### Error Types and Messages

| Error Condition | Vietnamese Message | Thrown By |
|----------------|-------------------|-----------|
| Not authenticated | "Vui lòng đăng nhập để đặt giá" | BidService |
| Auction not active | "Phiên đấu giá đã kết thúc" | BidService |
| Auction expired | "Phiên đấu giá đã hết hạn" | BidService |
| Bid amount too low | "Giá đặt phải lớn hơn hoặc bằng {minAmount} VND" | BidService |
| Seller cannot bid | "Chủ phiên không thể đặt giá" | BidService |
| Transaction conflict | "Có người vừa đặt giá. Vui lòng thử lại" | BidService |
| Network error | "Không có kết nối mạng. Vui lòng kiểm tra và thử lại" | BidProvider |
| Generic error | "Có lỗi xảy ra. Vui lòng thử lại" | BidProvider |

### BidException Class

```dart
/// Exception thrown by BidService with user-facing Vietnamese message
class BidException implements Exception {
  const BidException(this.message);
  
  final String message;
  
  @override
  String toString() => message;
}
```

### Error Display Strategy

1. **Inline Errors**: Display in BidPanel below input controls (red text)
2. **No SnackBars**: Do not show SnackBar for bid failures or outbid situations
3. **Auto-Clear**: Clear error when user interacts (types, clicks button)
4. **Network Errors**: Detect and provide specific message for connectivity issues

## Integration with Existing Code

### Dependencies

```dart
// pubspec.yaml additions
dependencies:
  firebase_core: ^2.24.0
  cloud_firestore: ^4.13.0
  firebase_auth: ^4.15.0
  provider: ^6.1.0
  intl: ^0.18.0
```

### Provider Setup

```dart
// In main.dart
MultiProvider(
  providers: [
    // Existing providers
    Provider<AuthService>(create: (_) => FirebaseAuthService()),
    ChangeNotifierProvider<AuthProvider>(
      create: (context) => AuthProvider(context.read<AuthService>()),
    ),
    Provider<AuctionService>(
      create: (context) => AuctionService(
        firestore: FirebaseFirestore.instance,
      ),
    ),
    ChangeNotifierProvider<AuctionProvider>(
      create: (context) => AuctionProvider(context.read<AuctionService>()),
    ),
    
    // New bidding providers
    Provider<BidService>(
      create: (context) => BidService(
        firestore: FirebaseFirestore.instance,
        authService: context.read<AuthService>(),
      ),
    ),
    ChangeNotifierProvider<BidProvider>(
      create: (context) => BidProvider(context.read<BidService>()),
    ),
  ],
  child: const MyApp(),
)
```

### Integration in AuctionDetailScreen

The existing `AuctionDetailScreen` already has placeholders for bidding widgets:

```dart
// In _DetailBody widget
Column(
  children: [
    // Existing auction info widgets
    AuctionImageSection(auction: auction),
    AuctionInfoCard(auction: auction),
    
    // New bidding section
    if (!auction.isEndedAt(DateTime.now()))
      Padding(
        padding: const EdgeInsets.all(16),
        child: BidPanel(auction: auction),
      ),
    
    // Countdown timer
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CountdownTimer(auction: auction),
    ),
    
    // Bid history
    Expanded(
      child: BidHistoryList(auctionId: auction.id),
    ),
  ],
)
```

## Testing Strategy

### Unit Tests

**BidModel Tests** (`test/models/bid_model_test.dart`):
- Serialization round-trip property test
- Field validation tests
- Timestamp conversion tests

**BidService Tests** (`test/services/bid_service_test.dart`):
- Mock Firestore and AuthService
- Test each validation rule with property-based tests
- Test transaction success path
- Test transaction conflict handling
- Test stream ordering

**BidProvider Tests** (`test/providers/bid_provider_test.dart`):
- Mock BidService
- Test loading state management
- Test error handling
- Test stream passthrough
- Test resource disposal

### Widget Tests

**BidPanel Tests** (`test/features/bidding/widgets/bid_panel_test.dart`):
- Test quick bid button calculation
- Test manual input validation
- Test disable conditions
- Test error display
- Test loading state

**BidHistoryList Tests**:
- Test empty state display
- Test bid card rendering
- Test highest bid highlighting
- Test auto-scroll behavior

**CountdownTimer Tests**:
- Test duration formatting
- Test timer updates
- Test auto-close trigger
- Test resource cleanup

### Integration Tests

**Firestore Integration** (`integration_test/bidding_test.dart`):
- Use Firestore emulator
- Test real-time updates
- Test transaction conflicts
- Test concurrent bidding scenarios

## Performance Considerations

### Firestore Query Optimization

1. **Limit Bid History**: Query only 50 most recent bids
   ```dart
   collection.orderBy('createdAt', descending: true).limit(50)
   ```

2. **Composite Index**: Create index for bid queries
   ```
   Collection: bids
   Fields: createdAt (Descending)
   Query scope: Collection group
   ```

3. **Snapshot Options**: Disable metadata changes to reduce rebuilds
   ```dart
   snapshots(includeMetadataChanges: false)
   ```

### Memory Management

1. **Stream Disposal**: Cancel all subscriptions in provider.dispose()
2. **Timer Cleanup**: Cancel timer in widget.dispose()
3. **Controller Disposal**: Dispose TextEditingController in widget.dispose()

### UI Responsiveness

1. **Throttle Timer Updates**: Update UI only once per second (not more frequently)
2. **Debounce Input Validation**: Validate manual bid input with debounce
3. **Optimistic UI**: Clear input immediately on success (before Firestore confirms)

## Security Considerations

### Firestore Security Rules

The module relies on server-side Firestore security rules for ultimate validation:

```javascript
// firestore.rules
match /auctions/{auctionId}/bids/{bidId} {
  // Allow read for all authenticated users
  allow read: if request.auth != null;
  
  // Allow create only with valid bid
  allow create: if request.auth != null
    && request.resource.data.bidderId == request.auth.uid
    && request.resource.data.amount is int
    && request.resource.data.amount >= getAuction(auctionId).currentPrice + getAuction(auctionId).bidIncrement
    && getAuction(auctionId).status == 'active'
    && getAuction(auctionId).endTime > request.time
    && getAuction(auctionId).sellerId != request.auth.uid;
  
  // No updates or deletes allowed
  allow update, delete: if false;
}

function getAuction(auctionId) {
  return get(/databases/$(database)/documents/auctions/$(auctionId)).data;
}
```

### Client-Side Validation

Client validates **before** attempting Firestore transaction to:
1. Provide immediate feedback to user
2. Reduce unnecessary Firestore operations
3. Save quota and improve performance

**All client validations match server-side rules exactly.**

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Bid Serialization Round-Trip

*For any* valid BidModel instance with arbitrary field values, serializing to map via toMap() and then deserializing via fromMap() SHALL produce a BidModel equivalent to the original instance.

**Validates: Requirements 1.1, 1.2, 1.3**

### Property 2: Inactive Auction Rejection

*For any* auction with status not equal to 'active', attempting to place a bid SHALL be rejected with error message "Phiên đấu giá đã kết thúc".

**Validates: Requirements 2.3, 14.2**

### Property 3: Expired Auction Rejection

*For any* auction where current time is greater than or equal to endTime, attempting to place a bid SHALL be rejected with error message "Phiên đấu giá đã hết hạn".

**Validates: Requirements 2.4, 14.3**

### Property 4: Minimum Bid Amount Validation

*For any* auction and any bid amount less than currentPrice + bidIncrement, attempting to place the bid SHALL be rejected with error message containing the minimum required amount formatted as VND currency.

**Validates: Requirements 2.5, 14.1**

### Property 5: Seller Cannot Bid

*For any* auction, if the bidderId equals the auction's sellerId, attempting to place a bid SHALL be rejected with error message "Chủ phiên không thể đặt giá".

**Validates: Requirements 2.6, 14.4**

### Property 6: Valid Bid Creates Document

*For any* valid bid that passes all validation rules (authenticated user, active auction, not expired, amount >= minimum, bidder != seller), the bid placement SHALL successfully create a bid document in Firestore subcollection auctions/{auctionId}/bids/{bidId}.

**Validates: Requirements 2.7**

### Property 7: Valid Bid Updates Auction

*For any* valid bid that passes all validation rules, the bid placement SHALL atomically update the auction document with: currentPrice = bid amount, highestBidderId = bidder uid, highestBidderName = bidder displayName, and bidCount incremented by 1.

**Validates: Requirements 2.8**

### Property 8: Bid Stream Ordering

*For any* set of bids in an auction with different createdAt timestamps, the stream returned by watchBids() SHALL order them by createdAt in descending order (newest first).

**Validates: Requirements 3.2**

### Property 9: Stream Disposal on Provider Dispose

*For any* set of active StreamSubscription instances managed by BidProvider, calling dispose() on the provider SHALL cancel all subscriptions.

**Validates: Requirements 3.6, 13.1**

### Property 10: Time Remaining Calculation

*For any* endTime value, the countdown timer calculation of time remaining (endTime - DateTime.now()) SHALL correctly produce a Duration that is zero when expired or positive when time remains.

**Validates: Requirements 4.2**

### Property 11: Duration Formatting

*For any* positive Duration value, the countdown timer SHALL format the display string in the appropriate format: "X ngày HH:mm:ss" for durations with days, "HH:mm:ss" for durations under 1 day but over 1 hour, "MM:ss" for durations under 1 hour but over 1 minute, or "Ss" for durations under 1 minute.

**Validates: Requirements 4.3**

### Property 12: Auto-Close on Expiration

*For any* active auction where time remaining becomes zero or negative, the system SHALL update the auction status field to 'ended'.

**Validates: Requirements 5.2**

### Property 13: Quick Bid Amount Calculation

*For any* auction with currentPrice C and bidIncrement I, tapping the quick bid button SHALL calculate the bid amount as exactly C + I.

**Validates: Requirements 6.2**

### Property 14: Quick Bid Button Label Formatting

*For any* bidIncrement value V, the quick bid button label SHALL display as "+{V} VND" with the value V formatted using thousands separator.

**Validates: Requirements 6.1**

### Property 15: Button Disabled for Non-Active Status

*For any* auction with status not equal to 'active', the quick bid button and manual bid controls SHALL be disabled.

**Validates: Requirements 6.4**

### Property 16: Button Disabled After Expiration

*For any* auction where current time is greater than or equal to endTime, the quick bid button and manual bid controls SHALL be disabled.

**Validates: Requirements 6.5**

### Property 17: Button Disabled for Seller

*For any* auction where the current user uid equals the auction's sellerId, the quick bid button and manual bid controls SHALL be disabled.

**Validates: Requirements 6.6**

### Property 18: Bid Card Content Completeness

*For any* bid displayed in the bid history, the rendered card SHALL contain the bidderName, the amount formatted as VND currency with thousands separator, and the createdAt formatted as relative time.

**Validates: Requirements 7.3**

### Property 19: Input Validation for Positive Integers

*For any* input string entered in the manual bid text field, the validation logic SHALL correctly identify whether the string represents a valid positive integer number.

**Validates: Requirements 8.2**

### Property 20: Manual Bid Minimum Amount Validation

*For any* manually entered bid amount and any auction state, the validation SHALL correctly determine if the amount is greater than or equal to currentPrice + bidIncrement.

**Validates: Requirements 8.3**

### Property 21: Unauthenticated User Rejection

*For any* bid placement attempt when AuthService.currentUser is null, the BidService SHALL throw error "Vui lòng đăng nhập để đặt giá".

**Validates: Requirements 9.2**

### Property 22: Bidder Name Fallback

*For any* authenticated user, the BidService SHALL use the user's displayName as bidderName if displayName is not null, otherwise SHALL use "Người dùng" as the fallback value.

**Validates: Requirements 9.4**

### Property 23: Error Message Storage

*For any* validation error or exception during bid placement, the BidProvider SHALL store the error message in the errorMessage property and call notifyListeners().

**Validates: Requirements 10.1**

### Property 24: Controls Disabled During Placement

*For any* UI state where isPlacingBid equals true, all bid input controls (quick bid button, manual input field, submit button) SHALL be disabled and show loading indicators.

**Validates: Requirements 11.3**

### Property 25: Currency Formatting Consistency

*For any* integer amount value displayed in the UI (currentPrice, bidIncrement, bid amounts), the displayed string SHALL use the thousands separator format defined in Formatters.currency().

**Validates: Requirements 15.1, 15.4**

### Property 26: Bid Ownership Visual Distinction

*For any* bid displayed in the bid history, the UI SHALL apply distinct visual styling to indicate whether the bid belongs to the current user (compare bid.bidderId with current user uid).

**Validates: Requirements 16.2**

### Property 27: Minimum Touch Target Size

*For any* interactive control in the bidding interface (buttons, input fields), the rendered widget SHALL have a minimum touch target size of 48x48 density-independent pixels for accessibility.

**Validates: Requirements 16.6**

## File Structure

```
lib/
├── models/
│   └── bid_model.dart                      # BidModel data class
│
├── services/
│   └── bid_service.dart                    # BidService with Firestore ops
│
├── providers/
│   └── bid_provider.dart                   # BidProvider state management
│
└── features/
    └── bidding/
        └── widgets/
            ├── bid_panel.dart              # Main bidding interface
            ├── bid_history_list.dart       # Bid history display
            └── countdown_timer.dart        # Countdown timer widget

test/
├── models/
│   └── bid_model_test.dart
│
├── services/
│   └── bid_service_test.dart
│
├── providers/
│   └── bid_provider_test.dart
│
└── features/
    └── bidding/
        └── widgets/
            ├── bid_panel_test.dart
            ├── bid_history_list_test.dart
            └── countdown_timer_test.dart

integration_test/
└── bidding_test.dart
```

## Implementation Notes

### Language

All code examples use **Dart** as this is a Flutter project. The existing codebase uses Dart/Flutter with Firebase backend.

### Formatter Usage

Use the existing `Formatters` class from `lib/core/utils/formatters.dart`:
- `Formatters.currency(int value)` for all VND amounts
- `Formatters.duration(Duration d)` for countdown display (or implement custom format as specified)

### Authentication

Retrieve current user from existing `AuthService`:
```dart
final user = authService.currentUser;
final uid = user?.uid;
final displayName = user?.displayName ?? 'Người dùng';
```

### Existing AuctionModel Methods

Leverage existing helper methods:
- `auction.isEndedAt(DateTime now)` - Check if auction has ended
- `auction.minNextBid` - Calculate minimum next bid amount
- `auction.timeLeftAt(DateTime now)` - Get remaining time as Duration

### Transaction Pattern

Follow Firestore transaction pattern:
```dart
await firestore.runTransaction((transaction) async {
  // 1. Read documents
  final auctionSnap = await transaction.get(auctionRef);
  
  // 2. Perform validations
  // ... validation logic
  
  // 3. Write documents
  transaction.set(bidRef, bidData);
  transaction.update(auctionRef, auctionUpdates);
});
```

## Conclusion

This design provides a comprehensive, testable architecture for the Bidding Module that:
- Maintains data consistency through Firestore transactions
- Provides real-time updates via snapshot streams
- Follows existing project patterns (Provider, service layer)
- Validates business rules both client and server-side
- Handles errors with user-friendly Vietnamese messages
- Manages resources properly (timers, streams)
- Supports comprehensive unit and integration testing

The module integrates seamlessly with the existing auction system and can be implemented incrementally (model → service → provider → widgets).
