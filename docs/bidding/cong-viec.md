# Implementation Plan: Bidding Module

## Overview

Implement the Bidding Module with real-time auction bidding, atomic transaction guarantees, live updates, countdown timers, and automatic session closure. The implementation follows Flutter + Firebase architecture using Provider pattern for state management, BidService for business logic, and Firestore for data persistence. This plan covers models, services, providers, widgets, integration, testing, and documentation with proper Git workflow.

## Tasks

- [ ] 1. Setup Git workflow và môi trường phát triển
  - Tạo nhánh feature mới từ develop: `feature/bidding-module-duong`
  - Verify Flutter SDK và dependencies đã cài đặt đúng
  - Chạy `flutter pub get` để đảm bảo packages sẵn sàng
  - _Requirements: N/A (Setup task)_
  - _Commit message:_ `chore: setup bidding-module feature branch`

- [ ] 2. Implement BidModel với Firestore serialization
  - [ ] 2.1 Tạo file `lib/models/bid_model.dart` với BidModel class
    - Define immutable class với các fields: id, auctionId, bidderId, bidderName, amount, createdAt
    - Implement `fromMap` factory constructor để deserialize từ Firestore document
    - Implement `toMap` method để serialize thành Firestore-compatible Map
    - Implement `copyWith` method cho immutability
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  
  - [ ]* 2.2 Viết unit tests cho BidModel
    - Test serialization round-trip (toMap → fromMap → toMap)
    - Test Timestamp conversion cho createdAt field
    - Test field validation và null safety
    - Test copyWith method functionality
    - File: `test/models/bid_model_test.dart`
    - _Requirements: 1.2, 1.3, 1.5, 12.7_
  
  - [ ] 2.3 Commit BidModel implementation
    - Stage changes: `git add lib/models/bid_model.dart test/models/bid_model_test.dart`
    - _Commit message:_ `feat: add BidModel with Firestore serialization`

- [ ] 3. Implement BidService với transaction logic
  - [ ] 3.1 Tạo file `lib/services/bid_service.dart` với BidService class
    - Define constructor nhận FirebaseFirestore và AuthService dependencies
    - Implement `placeBid` method với Firestore transaction
    - Implement validation logic: status check, time check, amount check, seller check
    - Implement transaction flow: read auction → validate → create bid → update auction
    - Handle transaction conflicts với error message "Có người vừa đặt giá. Vui lòng thử lại"
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 14.1, 14.2, 14.3, 14.4, 14.5_
  
  - [ ] 3.2 Implement real-time streams trong BidService
    - Implement `watchBids` method: returns Stream<List<BidModel>> ordered by createdAt descending
    - Limit query to 50 most recent bids using Firestore limit()
    - Implement `watchAuction` method: returns Stream<AuctionModel?> for auction document
    - Use snapshots() with includeMetadataChanges: false
    - _Requirements: 3.1, 3.2, 3.4, 13.3, 13.5_
  
  - [ ] 3.3 Implement closeAuction method
    - Update auction document status field to 'ended'
    - Use Firestore update operation (not transaction)
    - _Requirements: 5.2, 5.3_
  
  - [ ] 3.4 Tạo BidException class cho error handling
    - Define exception với user-facing Vietnamese error messages
    - File: `lib/exceptions/bid_exception.dart`
    - _Requirements: 10.1, 10.2, 10.4_
  
  - [ ]* 3.5 Viết unit tests cho BidService
    - Mock FirebaseFirestore và AuthService
    - Test từng validation rule với expected error messages
    - Test transaction success path
    - Test transaction conflict handling
    - Test stream ordering và data transformation
    - File: `test/services/bid_service_test.dart`
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 14.5_
  
  - [ ] 3.6 Commit BidService implementation
    - Stage changes: `git add lib/services/bid_service.dart lib/exceptions/bid_exception.dart test/services/bid_service_test.dart`
    - _Commit message:_ `feat: add BidService with transaction validation and real-time streams`

- [ ] 4. Checkpoint - Ensure BidModel and BidService tests pass
  - Chạy `flutter test` để verify unit tests pass
  - Fix any test failures trước khi tiếp tục
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 5. Implement BidProvider với state management
  - [ ] 5.1 Tạo file `lib/providers/bid_provider.dart` với BidProvider class
    - Extend ChangeNotifier cho Flutter provider pattern
    - Define constructor nhận BidService dependency
    - Implement isPlacingBid boolean property cho loading state
    - Implement errorMessage String? property cho error state
    - Implement clearError() method để clear error và notify listeners
    - _Requirements: 11.1, 11.2, 11.6, 11.7_
  
  - [ ] 5.2 Implement placeBid method với state management
    - Set isPlacingBid = true trước khi gọi BidService
    - Clear errorMessage trước khi place bid
    - Call notifyListeners() after state changes
    - Catch BidException và set errorMessage
    - Catch network errors và set appropriate Vietnamese message
    - Set isPlacingBid = false trong finally block
    - _Requirements: 11.3, 11.4, 11.5, 10.1, 10.2, 10.3, 10.4, 10.6_
  
  - [ ] 5.3 Implement stream passthrough methods
    - Implement watchBids: passthrough BidService.watchBids
    - Implement watchAuction: passthrough BidService.watchAuction
    - Implement closeAuction: call BidService.closeAuction with silent failure
    - _Requirements: 3.1, 3.4, 5.2_
  
  - [ ] 5.4 Implement dispose method cho resource cleanup
    - Cancel tất cả StreamSubscription instances
    - Call super.dispose()
    - _Requirements: 3.6, 13.1_
  
  - [ ]* 5.5 Viết unit tests cho BidProvider
    - Mock BidService
    - Test loading state management (isPlacingBid transitions)
    - Test error handling và errorMessage updates
    - Test clearError functionality
    - Test notifyListeners calls
    - Test dispose cleanup
    - File: `test/providers/bid_provider_test.dart`
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.7, 12.6, 13.1_
  
  - [ ] 5.6 Commit BidProvider implementation
    - Stage changes: `git add lib/providers/bid_provider.dart test/providers/bid_provider_test.dart`
    - _Commit message:_ `feat: add BidProvider with state management`

- [ ] 6. Implement UI widgets cho bidding interface
  - [ ] 6.1 Tạo BidPanel widget
    - Create file `lib/features/bidding/widgets/bid_panel.dart`
    - Display current price và minimum bid amount với currency formatting
    - Implement quick bid button với calculated amount (currentPrice + bidIncrement)
    - Implement manual bid text input field với number validation
    - Implement submit button cho manual bid
    - Display error message inline với red styling
    - Disable controls khi: auction not active, expired, user is seller, isPlacingBid = true
    - Show loading indicator during bid placement
    - Clear text input sau successful bid
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8, 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 10.2, 11.3, 15.1, 15.2, 15.3, 16.5, 16.6_
  
  - [ ] 6.2 Tạo BidHistoryList widget
    - Create file `lib/features/bidding/widgets/bid_history_list.dart`
    - Use StreamBuilder với BidProvider.watchBids
    - Display scrollable list của bid cards ordered by createdAt descending
    - Highlight highest bid (first item) với distinct styling
    - Display empty state message "Chưa có lượt đặt giá nào"
    - Auto-scroll to top khi new bid arrives
    - Display bidderName, amount (formatted currency), createdAt (relative time)
    - Highlight user's own bids với different background color
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 15.1, 15.5, 16.2_
  
  - [ ] 6.3 Tạo CountdownTimer widget
    - Create file `lib/features/bidding/widgets/countdown_timer.dart`
    - Create Timer.periodic với 1-second interval
    - Calculate time remaining: endTime - DateTime.now()
    - Format duration display: "X ngày HH:mm:ss" or "HH:mm:ss" or "mm:ss" or "Ss"
    - Display "Đã kết thúc" khi time remaining <= 0
    - Trigger BidProvider.closeAuction khi time reaches zero và auction status = 'active'
    - Cancel timer trong dispose method
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 5.1, 5.2, 13.2, 13.6_
  
  - [ ]* 6.4 Viết widget tests cho bidding widgets
    - Test BidPanel: quick bid calculation, manual input validation, disable conditions, error display, loading state
    - Test BidHistoryList: empty state, bid card rendering, highest bid highlighting, auto-scroll
    - Test CountdownTimer: duration formatting, timer updates, auto-close trigger, cleanup
    - Files: `test/features/bidding/widgets/bid_panel_test.dart`, `bid_history_list_test.dart`, `countdown_timer_test.dart`
    - _Requirements: N/A (Test task)_
  
  - [ ] 6.5 Commit UI widgets implementation
    - Stage changes: `git add lib/features/bidding/widgets/ test/features/bidding/widgets/`
    - _Commit message:_ `feat: add bidding UI widgets (BidPanel, BidHistoryList, CountdownTimer)`

- [ ] 7. Checkpoint - Ensure widget tests pass
  - Chạy `flutter test` để verify widget tests pass
  - Fix any test failures trước khi tiếp tục
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 8. Integrate bidding widgets với AuctionDetailScreen
  - [ ] 8.1 Update main.dart để register BidService và BidProvider
    - Add Provider<BidService> với FirebaseFirestore và AuthService dependencies
    - Add ChangeNotifierProvider<BidProvider> với BidService dependency
    - File: `lib/main.dart`
    - _Requirements: N/A (Integration task)_
  
  - [ ] 8.2 Update AuctionDetailScreen để hiển thị bidding widgets
    - Import bidding widgets: BidPanel, BidHistoryList, CountdownTimer
    - Add BidPanel widget below auction info section (only khi auction active)
    - Add CountdownTimer widget để display time remaining
    - Add BidHistoryList widget để display bid history
    - Ensure proper layout và spacing
    - File: `lib/features/auction/screens/auction_detail_screen.dart`
    - _Requirements: 3.3, 3.5, 7.1, 16.1_
  
  - [ ] 8.3 Commit integration changes
    - Stage changes: `git add lib/main.dart lib/features/auction/screens/auction_detail_screen.dart`
    - _Commit message:_ `feat: integrate bidding widgets into AuctionDetailScreen`

- [ ] 9. Implement authentication integration
  - [ ] 9.1 Update BidService để use AuthService.currentUser
    - Get current user từ AuthService trong placeBid method
    - Throw error "Vui lòng đăng nhập để đặt giá" nếu currentUser = null
    - Use currentUser.uid as bidderId
    - Use currentUser.displayName as bidderName (fallback "Người dùng" if null)
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_
  
  - [ ] 9.2 Commit authentication integration
    - Stage changes: `git add lib/services/bid_service.dart`
    - _Commit message:_ `feat: integrate authentication with BidService`

- [ ] 10. Add highest bidder display trong AuctionDetailScreen
  - [ ] 10.1 Display highest bidder information
    - Show "Người đặt giá cao nhất: {highestBidderName}" trong auction header
    - Show "Bạn đang dẫn đầu" message khi current user = highestBidderId
    - Update UI automatically via watchAuction stream
    - _Requirements: 16.1, 16.3, 16.4_
  
  - [ ] 10.2 Commit highest bidder display
    - Stage changes: `git add lib/features/auction/screens/auction_detail_screen.dart`
    - _Commit message:_ `feat: add highest bidder display in auction detail`

- [ ] 11. Checkpoint - Manual testing của bidding flow
  - Test quick bid button functionality
  - Test manual bid input và validation
  - Test real-time updates (open 2 devices/browsers)
  - Test countdown timer và auto-close
  - Test error messages hiển thị đúng
  - Test disable conditions (seller, expired, etc.)
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 12. Write integration tests cho bidding flow
  - [ ]* 12.1 Setup Firestore emulator cho integration tests
    - Configure integration test environment
    - Setup mock data: test auctions, users
    - File: `integration_test/helpers/firestore_helper.dart`
    - _Requirements: N/A (Test setup)_
  
  - [ ]* 12.2 Viết integration tests cho real-time updates
    - Test bid placement triggers stream updates
    - Test concurrent bidding scenarios
    - Test transaction conflict handling
    - Test automatic UI updates
    - File: `integration_test/bidding_flow_test.dart`
    - _Requirements: 3.3, 3.5, 13.4_
  
  - [ ]* 12.3 Viết integration tests cho countdown và auto-close
    - Test countdown timer updates
    - Test automatic session closure khi expired
    - Test UI updates after closure
    - File: `integration_test/countdown_test.dart`
    - _Requirements: 4.6, 5.4, 5.5_
  
  - [ ] 12.4 Commit integration tests
    - Stage changes: `git add integration_test/`
    - _Commit message:_ `test: add integration tests for bidding flow`

- [ ] 13. Update documentation và daily log
  - [ ] 13.1 Update DAILY_LOG.md với bidding module progress
    - Document implementation highlights
    - Note any technical decisions or challenges
    - List completed features
    - File: `docs/DAILY_LOG.md`
    - _Requirements: N/A (Documentation)_
  
  - [ ] 13.2 Update README.md nếu cần
    - Add bidding module description
    - Update feature list
    - File: `README.md`
    - _Requirements: N/A (Documentation)_
  
  - [ ] 13.3 Commit documentation updates
    - Stage changes: `git add docs/DAILY_LOG.md README.md`
    - _Commit message:_ `docs: update documentation for bidding module`

- [ ] 14. Run quality checks và fix issues
  - [ ] 14.1 Run flutter analyze
    - Execute: `flutter analyze`
    - Fix any warnings or errors
    - _Requirements: N/A (Quality check)_
  
  - [ ] 14.2 Run all tests
    - Execute: `flutter test`
    - Ensure all unit và widget tests pass
    - Fix any test failures
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.7_
  
  - [ ] 14.3 Run integration tests (optional)
    - Execute: `flutter test integration_test/`
    - Ensure integration tests pass
    - _Requirements: N/A (Quality check)_
  
  - [ ] 14.4 Commit any quality fixes
    - Stage changes: `git add -A`
    - _Commit message:_ `fix: address flutter analyze warnings and test failures`

- [ ] 15. Final checkpoint và code review preparation
  - [ ] 15.1 Review all code changes
    - Self-review tất cả commits
    - Verify code style consistency
    - Check error handling completeness
    - _Requirements: N/A (Review task)_
  
  - [ ] 15.2 Test full user flow một lần cuối
    - Create new auction
    - Place bids từ different accounts
    - Verify real-time updates
    - Test countdown và auto-close
    - Verify error messages
    - _Requirements: N/A (Manual testing)_
  
  - [ ] 15.3 Push all commits to remote
    - Execute: `git push -u origin feature/bidding-module-duong`
    - Verify all commits pushed successfully
    - _Requirements: N/A (Git workflow)_

- [ ] 16. Create Pull Request vào develop branch
  - [ ] 16.1 Tạo PR trên GitHub/GitLab
    - Title: "feat: implement bidding module with real-time updates"
    - Description: Summarize implementation, testing, và key features
    - Link to requirements và design documents
    - List any breaking changes or dependencies
    - _Requirements: N/A (PR creation)_
  
  - [ ] 16.2 Request code review
    - Assign reviewers
    - Wait for approval
    - Address review comments nếu có
    - _Requirements: N/A (Review process)_

## Notes

### Task Dependencies
- Tasks 2.1-2.3 (BidModel) MUST complete before 3.1 (BidService)
- Tasks 3.1-3.3 (BidService core) MUST complete before 5.1 (BidProvider)
- Task 5.1-5.3 (BidProvider) MUST complete before 6.1-6.3 (UI widgets)
- Task 6.1-6.3 (UI widgets) MUST complete before 8.2 (Integration)
- Task 8.1 (Provider registration) MUST complete before testing integrated flow

### Optional Tasks (marked with *)
- Test-related sub-tasks are marked with `*` và can be skipped for faster MVP
- However, strongly recommend completing all tests for production-ready code
- Integration tests (12.1-12.3) require Firestore emulator setup

### Git Workflow
- Create feature branch from develop: `git checkout develop && git pull && git checkout -b feature/bidding-module-duong`
- Make small, focused commits after each sub-task
- Push commits regularly: `git push -u origin feature/bidding-module-duong`
- Create PR only after all tasks complete và tests pass

### Testing Strategy
- Unit tests: Mock Firebase dependencies, test business logic isolation
- Widget tests: Test UI behavior, user interactions, state changes
- Integration tests: Test full flow với Firestore emulator

### Requirements Coverage
- Each task references specific requirements for traceability
- Requirements 1-16 are fully covered by implementation tasks
- Performance requirements (13.x) addressed throughout implementation

### Error Messages
- All error messages in Vietnamese for user-facing display
- Error handling follows requirements 10.1-10.6
- Network errors detected và handled separately

### Checkpoints
- Checkpoint tasks ensure incremental validation
- Run tests và manual verification at each checkpoint
- Ask user if any questions or blockers arise

### Currency Formatting
- Use existing `Formatters.currency()` from `lib/core/utils/formatters.dart`
- Format: "1.000.000 VND" with thousands separator

### Authentication
- Integrate with existing AuthService và AuthProvider
- Use currentUser.uid và currentUser.displayName
- Handle unauthenticated state với appropriate error

### Real-Time Updates
- Use Firestore snapshots() for live updates
- Limit queries to 50 most recent bids for performance
- includeMetadataChanges: false to reduce rebuilds

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1"] },
    { "id": 1, "tasks": ["2.1"] },
    { "id": 2, "tasks": ["2.2", "2.3"] },
    { "id": 3, "tasks": ["3.1"] },
    { "id": 4, "tasks": ["3.2", "3.3", "3.4"] },
    { "id": 5, "tasks": ["3.5", "3.6"] },
    { "id": 6, "tasks": ["4"] },
    { "id": 7, "tasks": ["5.1"] },
    { "id": 8, "tasks": ["5.2", "5.3", "5.4"] },
    { "id": 9, "tasks": ["5.5", "5.6"] },
    { "id": 10, "tasks": ["6.1", "6.2", "6.3"] },
    { "id": 11, "tasks": ["6.4", "6.5"] },
    { "id": 12, "tasks": ["7"] },
    { "id": 13, "tasks": ["8.1"] },
    { "id": 14, "tasks": ["8.2", "9.1"] },
    { "id": 15, "tasks": ["8.3", "9.2"] },
    { "id": 16, "tasks": ["10.1"] },
    { "id": 17, "tasks": ["10.2"] },
    { "id": 18, "tasks": ["11"] },
    { "id": 19, "tasks": ["12.1"] },
    { "id": 20, "tasks": ["12.2", "12.3"] },
    { "id": 21, "tasks": ["12.4"] },
    { "id": 22, "tasks": ["13.1", "13.2"] },
    { "id": 23, "tasks": ["13.3"] },
    { "id": 24, "tasks": ["14.1", "14.2", "14.3"] },
    { "id": 25, "tasks": ["14.4"] },
    { "id": 26, "tasks": ["15.1", "15.2"] },
    { "id": 27, "tasks": ["15.3"] },
    { "id": 28, "tasks": ["16.1"] },
    { "id": 29, "tasks": ["16.2"] }
  ]
}
```
