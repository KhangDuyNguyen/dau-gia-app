# Requirements Document

## Introduction

The Bidding Module enables users to place bids on active auction sessions with real-time updates, automatic validation, and atomic transaction guarantees. The module ensures data consistency through Firestore transactions, provides live bid updates via snapshot streams, displays countdown timers, and automatically closes auction sessions when time expires. The module integrates with the existing Flutter + Firebase architecture using the established provider pattern.

## Glossary

- **Bidding_System**: The complete bidding module including BidModel, BidService, BidProvider, and UI components
- **BidModel**: Data model representing a single bid with id, auctionId, bidderId, bidderName, amount, and createdAt
- **BidService**: Service layer handling Firestore operations including transaction-based bid placement and snapshot streams
- **BidProvider**: State management layer using ChangeNotifier pattern to manage bidding state and UI updates
- **Firestore_Transaction**: Atomic database operation that reads auction state, validates conditions, and writes bid + auction updates as a single unit
- **Realtime_Stream**: Firestore snapshots() listener that pushes updates to UI automatically when bids collection changes
- **Countdown_Timer**: Flutter Timer that updates UI every second showing time remaining until auction endTime
- **Quick_Bid_Button**: UI button that places bid at currentPrice + bidIncrement without manual input
- **Bid_History**: List displaying all bids for an auction sorted by createdAt descending (newest first)
- **Auto_Close_Session**: Client-side logic that closes auction (sets status to 'ended') when timer reaches zero
- **AuthService**: Existing authentication service providing currentUser with uid and displayName
- **AuctionModel**: Existing model with fields: id, currentPrice, bidIncrement, endTime, status, highestBidderId, highestBidderName, bidCount, sellerId
- **AuctionProvider**: Existing provider managing auction state and operations
- **Valid_Bid**: A bid that satisfies all business rules: amount ≥ currentPrice + bidIncrement, auction is active, not expired, bidder is not seller

## Requirements

### Requirement 1: Bid Data Model

**User Story:** As a developer, I want a structured bid data model, so that bid information is consistently stored and retrieved from Firestore

#### Acceptance Criteria

1. THE Bidding_System SHALL define BidModel with fields: id (String), auctionId (String), bidderId (String), bidderName (String), amount (int), createdAt (DateTime)
2. THE BidModel SHALL provide fromMap factory constructor that converts Firestore document data to BidModel instance
3. THE BidModel SHALL provide toMap method that converts BidModel instance to Firestore-compatible Map<String, dynamic>
4. THE BidModel SHALL store bids in Firestore subcollection at path auctions/{auctionId}/bids/{bidId}
5. THE BidModel SHALL use Timestamp type for createdAt field in Firestore representation

### Requirement 2: Bid Placement with Transaction Validation

**User Story:** As a bidder, I want my bid to be validated and saved atomically, so that I cannot place invalid bids and auction state remains consistent

#### Acceptance Criteria

1. WHEN a user places a bid, THE BidService SHALL execute a Firestore_Transaction to ensure atomic read-validate-write operation
2. WHEN executing transaction, THE BidService SHALL read current auction document to get latest currentPrice, status, endTime, highestBidderId, bidCount, and sellerId
3. IF auction status is not 'active', THEN THE BidService SHALL reject the bid with error message "Phiên đấu giá đã kết thúc"
4. IF current time is not before auction endTime, THEN THE BidService SHALL reject the bid with error message "Phiên đấu giá đã hết hạn"
5. IF bid amount is less than currentPrice + bidIncrement, THEN THE BidService SHALL reject the bid with error message "Giá đặt phải lớn hơn hoặc bằng {minAmount} VND"
6. IF bidderId equals auction sellerId, THEN THE BidService SHALL reject the bid with error message "Chủ phiên không thể đặt giá"
7. WHEN all validations pass, THE BidService SHALL create new bid document in auctions/{auctionId}/bids subcollection
8. WHEN all validations pass, THE BidService SHALL update auction document with: currentPrice = bid amount, highestBidderId = bidder uid, highestBidderName = bidder displayName, bidCount = bidCount + 1
9. WHEN transaction completes successfully, THE BidService SHALL return success result
10. IF transaction fails due to concurrent modification, THEN THE BidService SHALL throw error message "Có người vừa đặt giá. Vui lòng thử lại"

### Requirement 3: Real-Time Bid Updates

**User Story:** As a user viewing an auction, I want to see new bids immediately without refreshing, so that I can react to competition in real-time

#### Acceptance Criteria

1. THE BidProvider SHALL expose Stream<List<BidModel>> that listens to auctions/{auctionId}/bids collection using snapshots()
2. THE Realtime_Stream SHALL order bids by createdAt field in descending order (newest first)
3. WHEN a new bid is added to Firestore, THE Bidding_System SHALL automatically update Bid_History UI within 2 seconds
4. THE BidProvider SHALL expose Stream<AuctionModel?> that listens to auctions/{auctionId} document using snapshots()
5. WHEN auction currentPrice, highestBidderId, highestBidderName, or bidCount changes, THE Bidding_System SHALL automatically update auction detail UI within 2 seconds
6. THE BidProvider SHALL automatically dispose snapshot listeners when provider is disposed

### Requirement 4: Countdown Timer Display

**User Story:** As a user viewing an auction, I want to see time remaining counting down, so that I know how much time is left to place bids

#### Acceptance Criteria

1. THE Bidding_System SHALL create Countdown_Timer using Flutter Timer.periodic with 1-second interval
2. THE Countdown_Timer SHALL calculate time remaining as endTime minus current DateTime.now()
3. WHEN time remaining is positive, THE Bidding_System SHALL display time in format "HH:mm:ss" or "MM:ss" or "SSs" depending on duration
4. WHEN time remaining reaches zero or becomes negative, THE Countdown_Timer SHALL display "Đã kết thúc"
5. THE Bidding_System SHALL cancel and dispose Countdown_Timer when user navigates away from auction detail screen
6. THE Countdown_Timer SHALL update UI state every 1 second triggering setState or notifyListeners

### Requirement 5: Automatic Session Closure

**User Story:** As a user viewing an expired auction, I want the session to close automatically, so that no more bids can be placed after time expires

#### Acceptance Criteria

1. WHEN Countdown_Timer reaches zero, THE Bidding_System SHALL check if auction status is still 'active'
2. IF auction status is 'active' and time remaining is zero or negative, THEN THE BidService SHALL update auction document setting status field to 'ended'
3. THE BidService SHALL update status field using Firestore update operation (not transaction) for automatic closure
4. WHEN status is updated to 'ended', THE Realtime_Stream SHALL propagate status change to all connected clients within 2 seconds
5. THE Bidding_System SHALL execute automatic closure only when user is actively viewing the auction detail screen

### Requirement 6: Quick Bid UI Buttons

**User Story:** As a bidder, I want quick bid buttons with preset amounts, so that I can place bids faster without typing

#### Acceptance Criteria

1. THE Bidding_System SHALL display quick bid button with label "+{bidIncrement} VND" showing the minimum increment amount
2. WHEN user taps quick bid button, THE BidProvider SHALL calculate bid amount as currentPrice + bidIncrement
3. WHEN user taps quick bid button, THE BidProvider SHALL call BidService to place bid with calculated amount
4. THE Bidding_System SHALL disable quick bid button when auction status is not 'active'
5. THE Bidding_System SHALL disable quick bid button when current time is not before auction endTime
6. THE Bidding_System SHALL disable quick bid button when current user uid equals auction sellerId
7. WHILE bid placement is in progress, THE Bidding_System SHALL show loading indicator on quick bid button
8. IF bid placement fails, THEN THE Bidding_System SHALL display error message in UI without SnackBar notification

### Requirement 7: Bid History Display

**User Story:** As a user viewing an auction, I want to see all previous bids in order, so that I can understand the bidding competition

#### Acceptance Criteria

1. THE Bidding_System SHALL display Bid_History as a scrollable list of bid cards
2. THE Bid_History SHALL order bids by createdAt descending (newest bid at top)
3. THE Bid_History SHALL display for each bid: bidderName, amount formatted as VND currency, and createdAt formatted as relative time
4. WHEN Bid_History is empty, THE Bidding_System SHALL display message "Chưa có lượt đặt giá nào"
5. THE Bid_History SHALL highlight the highest bid (first item) with distinct visual styling
6. THE Bid_History SHALL scroll to top automatically when new bid is added via Realtime_Stream

### Requirement 8: Manual Bid Input with Validation

**User Story:** As a bidder, I want to enter custom bid amounts, so that I can bid more than the minimum increment

#### Acceptance Criteria

1. THE Bidding_System SHALL provide text input field for entering custom bid amount
2. THE Bidding_System SHALL validate input is a positive integer number before enabling submit button
3. WHEN user submits manual bid, THE BidProvider SHALL validate amount is greater than or equal to currentPrice + bidIncrement
4. IF manual bid amount is less than minimum, THEN THE Bidding_System SHALL display error text "Giá đặt tối thiểu: {minAmount} VND" below input field
5. THE Bidding_System SHALL clear input field after successful bid placement
6. THE Bidding_System SHALL disable manual bid input and submit button when auction is not accepting bids (same conditions as quick bid button)

### Requirement 9: Authentication Integration

**User Story:** As a system component, I want to use authenticated user information, so that bids are attributed to the correct user

#### Acceptance Criteria

1. WHEN placing a bid, THE BidService SHALL retrieve current user from AuthService.currentUser
2. IF AuthService.currentUser is null, THEN THE BidService SHALL throw error "Vui lòng đăng nhập để đặt giá"
3. THE BidService SHALL use currentUser.uid as bidderId field in BidModel
4. THE BidService SHALL use currentUser.displayName as bidderName field in BidModel, or "Người dùng" if displayName is null
5. THE Bidding_System SHALL show login prompt when unauthenticated user attempts to place bid

### Requirement 10: Error Handling and User Feedback

**User Story:** As a user, I want clear error messages when bid placement fails, so that I understand what went wrong

#### Acceptance Criteria

1. WHEN bid placement fails with validation error, THE BidProvider SHALL store error message in errorMessage property
2. THE Bidding_System SHALL display errorMessage text in UI near the bid input controls with error styling (red color)
3. WHEN user modifies bid amount or taps quick bid button again, THE BidProvider SHALL clear previous errorMessage
4. IF Firestore operation throws exception, THEN THE BidProvider SHALL catch exception and set errorMessage to "Có lỗi xảy ra. Vui lòng thử lại"
5. THE Bidding_System SHALL NOT display SnackBar notifications for outbid situations (only UI updates via Realtime_Stream)
6. WHEN network error occurs, THE Bidding_System SHALL display error message "Không có kết nối mạng. Vui lòng kiểm tra và thử lại"

### Requirement 11: Bidding State Management

**User Story:** As a developer, I want bidding state managed consistently, so that UI reflects accurate loading and error states

#### Acceptance Criteria

1. THE BidProvider SHALL extend ChangeNotifier for Flutter provider pattern integration
2. THE BidProvider SHALL maintain isPlacingBid boolean property indicating bid operation in progress
3. WHILE isPlacingBid is true, THE Bidding_System SHALL disable all bid input controls and show loading indicators
4. WHEN BidService.placeBid is called, THE BidProvider SHALL set isPlacingBid to true and call notifyListeners()
5. WHEN BidService.placeBid completes (success or failure), THE BidProvider SHALL set isPlacingBid to false and call notifyListeners()
6. THE BidProvider SHALL accept BidService as constructor dependency for testability
7. THE BidProvider SHALL expose clearError() method that sets errorMessage to null and calls notifyListeners()

### Requirement 12: Unit Test Coverage for Business Logic

**User Story:** As a developer, I want unit tests for bid validation logic, so that I can verify business rules without Firebase dependencies

#### Acceptance Criteria

1. THE Bidding_System SHALL provide unit tests that verify bid amount validation (amount ≥ currentPrice + bidIncrement)
2. THE Bidding_System SHALL provide unit tests that verify auction status validation (status must be 'active')
3. THE Bidding_System SHALL provide unit tests that verify auction time validation (current time must be before endTime)
4. THE Bidding_System SHALL provide unit tests that verify seller cannot bid on own auction (bidderId ≠ sellerId)
5. THE Bidding_System SHALL provide unit tests that verify authenticated user requirement (currentUser must not be null)
6. THE Bidding_System SHALL use mock BidService for provider tests to avoid Firebase dependencies
7. THE Bidding_System SHALL verify error message text matches user-facing Vietnamese messages in test assertions

### Requirement 13: Performance and Resource Management

**User Story:** As a user, I want the bidding interface to be responsive, so that I can place bids quickly without lag

#### Acceptance Criteria

1. WHEN auction detail screen is disposed, THE BidProvider SHALL cancel all active StreamSubscription instances
2. WHEN auction detail screen is disposed, THE Bidding_System SHALL cancel and dispose Countdown_Timer
3. THE Bidding_System SHALL limit Bid_History display to most recent 50 bids using Firestore limit() query
4. WHEN user navigates away during bid placement, THE BidProvider SHALL allow in-flight Firestore transaction to complete
5. THE Realtime_Stream SHALL use Firestore snapshots() with includeMetadataChanges false to avoid excessive rebuilds
6. THE Countdown_Timer SHALL not trigger UI updates more frequently than once per second

### Requirement 14: Firestore Security Rules Integration

**User Story:** As a system, I want client validation to match Firestore security rules, so that all bids pass server-side validation

#### Acceptance Criteria

1. THE BidService SHALL validate bid amount ≥ currentPrice + bidIncrement matching Firestore rules validation
2. THE BidService SHALL validate auction status = 'active' matching Firestore rules validation
3. THE BidService SHALL validate current time < endTime matching Firestore rules validation
4. THE BidService SHALL validate bidderId ≠ sellerId matching Firestore rules validation
5. THE BidService SHALL ensure all client-side validations align with server-side rules to minimize rejected transactions
6. IF Firestore security rules reject a transaction, THEN THE BidService SHALL propagate the error message to BidProvider

### Requirement 15: Currency Formatting and Display

**User Story:** As a user, I want bid amounts displayed in readable Vietnamese currency format, so that I can easily understand prices

#### Acceptance Criteria

1. THE Bidding_System SHALL format all bid amounts using thousands separator (e.g., "1.000.000 VND")
2. THE Bidding_System SHALL use existing formatters utility from lib/core/utils/formatters.dart for currency formatting
3. THE Bidding_System SHALL display bidIncrement value in quick bid button label (e.g., "+10.000 VND")
4. THE Bidding_System SHALL display currentPrice with currency formatting in auction detail header
5. THE Bidding_System SHALL display each bid amount in Bid_History with currency formatting

### Requirement 16: Accessibility and User Experience

**User Story:** As a user, I want the bidding interface to be clear and easy to use, so that I can bid confidently

#### Acceptance Criteria

1. THE Bidding_System SHALL display current highest bid and highest bidder name prominently in auction detail header
2. THE Bidding_System SHALL show visual distinction between user's own bids and other users' bids in Bid_History
3. WHEN user is the current highest bidder, THE Bidding_System SHALL display confirmation message "Bạn đang dẫn đầu"
4. WHEN user is outbid by another user, THE Bidding_System SHALL update UI to show new highest bidder without notification popup
5. THE Bidding_System SHALL display disabled state clearly when bid buttons are not clickable
6. THE Bidding_System SHALL provide sufficient touch target size (minimum 48x48dp) for all interactive bid controls
