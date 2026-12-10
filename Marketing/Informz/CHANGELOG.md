# @memberjunction/connector-informz

## 0.4.0

### Minor Changes

- 8ae6e7c: Subscriber create and update via the AAPI ActionRequest Subscribe document (AddOrUpdateSubscribers only), with identity read-back before and after each write, connection-level interest names and demographic field definitions, delete refused as a consent change, and the vendor-retired MailingActivitySendAFriend grid plus the two send_a_friend_count fields deprecated.

## 0.3.0

### Minor Changes

- 9efbf1e: Add opt-in private social objects (`InboxMessages`, `SentMessages`, `Friends`, `FriendRequests`) to Higher Logic Thrive Community, plus metered migration pacing (`migrationPacing`) and stateful sliding date-window slicing (`WindowCursor`) with adaptive window bisection across all 4 Higher Logic connectors (`HigherLogicThriveCommunity`, `MagnetMail`, `Informz`, and `HigherLogicVanilla`).

### Patch Changes

- Updated dependencies [904cc70]
  - @memberjunction/connector-schema-merge@1.1.1

## 0.2.0

### Minor Changes

- ca982dc: Higher Logic Thrive Marketing Professional connector published as an Open App.
