// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get damagePhotoLabel => 'Damage photo';

  @override
  String get ok => 'OK';

  @override
  String get noConnection =>
      'No connection to the server. Check the internet and try again.';

  @override
  String get requestFailed => 'The request failed. Try again.';

  @override
  String get notSavedOnPhone =>
      'The action was not saved: the phone is out of storage. Free up some space and try again.';

  @override
  String get startupFailed => 'Could not open the data on this phone';

  @override
  String get startupFailedHint =>
      'Unsent actions and photos stay on the phone. Try again or restart the phone.';

  @override
  String get startOver => 'Start over';

  @override
  String get startOverText =>
      'You will have to sign in again, and actions that have not been sent yet will be lost. Do this only if restarting the phone did not help.';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading…';

  @override
  String get cancel => 'Cancel';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInWithBiometrics => 'Sign in with biometrics';

  @override
  String get forgotPin => 'Forgot PIN? Sign in with password';

  @override
  String get emailRequired => 'Enter your email';

  @override
  String get loginField => 'Email, phone or login';

  @override
  String get loginRequired => 'Enter email, phone or login';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get loginWrongCredentials => 'Wrong login or password.';

  @override
  String get loginFailed => 'Failed to sign in. Try again.';

  @override
  String welcomeBack(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get registerCompany => 'Register a company';

  @override
  String get registerTitle => 'Company owner registration';

  @override
  String get registerHint =>
      'A separate company will be created. Employees do not need to register: the company owner gives them a login and password.';

  @override
  String get registerAction => 'Register';

  @override
  String get registerEmailTaken => 'This email is already registered.';

  @override
  String get registerFailed =>
      'Registration failed. Check the data and try again.';

  @override
  String get fullName => 'Full name';

  @override
  String get companyName => 'Company name (optional)';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get temporaryPasswordTitle => 'New password';

  @override
  String get temporaryPasswordHint =>
      'You signed in with a temporary password. Set your own to continue.';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get passwordSameAsTemporary => 'Choose a different password';

  @override
  String get savePassword => 'Save password';

  @override
  String get quickLogin => 'Quick sign-in';

  @override
  String get pinEnter => 'Enter PIN';

  @override
  String get pinCurrent => 'Enter current PIN';

  @override
  String get pinCreate => 'Create a PIN';

  @override
  String get pinRepeat => 'Repeat the PIN';

  @override
  String get pinHint =>
      'Four digits. You will use them to open the app instead of the password.';

  @override
  String get pinMismatch => 'The codes do not match. Try again.';

  @override
  String get pinCreated => 'PIN created.';

  @override
  String get pinChanged => 'PIN changed.';

  @override
  String get pinBackspace => 'Delete digit';

  @override
  String pinEntered(String entered, String total) {
    return 'Digits entered: $entered of $total';
  }

  @override
  String pinWrong(String attemptsLeft) {
    return 'Wrong PIN. Attempts left: $attemptsLeft';
  }

  @override
  String get pinChangeAction => 'Change PIN';

  @override
  String get biometricReason => 'Confirm your identity to sign in to ToolSnap';

  @override
  String get biometricOfferTitle => 'Use fingerprint / Face ID to sign in?';

  @override
  String get biometricOfferText =>
      'You can sign in with a fingerprint or Face ID instead of the PIN.';

  @override
  String get menuHome => 'Home';

  @override
  String get menuProfile => 'Profile';

  @override
  String get takeTool => 'Take a tool';

  @override
  String get returnTool => 'Return a tool';

  @override
  String get profileTitle => 'Profile';

  @override
  String get role => 'Role';

  @override
  String get emailConfirmed => 'Email confirmed';

  @override
  String get accountStatus => 'Account';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get biometricLogin => 'Biometric sign-in';

  @override
  String get signOut => 'Sign out';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Repeat new password';

  @override
  String get fieldRequired => 'Fill in the field';

  @override
  String get passwordTooShort =>
      'At least 8 characters with an uppercase and a lowercase Latin letter and a digit';

  @override
  String get passwordsDiffer => 'Passwords do not match';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get passwordChangeFailed =>
      'Failed to change the password. Check the current password.';

  @override
  String get menuMyTools => 'My tools';

  @override
  String get unknownTool => 'Tool';

  @override
  String get noTools => 'You have no tools checked out.';

  @override
  String get totalLiability => 'Value of tools you hold';

  @override
  String toolCount(String count) {
    return 'Tools: $count';
  }

  @override
  String get overdue => 'OVERDUE';

  @override
  String get dueSoon => 'DUE SOON';

  @override
  String dueAt(String date) {
    return 'Return by $date';
  }

  @override
  String get toolDetails => 'Tool';

  @override
  String get serialNumber => 'Serial number';

  @override
  String get price => 'Value';

  @override
  String get takenAt => 'Taken';

  @override
  String get deadline => 'Return by';

  @override
  String get noDeadline => 'No deadline';

  @override
  String get transferTool => 'Hand over';

  @override
  String get menuTransfers => 'Transfers';

  @override
  String get transferTitle => 'Tool transfer';

  @override
  String get recipient => 'Recipient';

  @override
  String get chooseRecipient => 'Choose a recipient';

  @override
  String get chooseTool => 'Choose a tool';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String searchIn(String p1) {
    return 'Search: $p1';
  }

  @override
  String get noRecipients => 'There are no other active employees.';

  @override
  String get sendTransfer => 'Send request';

  @override
  String transferSent(String name) {
    return 'Transfer request sent: $name.';
  }

  @override
  String get transferCreateFailed =>
      'Failed to create the transfer. There may already be a request for this tool.';

  @override
  String get transferActionFailed =>
      'The action failed. The transfer may already be processed.';

  @override
  String get incoming => 'Incoming';

  @override
  String get outgoing => 'My requests';

  @override
  String get noIncoming => 'No incoming requests.';

  @override
  String get noOutgoing => 'You have not handed anything over yet.';

  @override
  String fromUser(String name) {
    return 'From: $name';
  }

  @override
  String toUser(String name) {
    return 'To: $name';
  }

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get cancelTransfer => 'Cancel request';

  @override
  String get transferAccepted => 'Transfer accepted. The tool is now yours.';

  @override
  String get transferRejected => 'Transfer rejected.';

  @override
  String get transferCancelled => 'Request cancelled.';

  @override
  String get unknownUser => 'Unknown user';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get menuHistory => 'History';

  @override
  String get noHistory => 'History is empty.';

  @override
  String historyShowMore(String left) {
    return 'Show more ($left left)';
  }

  @override
  String get historyTook => 'Tool taken';

  @override
  String get historyReturned => 'Tool returned';

  @override
  String get historySent => 'Transfer sent';

  @override
  String get historyReceived => 'Transfer received';

  @override
  String get historyVehicleTook => 'Equipment taken';

  @override
  String get historyVehicleReturned => 'Equipment returned';

  @override
  String get historyVehicleSent => 'Equipment transfer sent';

  @override
  String get historyVehicleReceived => 'Equipment transfer received';

  @override
  String get takeTitle => 'Take a tool';

  @override
  String get returnTitle => 'Return a tool';

  @override
  String get captureHint =>
      'Photograph the tool with the camera. You can take several photos.';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get takePhotoFirst => 'Take a photo of the tool first.';

  @override
  String get photoTooSmall => 'The photo is too small. Retake it.';

  @override
  String get photoTooDark =>
      'The photo is too dark. Retake it with more light.';

  @override
  String get photoBlurry => 'The photo is blurry. Retake it.';

  @override
  String get evidenceTitle => 'Confirmation photos';

  @override
  String get evidenceConfirm => 'Confirm';

  @override
  String get takeAllPhotos => 'Take all the required photos.';

  @override
  String get enterUsage => 'Enter mileage or engine hours as a number.';

  @override
  String get usageLabel => 'Mileage (km) or engine hours';

  @override
  String get photoOfTool => 'Tool photo';

  @override
  String get sideFront => 'Front';

  @override
  String get sideBack => 'Back';

  @override
  String get sideLeft => 'Left';

  @override
  String get sideRight => 'Right';

  @override
  String get sideDashboard => 'Dashboard with mileage';

  @override
  String get recognize => 'Recognise';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get stageLocation => 'Finding your location…';

  @override
  String get stageSession => 'Preparing the session…';

  @override
  String stageUpload(String done, String total) {
    return 'Uploading photo $done of $total…';
  }

  @override
  String get stageDetect => 'Recognising tools…';

  @override
  String get locationServiceOff =>
      'Location is turned off. Turn it on to determine the place.';

  @override
  String get locationDenied =>
      'No location permission. Grant it in the app settings.';

  @override
  String get locationUnavailable =>
      'Failed to determine the location. Try again.';

  @override
  String get noLocationNearby =>
      'There is no company location nearby (within 50 m).';

  @override
  String nearestLocationDistance(String name, String meters) {
    return 'The nearest location is “$name”, $meters m from you.';
  }

  @override
  String gpsAccuracy(String meters) {
    return 'Location accuracy: ±$meters m.';
  }

  @override
  String get gpsAccuracyUnknown => 'Location accuracy unknown.';

  @override
  String get noActiveLocations => 'The company has no active locations.';

  @override
  String get refreshLocation => 'Refresh location';

  @override
  String locationFoundNearby(String name) {
    return 'You are now near “$name”. You can continue.';
  }

  @override
  String get photoUploadFailed => 'Failed to upload the photo.';

  @override
  String get detectionFailed => 'Failed to recognise the photo. Try again.';

  @override
  String get nothingDetected =>
      'No tool recognised in the photo. Try another photo or choose manually.';

  @override
  String get detectionLimitReached =>
      'The daily recognition limit is used up. Choose the tool manually.';

  @override
  String get stageDetectWaiting =>
      'Recognising… usually under a minute. You can leave the screen — the result is kept and a notification will arrive.';

  @override
  String get detectionTakesLong =>
      'Recognition is taking longer than usual. The result will come as a notification, or choose the tool manually.';

  @override
  String get cancelDetection => 'Cancel';

  @override
  String get detectionCancelled =>
      'Recognition cancelled. You can retake the photo or choose manually.';

  @override
  String get detectionDraftMissing =>
      'The result of this capture is not on the phone. Start the capture again.';

  @override
  String get detectionResumeTitle => 'Recognition result';

  @override
  String get toHome => 'Home';

  @override
  String get cameraFailed => 'Failed to open the camera or gallery.';

  @override
  String get photoUnsupported =>
      'This file cannot be used: a JPEG, PNG or WebP photo up to 10 MB is needed.';

  @override
  String get photosCut => 'Too many photos: the rest were not added.';

  @override
  String get invoiceKept =>
      'No connection. The invoice photo is saved: tap the icon again when you are online.';

  @override
  String get confirmTitle => 'Confirmation';

  @override
  String atLocation(String name) {
    return 'Location: $name';
  }

  @override
  String get toolType => 'Type';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get tool => 'Tool';

  @override
  String get any => 'Any';

  @override
  String get noMatchingTools => 'No matching tools.';

  @override
  String confidence(String percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get redFlagged => 'Recognition is doubtful — check the choice.';

  @override
  String get setDeadline => 'Set a return deadline';

  @override
  String get removeItem => 'Remove';

  @override
  String get confirm => 'Confirm';

  @override
  String get chooseToolForEach => 'Choose a tool in every card.';

  @override
  String get duplicateTool => 'One tool is chosen twice.';

  @override
  String get noActiveAssignment =>
      'There is no active check-out for the chosen tool.';

  @override
  String get confirmFailed => 'Failed to save. Try again.';

  @override
  String get takeDone => 'Tools taken.';

  @override
  String get returnDone => 'Tools returned.';

  @override
  String get menuMap => 'Map';

  @override
  String get mapSearchHint => 'Location or address';

  @override
  String get mapSearchAddress => 'Search by address';

  @override
  String get mapNoLocationMatch =>
      'Not among locations. Press search to find by address.';

  @override
  String get mapAddressNotFound =>
      'Address not found. Specify the city or street.';

  @override
  String get mapAddressFailed => 'Failed to find the address. Try again.';

  @override
  String get mapClearSearch => 'Clear search';

  @override
  String get mapList => 'Location list';

  @override
  String get mapMyPosition => 'My position';

  @override
  String get mapCloseCard => 'Close';

  @override
  String get mapNoLocations => 'The company has no locations yet.';

  @override
  String get mapNothingFound => 'Nothing found.';

  @override
  String mapDistance(String distance) {
    return 'Distance: $distance';
  }

  @override
  String mapToolsHere(String count) {
    return 'Tools at the location: $count';
  }

  @override
  String get mapWithinRange =>
      'You are nearby — you can take or return a tool here.';

  @override
  String get damaged => 'The tool is damaged';

  @override
  String get damageNote => 'What exactly is damaged';

  @override
  String get damageNoteRequired => 'Describe the damage.';

  @override
  String get damageHint =>
      'The administrator will see the description and decide on compensation.';

  @override
  String get damagePhotoAdd => 'Photograph the damage';

  @override
  String get damagePhotoRetake => 'Retake';

  @override
  String get damagePhotoRemove => 'Remove photo';

  @override
  String get damagePhotoFailed =>
      'The tool is returned, but the damage photo was not sent.';

  @override
  String get historyReturnedDamaged => 'Returned damaged';

  @override
  String get historyCancelled => 'Cancelled';

  @override
  String cancelReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String damageLine(String note) {
    return 'Damage: $note';
  }

  @override
  String get menuLiability => 'Liability';

  @override
  String get noLiabilities => 'There are no debts.';

  @override
  String debtTotal(String amount) {
    return 'To reimburse: $amount';
  }

  @override
  String get liabilityDamaged => 'Debt for damage';

  @override
  String get liabilityLost => 'Debt for loss';

  @override
  String get liabilityPending => 'Receipt under review';

  @override
  String get liabilityRejected => 'Receipt rejected';

  @override
  String get liabilityPaid => 'Reimbursed';

  @override
  String get liabilityWrittenOff => 'Written off';

  @override
  String adminNote(String note) {
    return 'Administrator: $note';
  }

  @override
  String get receiptChooseFile => 'Choose a file';

  @override
  String receiptAttached(String name) {
    return 'File: $name';
  }

  @override
  String get receiptDescription => 'Description';

  @override
  String get receiptSend => 'Send';

  @override
  String get receiptSent => 'Receipt sent.';

  @override
  String receiptSentAt(String date) {
    return 'Sent $date';
  }

  @override
  String get receiptIncomplete => 'Add the receipt file and a description.';

  @override
  String get receiptWrongType => 'Only photos and PDF are accepted.';

  @override
  String get receiptTooLarge => 'The file is larger than 10 MB.';

  @override
  String get receiptSendFailed => 'Failed to send the receipt.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsWithCount => 'Notifications: nothing new';

  @override
  String get notificationsWithCount2 => 'new';

  @override
  String get notificationsWithCount3 => 'new';

  @override
  String get notificationsWithCount4 => 'new';

  @override
  String notificationsWithCount5(String count, String word) {
    return 'Notifications: $count $word';
  }

  @override
  String get noNotifications => 'No notifications.';

  @override
  String noticeDebt(String amount) {
    return 'Debt added: $amount';
  }

  @override
  String get noticeDebtHint => 'Open to send a receipt.';

  @override
  String get noticeReceiptAccepted => 'Receipt accepted';

  @override
  String get noticeReceiptRejected => 'Receipt rejected';

  @override
  String get noticeToolTransfer => 'A tool is being handed to you';

  @override
  String get noticeVehicleTransfer => 'Equipment is being handed to you';

  @override
  String get noticeRespond => 'Accept or reject the transfer.';

  @override
  String get menuVehicles => 'Equipment';

  @override
  String get vehiclesMine => 'My equipment';

  @override
  String get unknownVehicle => 'Equipment';

  @override
  String get noPlate => 'No plate';

  @override
  String get noVehicles => 'You have no equipment checked out.';

  @override
  String get vehicleTake => 'Take equipment';

  @override
  String get vehicleTakeConfirm => 'Take';

  @override
  String get vehicleTakeWhere => 'Where are you taking it';

  @override
  String get vehicleTaken => 'Equipment taken.';

  @override
  String get vehicleTakeFailed =>
      'Failed to take the equipment. It may already be in use.';

  @override
  String get vehicleReturn => 'Return';

  @override
  String get vehicleReturnWhere => 'Where are you returning it?';

  @override
  String get vehicleReturned => 'Equipment returned.';

  @override
  String get vehicleReturnFailed => 'Failed to return the equipment.';

  @override
  String get vehicleTransferAccepted =>
      'Transfer accepted. The equipment is now yours.';

  @override
  String get nearestMark => '(nearest)';

  @override
  String get plateSearch => 'Plate number';

  @override
  String get plateSearchHint => 'For example: 1247';

  @override
  String get plateSearchStart =>
      'Enter at least two characters of the plate or VIN.';

  @override
  String get plateSearchEmpty => 'No equipment with this plate.';

  @override
  String get fuelLogs => 'Refuelling';

  @override
  String get noFuelLogs => 'You have not added any refuelling yet.';

  @override
  String get fuelAdd => 'Refuelling';

  @override
  String get fuelKindLabel => 'Fuel type';

  @override
  String get fuelLiters => 'Litres';

  @override
  String get fuelAmount => 'Amount, ₴';

  @override
  String get fuelUsage => 'Mileage or engine hours (optional)';

  @override
  String get fuelUsageInvalid => 'Enter a whole number';

  @override
  String get fuelNumberRequired => 'Enter a number greater than zero';

  @override
  String get note => 'Note';

  @override
  String get fuelReceipt => 'Receipt photo (required)';

  @override
  String get fuelReceiptRequired => 'Add a photo of the receipt.';

  @override
  String get fuelSubmit => 'Save refuelling';

  @override
  String get fuelSaved => 'Refuelling saved. It awaits approval.';

  @override
  String get fuelLogFailed => 'Failed to save the refuelling.';

  @override
  String get fuelApprovalNote =>
      'Refuelling counts as an expense after an administrator approves it.';

  @override
  String get fuelPending => 'Pending';

  @override
  String get fuelApproved => 'Approved';

  @override
  String get fuelRejected => 'Rejected';

  @override
  String get fuelKind => 'Diesel';

  @override
  String get fuelKind2 => 'Petrol';

  @override
  String get fuelKind3 => 'Gas';

  @override
  String get fuelKind4 => 'Electricity';

  @override
  String get reminderTitle => 'Time to return the tool';

  @override
  String reminderBody(String tool, String due) {
    return '$tool: return by $due.';
  }

  @override
  String get menuQueue => 'Action queue';

  @override
  String get queueEmpty => 'All actions are sent.';

  @override
  String get queuePending => 'Waiting to be sent';

  @override
  String get queueFailed => 'Failed';

  @override
  String get queueSync => 'Synchronise';

  @override
  String get queueDismiss => 'Remove';

  @override
  String get queueResend => 'Send again';

  @override
  String get queueDismissTitle => 'Remove this action?';

  @override
  String get queueDismissText =>
      'Its data and photos will be erased from the phone. The server did not accept this action, so you will have to do it again.';

  @override
  String queueSyncedAt(String date) {
    return 'Updated $date';
  }

  @override
  String bannerPending(String count) {
    return 'Actions not sent: $count';
  }

  @override
  String bannerFailed(String count) {
    return 'Failed actions: $count';
  }

  @override
  String get bannerOffline => 'No connection. Showing saved data.';

  @override
  String bannerSession(String date) {
    return 'The session is valid until $date. Confirm your identity and connect to the internet.';
  }

  @override
  String get bannerConfirmIdentity => 'Confirm';

  @override
  String get sessionReminderTitle => 'Confirm sign-in to ToolSnap';

  @override
  String sessionReminderBody(String date) {
    return 'The session ends $date. Open the app with internet.';
  }

  @override
  String get logoutPendingTitle => 'There are unsent actions';

  @override
  String logoutPendingText(String count) {
    return 'Actions in the queue: $count. They stay on the phone and are sent after your next sign-in.';
  }

  @override
  String get actionTake => 'Take';

  @override
  String get actionReturn => 'Return';

  @override
  String get actionTransfer => 'Hand over';

  @override
  String get actionReceipt => 'Reimbursement claim';

  @override
  String get chooseManually => 'Choose manually';

  @override
  String get manualItem => 'Tool';

  @override
  String get manualHint =>
      'Without recognition: choose the type and the specific tool.';

  @override
  String get addAnotherTool => 'Add another tool';

  @override
  String get menuWorkTime => 'Work time';

  @override
  String get shiftStart => 'Start shift';

  @override
  String get shiftEnd => 'End shift';

  @override
  String get breakStart => 'Start break';

  @override
  String get breakEnd => 'End break';

  @override
  String get shiftNotStarted => 'Shift not started';

  @override
  String get shiftOnBreak => 'Break';

  @override
  String shiftSince(String time, String place) {
    return 'On shift since $time · $place';
  }

  @override
  String get shiftChooseLocation => 'Site';

  @override
  String get shiftNoLocations => 'The company has no sites yet.';

  @override
  String get shiftEndConfirm =>
      'End the shift? The end time is recorded now; you can correct the shift later in the timesheet.';

  @override
  String get shiftWorked => 'Worked';

  @override
  String get shiftMonthTotal => 'This month';

  @override
  String get shiftsEmpty => 'No shifts yet.';

  @override
  String get shiftPending => 'waiting to be sent';

  @override
  String get shiftForgotten => 'forgotten — an administrator will close it';

  @override
  String get shiftOpen => 'ongoing';

  @override
  String get myTimesheet => 'My timesheet';

  @override
  String get shiftLocationHint =>
      'Coordinates are recorded only at the moment of a mark, if location is allowed.';

  @override
  String shiftBreaks(String count) {
    return 'breaks: $count';
  }

  @override
  String get menuWorkReports => 'Photo reports';

  @override
  String get reportNew => 'New report';

  @override
  String get reportNote => 'What was done';

  @override
  String get reportNoteHint => 'E.g. 12 m of cable installed';

  @override
  String get reportPhotos => 'Photos (1 to 10)';

  @override
  String get reportAddCamera => 'Camera';

  @override
  String get reportAddGallery => 'Gallery';

  @override
  String get reportTools => 'Tools used';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSent =>
      'Report saved: it goes to the server as soon as there is a connection.';

  @override
  String get reportNeedPhoto => 'Add at least one photo.';

  @override
  String get reportNeedNote => 'Describe the work done.';

  @override
  String get reportsEmpty => 'No reports yet.';

  @override
  String get reportSubmitted => 'Sent';

  @override
  String get reportAccepted => 'Accepted';

  @override
  String get reportNeedsInfo => 'Needs clarification';

  @override
  String get reportPending => 'Waiting to be sent';

  @override
  String get reportAnswer => 'Reply';

  @override
  String get reportAnswerHint => 'Your reply to the administrator';

  @override
  String reportPhotoCount(String count) {
    return 'photos: $count';
  }

  @override
  String get reportLabel => 'Photo report';

  @override
  String get reportCommentLabel => 'Comment on the report';

  @override
  String get menuPhotoChecks => 'Photo checks';

  @override
  String get photoChecksHint =>
      'AI checks the photos of checkouts and returns. Your decision changes neither the tool status nor any debt.';

  @override
  String get photoChecksEmpty => 'Nothing is waiting for a decision.';

  @override
  String get photoCheckMismatch => 'A different tool';

  @override
  String get photoCheckDamaged => 'Possible damage';

  @override
  String photoCheckSeen(String seen) {
    return 'In the photo: $seen';
  }

  @override
  String get photoCheckTake => 'Taken';

  @override
  String get photoCheckReturn => 'Returned';

  @override
  String get photoCheckAccept => 'Accepted';

  @override
  String get photoCheckBefore => 'Previous photo';

  @override
  String get photoCheckAfter => 'Photo of this action';

  @override
  String get photoCheckNoPrevious => 'There is no earlier photo.';

  @override
  String get photoCheckNoPhoto => 'The photo is unavailable';

  @override
  String get photoCheckNote => 'Note (optional)';

  @override
  String get menuRentals => 'Rental';

  @override
  String get rentalsEmpty => 'No open rentals.';

  @override
  String get rentalHandover => 'Hand over to customer';

  @override
  String get rentalReturn => 'Accept';

  @override
  String get rentalHanded => 'handed over';

  @override
  String get rentalReturned => 'returned';

  @override
  String get rentalWaiting => 'waiting to be handed over';

  @override
  String get rentalOverdue => 'overdue';

  @override
  String rentalDue(String date) {
    return 'return by $date';
  }

  @override
  String get rentalDamaged => 'Damaged';

  @override
  String get rentalDamageNote => 'What is damaged';

  @override
  String get rentalPhotoHint => 'Photograph the condition of the tool.';

  @override
  String get rentalTakePhoto => 'Take photo';

  @override
  String get rentalRetakePhoto => 'Retake';

  @override
  String get rentalNeedNote => 'Describe the damage.';

  @override
  String get menuSubscription => 'Subscription';

  @override
  String get menuTour => 'Guide';

  @override
  String get demoBanner =>
      'Demo mode: sample data, everything stays on this phone only.';

  @override
  String get demoPay => 'Pay';

  @override
  String get demoPayHint => 'Your real data appears after payment.';

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String get subscriptionDemo =>
      'You are using the demo: sample data on the phone only. Pay for a subscription to keep real records, add employees and open the administrator panel.';

  @override
  String subscriptionActive(String date) {
    return 'Paid until $date.';
  }

  @override
  String subscriptionGrace(String date) {
    return 'The period has ended. Everything works until $date, then access will be limited.';
  }

  @override
  String get subscriptionRestricted =>
      'Access is limited: you can view data and return tools. New check-outs, transfers and panel changes work after payment. Your data is kept.';

  @override
  String get subscriptionWorkerHint =>
      'The company owner pays for the subscription. Contact them.';

  @override
  String get planName => 'Month';

  @override
  String get planName2 => 'Quarter';

  @override
  String get planName3 => 'Year';

  @override
  String get pay => 'Pay';

  @override
  String get paymentFailed =>
      'The payment failed or is unavailable. No money was charged.';

  @override
  String get paymentDone => 'Paid';

  @override
  String get paymentDoneTitle => 'Thank you, the subscription is paid';

  @override
  String get adminPanel => 'Administrator panel';

  @override
  String get menuAdminLogin => 'Panel sign-in';

  @override
  String get adminLoginIntro =>
      'The panel shows a code. Enter it here, check where the request comes from and confirm: the panel opens by itself.';

  @override
  String get adminLoginCode => 'Code from the panel';

  @override
  String get adminLoginCodeHint => 'The code is six digits.';

  @override
  String get adminLoginFind => 'Find request';

  @override
  String get adminLoginRequest => 'Someone asks to sign in to the panel';

  @override
  String adminLoginBrowser(String browser) {
    return 'Browser: $browser';
  }

  @override
  String adminLoginWhen(String date) {
    return 'Request sent: $date';
  }

  @override
  String get adminLoginWarning =>
      'Confirm only if you have just opened the panel yourself.';

  @override
  String get adminLoginApprove => 'Confirm sign-in';

  @override
  String get adminLoginDeny => 'Reject';

  @override
  String get adminLoginApproved =>
      'Sign-in confirmed. The panel opens by itself.';

  @override
  String get adminLoginDenied => 'Sign-in rejected.';

  @override
  String get adminLoginNotFound =>
      'There is no such code or it has expired (a code lasts two minutes).';

  @override
  String get adminLoginPayFirst =>
      'The panel opens after the subscription is paid.';

  @override
  String get adminLoginForbidden =>
      'Only the company owner or an administrator can confirm sign-in.';

  @override
  String get adminLoginTooMany =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get adminPanelHow =>
      'Open this address in a browser on a computer and press “Sign in with the app”. Here, in the “Panel sign-in” menu, enter the code from the screen and confirm. Add employees in the “People” section: they get a login and a temporary password.';

  @override
  String get adminPanelNoUrl =>
      'The panel address is provided by whoever set up the server.';

  @override
  String get bannerSubscriptionEnds => 'The subscription ends today. Renew it.';

  @override
  String bannerSubscriptionEnds2(String days) {
    return 'The subscription ends in $days d. Renew it.';
  }

  @override
  String bannerGrace(String date) {
    return 'The subscription has ended. Everything works until $date, then access will be limited.';
  }

  @override
  String get bannerRestricted =>
      'Access is limited: viewing and returns. Pay to continue.';

  @override
  String get bannerRestrictedWorker =>
      'Access is limited: viewing and returns. The company owner pays for the subscription.';

  @override
  String get restrictedHint =>
      'New check-outs and transfers are unavailable until the subscription is paid.';

  @override
  String get appIconTitle => 'App icon';

  @override
  String get appIconIntro =>
      'Choose how the icon looks on the phone screen. The choice is stored on the phone, no internet needed.';

  @override
  String get appIconWarning =>
      'The launcher may update the icon with a delay and the app may close for a moment. If the icon has not changed, wait or restart the home screen.';

  @override
  String get appIconConfirmTitle => 'Change the icon?';

  @override
  String get appIconApply => 'Change';

  @override
  String get appIconChanged => 'Icon changed';

  @override
  String get appIconFailed => 'Failed to change the icon';

  @override
  String get appIconUnsupported =>
      'Icon choice is not available on this device.';

  @override
  String get appIconName => 'Dark';

  @override
  String get appIconName2 => 'Light';

  @override
  String get appIconName3 => 'Monochrome';

  @override
  String get appIconName4 => 'Default';

  @override
  String get tourTitle => 'How to use ToolSnap';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Got it';

  @override
  String get tourSteps => 'This is a demo';

  @override
  String get tourSteps2 =>
      'You see examples: tools, equipment, debts. Everything you do here stays on the phone and is not sent anywhere.';

  @override
  String get tourSteps3 => 'Take a tool';

  @override
  String get tourSteps4 =>
      'Press “Take a tool” and photograph it. The app recognises the type and model, you choose the specific unit and, if needed, a return deadline. In the demo the recognition is a ready example.';

  @override
  String get tourSteps5 => 'Return a tool';

  @override
  String get tourSteps6 =>
      'Press “Return a tool” and take a photo. If the tool is damaged, turn on the mark and describe what happened — the administrator decides.';

  @override
  String get tourSteps7 => 'Hand over to a colleague';

  @override
  String get tourSteps8 =>
      'Open “My tools”, choose a tool and “Hand over”. The colleague sees the request in “Transfers” and accepts or rejects it.';

  @override
  String get tourSteps9 => 'Equipment and refuelling';

  @override
  String get tourSteps10 =>
      'In “Equipment”, take equipment by plate number, return it and add refuelling with a receipt photo.';

  @override
  String get tourSteps11 => 'Without internet';

  @override
  String get tourSteps12 =>
      'Everything you do offline is saved and sent as soon as the internet is back. Failed actions can be viewed or removed in the “Action queue”.';

  @override
  String get tourSteps13 => 'Next — real accounting';

  @override
  String get tourSteps14 =>
      'When ready, pay for the subscription in “Subscription”. The demo is replaced by your data and the panel address appears in the profile. You can reopen this guide from the menu.';

  @override
  String get roleTitle => 'Company owner';

  @override
  String get roleTitle2 => 'Administrator';

  @override
  String get roleTitle3 => 'Employee';

  @override
  String get roleTitle4 => 'Application developer';

  @override
  String get languageTitle => 'Language';

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours h';
  }

  @override
  String durationBoth(String hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String meters(String value) {
    return '$value m';
  }

  @override
  String kilometers(String value) {
    return '$value km';
  }

  @override
  String litres(String value) {
    return '$value l';
  }

  @override
  String get deadlineChannel => 'Return deadlines';

  @override
  String get deadlineChannelHint => 'Reminders to return tools';

  @override
  String priceAmount(String value) {
    return '$value ₴';
  }

  @override
  String get menuWork => 'Work';

  @override
  String get menuHistoryDebts => 'History and debts';

  @override
  String get tabTools => 'Tools';

  @override
  String get tabHistory => 'History';

  @override
  String get tabDebts => 'Debts';

  @override
  String get headerColor => 'Header colour';

  @override
  String get headerColorDefault => 'Default';

  @override
  String get reportDamage => 'Report damage';

  @override
  String get damagePhotoRequired => 'Take a photo of the damage.';

  @override
  String get damageSent => 'Report saved.';

  @override
  String get damageKnown => 'The worker knew about the damage';

  @override
  String get damageType => 'Type';

  @override
  String get damagePlace => 'Place';

  @override
  String get severityTitle => 'Severity';

  @override
  String get damageSend => 'Send report';

  @override
  String get damagedWarningTitle => 'There is damage';

  @override
  String get conditionAdminsTold =>
      'An administrator will be notified that you are taking it.';

  @override
  String get conditionNoReason => 'No reason given. Ask an administrator.';

  @override
  String get vehicleWrittenOff => 'Written off: cannot be taken';

  @override
  String get vehicleInService => 'The vehicle is in maintenance';

  @override
  String get vehicleInRepair => 'The vehicle is under repair';

  @override
  String get continueTaking => 'Continue taking';

  @override
  String get lastHolders => 'Last holders';

  @override
  String get severityMinor => 'Minor, works';

  @override
  String get severityPartial => 'Works partially';

  @override
  String get severityBroken => 'Does not work';

  @override
  String get typeFailure => 'Failure';

  @override
  String get typeAccident => 'Road accident';

  @override
  String get typeEngine => 'Engine';

  @override
  String get typeTires => 'Tyres';

  @override
  String get typeOther => 'Other';

  @override
  String get vehicleDebt => 'Debt for equipment';

  @override
  String get addInvoice => 'Add repair invoice';

  @override
  String get invoiceAdded => 'Invoice added.';

  @override
  String get myReports => 'My reports';

  @override
  String get noticeReportConfirmed => 'Damage report confirmed';

  @override
  String get noticeReportRejected => 'Damage report rejected';

  @override
  String get noticeCriticalTool => 'A tool is out of order';

  @override
  String get noticeCriticalVehicle => 'Critical vehicle fault';

  @override
  String get paidMark => 'Paid';

  @override
  String genericModel(String name) {
    return '$name, model not specified';
  }

  @override
  String get genericBrand => 'No brand';

  @override
  String get decimalMark => '.';

  @override
  String get homeHello => 'Welcome!';

  @override
  String get homeHeld => 'In hand';

  @override
  String get homeOverdue => 'Overdue';

  @override
  String get homeTransfers => 'Requests';

  @override
  String get homeRecent => 'Recent activity';

  @override
  String get whereTitle => 'Where is a tool';

  @override
  String get whereHint => 'Who has it and when it frees up';

  @override
  String get whereSearch => 'Tool, number, person or site';

  @override
  String get whereNothing => 'Nothing found';

  @override
  String get whereUnknown => 'There is no such tool in your company';

  @override
  String get whereFree => 'Available';

  @override
  String get whereService => 'In service';

  @override
  String get whereLost => 'Lost';

  @override
  String get whereWrittenOff => 'Written off';

  @override
  String get whereNoTerm => 'No return date set';

  @override
  String whereFreeAt(String place) {
    return 'Available · $place';
  }

  @override
  String get whereRentedOut => 'Rented out';

  @override
  String whereRented(String name) {
    return 'Rented out: $name';
  }

  @override
  String whereFreeOn(String date) {
    return 'Frees up $date';
  }

  @override
  String whereLate(String date) {
    return 'Was due back $date';
  }

  @override
  String get qrScan => 'Scan QR';

  @override
  String get qrScanHint => 'Label on a tool: take or return it';

  @override
  String get qrTorch => 'Flashlight';

  @override
  String get qrHint => 'Point the camera at the tool\'s QR label';

  @override
  String get qrDenied => 'No camera access. Allow it in the phone settings.';

  @override
  String get qrForeign => 'This is not a ToolSnap label';

  @override
  String get qrForget => 'Different tool';

  @override
  String get qrNext => 'Next';

  @override
  String get qrFound => 'Found by its label';

  @override
  String get knownToolHint =>
      'The tool is already known. Just one photo left, no recognition needed.';

  @override
  String get chosenFromCard => 'Chosen from the tool card';

  @override
  String get showcaseTitle => 'Presentation mode';

  @override
  String get showcasePreparing => 'Preparing examples…';

  @override
  String get showcaseBanner => 'Presentation: made-up data';

  @override
  String get showcaseManage => 'Manage';

  @override
  String get showcaseAbout =>
      'The app will show a made-up company: tools and vehicles with photos, issues, debts, rentals. You can really take, return and transfer.';

  @override
  String get showcaseSafe =>
      'Your data and unsent actions stay unchanged. A connection is required. Restarting the app turns the mode off.';

  @override
  String get showcaseAs => 'Show as';

  @override
  String get showcaseReset => 'Reset examples';

  @override
  String get showcaseResetTitle => 'Reset the examples?';

  @override
  String get showcaseResetText =>
      'Everything changed during the show will be gone. Real data is not affected.';

  @override
  String get manualNeedsPhoto =>
      'You can choose manually after taking a photo: actions need one.';

  @override
  String get notificationNew => 'New';

  @override
  String get homeAll => 'Full history';

  @override
  String get homeShiftOff => 'Shift not started';

  @override
  String get homeShiftOn => 'Shift in progress';

  @override
  String get confirmOther => 'It is another tool';

  @override
  String get takeShot => 'Take the shot';

  @override
  String get shotFailed => 'The shot failed. Try again.';

  @override
  String get torchOn => 'Turn the flashlight on';

  @override
  String get torchOff => 'Turn the flashlight off';

  @override
  String get torchFailed => 'The flashlight is not available.';

  @override
  String get retakeShot => 'Retake';

  @override
  String get keepShot => 'Keep';

  @override
  String get rotatePhoneHint =>
      'Turn the phone sideways to make the outline larger.';

  @override
  String get editSent => 'Changes sent.';

  @override
  String get editShift => 'Edit shift';

  @override
  String get addShift => 'Add shift';

  @override
  String get editReport => 'Edit report';

  @override
  String get confirmEdits => 'Confirm your edits';

  @override
  String get confirmEditsHint => 'Nothing is sent without confirmation.';

  @override
  String get editReason => 'Reason';

  @override
  String get editReasonRequired => 'Enter a reason.';

  @override
  String get breakIncomplete =>
      'Enter both the start and the end of the break.';

  @override
  String get editDiscardTitle => 'Remove this edit?';

  @override
  String get editDiscardText =>
      'Its text and new photos will be erased from the phone.';

  @override
  String get shiftFrom => 'Start';

  @override
  String get shiftTo => 'End';

  @override
  String get breakFrom => 'Break start';

  @override
  String get breakTo => 'Break end';

  @override
  String get savePlain => 'Save';

  @override
  String get markManual => 'added manually';

  @override
  String get markEdited => 'changed';

  @override
  String get markRevised => 'edited';

  @override
  String get addPhotoLabel => 'Add photo';

  @override
  String editDrafted(String date) {
    return 'Offline: saved as a draft. Confirm by $date.';
  }

  @override
  String editDeadline(String date) {
    return 'Deadline: $date';
  }

  @override
  String removePhotoNumber(String number) {
    return 'Remove photo $number';
  }

  @override
  String get err_access_code_invalid => 'The code is wrong or no longer valid.';

  @override
  String get err_access_denied => 'Access denied';

  @override
  String get err_action_not_accepted => 'The server did not accept the action.';

  @override
  String get err_action_type_already_exists =>
      'Action type: this record already exists.';

  @override
  String get err_action_type_not_found => 'Action type not found.';

  @override
  String get err_action_type_not_found_for_photo_session =>
      'Action type not found.';

  @override
  String get err_action_type_required => 'ActionTypeId is required.';

  @override
  String get err_action_value_invalid =>
      'The text or number is too large: correct it and send again.';

  @override
  String get err_active_assignment_not_found =>
      'There is no active check-out of this tool for this user.';

  @override
  String get err_admin_login_denied => 'The sign-in was rejected in the app.';

  @override
  String get err_admin_login_expired =>
      'The code has expired. Request a new one.';

  @override
  String get err_admin_login_forbidden =>
      'Only the owner or an administrator can confirm a sign-in.';

  @override
  String get err_admin_login_not_found =>
      'There is no such code or it is no longer valid.';

  @override
  String get err_admin_login_pending => 'Waiting for confirmation in the app.';

  @override
  String get err_admin_login_subscription =>
      'The panel opens after the subscription is paid.';

  @override
  String get err_admin_panel_forbidden => 'You have no access to the panel.';

  @override
  String get err_admin_panel_role_forbidden =>
      'The panel is only for the owner, an administrator and the application developer.';

  @override
  String get err_admin_password_login_disabled =>
      'The panel is opened with a code from the mobile app.';

  @override
  String get err_amount_not_positive => 'The amount must be greater than zero.';

  @override
  String get err_brand_already_exists => 'Brand: this record already exists.';

  @override
  String get err_brand_id_empty =>
      'If BrandId is set, it cannot be Guid.Empty.';

  @override
  String get err_brand_not_found => 'Brand not found.';

  @override
  String get err_brand_not_found_for_detected_tool => 'Brand not found.';

  @override
  String get err_brand_not_found_for_model => 'Brand not found.';

  @override
  String get err_brand_not_found_for_tool => 'Brand not found.';

  @override
  String get err_break_already_running => 'A break is already running.';

  @override
  String get err_break_before_shift =>
      'The break is earlier than the shift start.';

  @override
  String get err_break_not_running => 'There is no break to finish.';

  @override
  String get err_breaks_outside_shift =>
      'Breaks must be within the shift and must not overlap.';

  @override
  String get err_cancel_reason_required => 'Enter the reason for cancelling.';

  @override
  String get err_claim_description_required =>
      'Add a description of the receipt.';

  @override
  String get err_claim_file_type => 'Only photos and PDF files are accepted.';

  @override
  String get err_claim_file_types =>
      'Only photos (JPEG, PNG, WebP, HEIC) and PDF files are accepted.';

  @override
  String get err_color_invalid => 'A colour is written as #RRGGBB.';

  @override
  String get err_comment_empty => 'The comment is empty.';

  @override
  String get err_comment_too_long => 'The comment is too long.';

  @override
  String get err_company_name_taken =>
      'A company with this name is already registered. Make the name more specific.';

  @override
  String get err_contour_fields_required =>
      'Enter the contour kind, name and side.';

  @override
  String get err_contour_not_found => 'There is no such contour.';

  @override
  String get err_contour_path_invalid =>
      'A contour may only use M, L, C, Z commands with absolute coordinates.';

  @override
  String get err_contour_side_unknown => 'Unknown side.';

  @override
  String get err_contour_sides_required => 'Choose the required sides.';

  @override
  String get err_correction_reason_required =>
      'Enter the reason for the correction.';

  @override
  String get err_damage_description_required => 'Describe the tool damage.';

  @override
  String get err_damage_photo_required => 'Add a camera photo of the damage.';

  @override
  String get err_debt_not_found => 'Debt not found.';

  @override
  String get err_default_role_not_found => 'Default role not found.';

  @override
  String get err_dependency_failed =>
      'An earlier action that this one depends on did not go through.';

  @override
  String get err_detected_tool_not_found => 'Detected tool not found.';

  @override
  String get err_detected_tool_not_found_for_tool_assignment =>
      'Detected tool not found.';

  @override
  String get err_detection_cancelled => 'Recognition was cancelled.';

  @override
  String get err_detection_daily_limit =>
      'The daily recognition limit is used up. Choose the tool manually.';

  @override
  String get err_detection_failed => 'Recognition failed.';

  @override
  String err_detection_limit_range(String max) {
    return 'The limit must be between 0 and $max.';
  }

  @override
  String get err_detection_no_photos => 'The session has no photos.';

  @override
  String get err_detection_not_configured => 'Recognition is not configured.';

  @override
  String get err_developer_no_company_data =>
      'Company data is not available to the application developer.';

  @override
  String get err_device_disabled_before_send =>
      'The device was disabled before sending.';

  @override
  String get err_dictionary_duplicate =>
      'An entry with this name already exists.';

  @override
  String get err_dictionary_protected =>
      'The system uses this entry: it cannot be changed or deleted.';

  @override
  String get err_dictionary_system_entry =>
      'Only the application developer can change a system entry.';

  @override
  String get err_document_type_not_found => 'Document type not found.';

  @override
  String get err_edit_deadline_passed =>
      'The editing period is over: contact an administrator.';

  @override
  String get err_edit_policy_range =>
      'Days: 0–366, working day: 1–15, hour: 0–23.';

  @override
  String get err_email_already_exists => 'This email is already taken.';

  @override
  String get err_email_taken => 'This email is already taken.';

  @override
  String get err_email_same => 'This is already your email.';

  @override
  String get err_email_invalid => 'Enter a valid email.';

  @override
  String get err_current_password_wrong => 'The current password is wrong.';

  @override
  String get err_email_change_limit =>
      'Too many email change requests. Try again in an hour.';

  @override
  String get err_email_change_missing => 'There is no email change request.';

  @override
  String get err_own_email_needs_confirmation =>
      'Change your own email in the profile: with your password and a confirmation letter.';

  @override
  String get err_email_not_sent =>
      'The letter could not be sent. Try again later.';

  @override
  String get err_file_empty => 'The file is empty.';

  @override
  String get err_file_empty_or_too_large =>
      'The file is empty or larger than 10 MB.';

  @override
  String get err_file_images_only => 'Only image files are allowed.';

  @override
  String get err_file_images_only_accepted => 'Only image files are accepted.';

  @override
  String get err_file_name_required => 'OriginalName is required.';

  @override
  String get err_file_name_too_long =>
      'OriginalName cannot be longer than 255 characters.';

  @override
  String get err_file_not_image =>
      'Only JPEG, PNG or WebP photos are accepted.';

  @override
  String get err_file_over_10mb => 'The file is larger than 10 MB.';

  @override
  String get err_file_required => 'A file is required.';

  @override
  String get err_file_stream_required => 'FileStream is required.';

  @override
  String get err_file_stream_unreadable => 'FileStream must be readable.';

  @override
  String err_file_too_large(String max) {
    return 'The file is larger than $max MB.';
  }

  @override
  String get err_fuel_kind_unknown => 'Unknown fuel type.';

  @override
  String get err_fuel_log_already_reviewed =>
      'The fuel record has already been reviewed.';

  @override
  String get err_fuel_log_not_found => 'Fuel record not found.';

  @override
  String get err_fuel_receipt_add => 'Add a photo of the receipt.';

  @override
  String get err_fuel_receipt_required => 'A photo of the receipt is required.';

  @override
  String get err_gemini_rate_limited =>
      'Gemini has limited the request rate (429).';

  @override
  String get err_grant_duration_range =>
      'The duration must be from one hour to 90 days.';

  @override
  String get err_import_brand_required_tool => 'A model also needs a brand.';

  @override
  String get err_import_brand_required_vehicle => 'A model also needs a make.';

  @override
  String get err_import_control_chars =>
      'The value contains control characters.';

  @override
  String get err_import_cost_negative => 'The cost cannot be negative.';

  @override
  String get err_import_formula =>
      'A value cannot start with =, +, - or @: that is how Excel formulas are written.';

  @override
  String get err_import_hash_required => 'The file hash (SHA-256) is required.';

  @override
  String get err_import_latitude_range =>
      'Latitude must be between -90 and 90.';

  @override
  String err_import_location_type_missing(String value) {
    return 'There is no location type \"$value\" in the dictionary.';
  }

  @override
  String get err_import_longitude_range =>
      'Longitude must be between -180 and 180.';

  @override
  String get err_import_mode_invalid =>
      'The mode must be \"skip\" or \"update\".';

  @override
  String get err_import_no_coordinates =>
      'No coordinates: enter latitude and longitude or refine the address.';

  @override
  String get err_import_no_coordinates_required =>
      'Enter latitude and longitude, or an address they can be found by.';

  @override
  String get err_import_no_rows => 'The file has no data rows.';

  @override
  String err_import_not_number(String column, String value) {
    return '\"$column\": \"$value\" is not a number.';
  }

  @override
  String get err_import_plate_or_vin => 'Enter a plate number or a VIN.';

  @override
  String get err_import_price_negative =>
      'The purchase price cannot be negative.';

  @override
  String get err_import_record_exists => 'This record already exists.';

  @override
  String err_import_required(String column) {
    return '\"$column\" is not filled in.';
  }

  @override
  String err_import_role_invalid(String admin, String value, String worker) {
    return 'Role: only \"$worker\" or \"$admin\" is allowed, not \"$value\".';
  }

  @override
  String get err_import_role_missing => 'The role was not found.';

  @override
  String get err_import_row_failed => 'The row could not be processed.';

  @override
  String get err_import_row_invalid =>
      'Every row must have a number and cells.';

  @override
  String get err_import_rows_duplicated => 'Row numbers are duplicated.';

  @override
  String err_import_status_missing(String value) {
    return 'There is no status \"$value\" in the dictionary.';
  }

  @override
  String err_import_too_many_rows(String max) {
    return 'The file has more than $max rows. Split it into several files.';
  }

  @override
  String get err_import_type_unknown => 'There is no such import type.';

  @override
  String err_import_unit_invalid(String value) {
    return 'Usage unit: \"$value\" is not valid.';
  }

  @override
  String err_import_value_too_long(String max) {
    return 'The value is longer than $max characters.';
  }

  @override
  String get err_import_year_invalid =>
      'The production year must be a year, for example 2019.';

  @override
  String err_import_yes_no(String column) {
    return '\"$column\": only \"так\" (yes) or \"ні\" (no) is allowed.';
  }

  @override
  String get err_inactive_user => 'The user is deactivated.';

  @override
  String get err_invalid_credentials => 'Wrong login or password.';

  @override
  String get err_invalid_data => 'Invalid data.';

  @override
  String get err_invalid_password => 'Wrong password.';

  @override
  String get err_invalid_refresh_token =>
      'The session has ended. Sign in again.';

  @override
  String get err_invalid_user_password => 'Wrong password.';

  @override
  String get err_items_required => 'The list of items must not be empty.';

  @override
  String get err_language_unknown => 'There is no such language.';

  @override
  String get err_location_already_exists =>
      'Location: this record already exists.';

  @override
  String get err_location_not_found => 'Location not found.';

  @override
  String get err_location_not_found_for_assignment => 'Location not found.';

  @override
  String get err_location_not_found_for_tool_assignment =>
      'Location not found.';

  @override
  String get err_location_required => 'LocationId is required.';

  @override
  String get err_location_type_already_exists =>
      'Location type: this record already exists.';

  @override
  String get err_location_type_not_found => 'Location type not found.';

  @override
  String get err_location_type_not_found_for_location =>
      'Location type not found.';

  @override
  String get err_login_code_create_failed =>
      'Could not create the sign-in code.';

  @override
  String get err_login_required => 'Enter an email, phone or username.';

  @override
  String get err_maintenance_not_found => 'Maintenance record not found.';

  @override
  String get err_model_already_exists => 'Model: this record already exists.';

  @override
  String get err_model_brand_mismatch_for_tool =>
      'The model belongs to a different brand.';

  @override
  String get err_model_id_empty =>
      'If ModelId is set, it cannot be Guid.Empty.';

  @override
  String get err_model_mismatch_for_detected_tool =>
      'The model does not match the tool type or brand.';

  @override
  String get err_model_not_found => 'Model not found.';

  @override
  String get err_model_not_found_for_detected_tool => 'Model not found.';

  @override
  String get err_model_not_found_for_tool => 'Model not found.';

  @override
  String get err_model_type_mismatch_for_tool =>
      'The model belongs to a different tool type.';

  @override
  String get err_module_disabled => 'The module is not enabled.';

  @override
  String get err_module_unknown => 'Unknown module.';

  @override
  String get err_nickname_taken => 'A tool with this nickname already exists.';

  @override
  String err_nickname_too_long(String max, String noteMax) {
    return 'A nickname is up to $max characters, the note up to $noteMax.';
  }

  @override
  String get err_not_assigned_to_you => 'This is no longer assigned to you.';

  @override
  String get err_object_not_found => 'Site not found.';

  @override
  String get err_own_account_only =>
      'This action is allowed only for your own account.';

  @override
  String get err_own_role_change_forbidden =>
      'You cannot change your own role.';

  @override
  String get err_password_reset_forbidden =>
      'You cannot reset this user\'s password.';

  @override
  String get err_payment_failed => 'The payment failed. No money was charged.';

  @override
  String get err_payment_kind_unknown => 'Unknown payment type.';

  @override
  String get err_payment_unavailable =>
      'Payment is not available yet. Try again later.';

  @override
  String get err_period_invalid => 'Invalid period.';

  @override
  String get err_permission_required => 'Choose at least one item.';

  @override
  String get err_permission_unknown => 'There is no such permission.';

  @override
  String get err_phone_format =>
      'Phone: for example +380671234567 or 0671234567.';

  @override
  String get err_phone_taken => 'This phone number is already taken.';

  @override
  String get err_photo_add_required => 'Add a photo.';

  @override
  String get err_photo_check_decided => 'This photo already has a decision.';

  @override
  String get err_photo_check_not_open => 'This check does not need a decision.';

  @override
  String get err_photo_for_detection_not_found => 'Detection photo not found.';

  @override
  String get err_photo_foreign => 'These photos were taken by another user.';

  @override
  String err_photo_missing_sides(String list) {
    return 'Missing photos: $list.';
  }

  @override
  String get err_photo_required =>
      'Add a photo: the action is not accepted without it.';

  @override
  String get err_photo_session_not_found => 'Photo session not found.';

  @override
  String get err_photo_session_not_found_for_detected_tool =>
      'Photo session not found.';

  @override
  String get err_photo_session_not_found_for_photo =>
      'Photo session not found.';

  @override
  String get err_photo_type_already_exists =>
      'Photo type: this record already exists.';

  @override
  String get err_photo_type_not_found => 'Photo type not found.';

  @override
  String get err_photo_type_not_found_for_tool_photo => 'Photo type not found.';

  @override
  String get err_photo_type_not_found_for_vehicle_photo =>
      'Photo type not found.';

  @override
  String get err_photo_type_required => 'PhotoTypeId is required.';

  @override
  String get err_photo_used =>
      'These photos are already used for another action.';

  @override
  String get err_reason_required => 'Enter the reason.';

  @override
  String get err_receipt_photo_required => 'Add a photo of the invoice.';

  @override
  String get err_receipt_required => 'A photo of the receipt is required.';

  @override
  String get err_record_gone => 'The record no longer exists.';

  @override
  String get err_record_in_use =>
      'The record is used by other data, so it cannot be deleted.';

  @override
  String get err_record_not_found => 'Record not found.';

  @override
  String get err_refresh_token_expired =>
      'The session has ended. Sign in again.';

  @override
  String get err_rental_closed => 'The rental is already closed.';

  @override
  String get err_rental_deposit_exceeded =>
      'You cannot refund more than the deposit paid.';

  @override
  String get err_rental_due_before_start =>
      'The return must be after the rental starts.';

  @override
  String get err_rental_handed_over =>
      'The client already has the tool: take it back and close the rental with a settlement.';

  @override
  String get err_rental_item_closed => 'This rental item is already closed.';

  @override
  String get err_rental_item_duplicated => 'A tool is repeated.';

  @override
  String get err_rental_item_handed_over =>
      'The tool has already been handed over to the client.';

  @override
  String get err_rental_item_returned => 'This tool has already been returned.';

  @override
  String get err_rental_items_required => 'Add at least one tool.';

  @override
  String get err_rental_not_found => 'Rental not found.';

  @override
  String get err_rental_not_returned => 'First take back all the tools.';

  @override
  String get err_rental_partially_returned =>
      'Some tools are already returned: close the rental with a settlement.';

  @override
  String get err_rental_price_negative => 'The daily price cannot be negative.';

  @override
  String get err_rental_return_before_start =>
      'The return is earlier than the rental start.';

  @override
  String err_rental_tool_in_rental(String serial) {
    return 'Tool $serial is already in another rental.';
  }

  @override
  String err_rental_tool_on_hands(String serial) {
    return 'Tool $serial is currently checked out to a worker.';
  }

  @override
  String err_rental_tool_unavailable(String serial) {
    return 'Tool $serial is lost, written off or in maintenance.';
  }

  @override
  String get err_renter_name_required => 'Enter the customer name.';

  @override
  String get err_renter_not_found => 'Customer not found.';

  @override
  String get err_renter_required => 'Choose a customer.';

  @override
  String get err_repair_cost_negative => 'The repair cost cannot be negative.';

  @override
  String get err_report_amount_required =>
      'Enter the amount the worker has to pay.';

  @override
  String get err_report_clarify_required =>
      'Write what exactly needs clarification.';

  @override
  String get err_report_decision_made =>
      'The payment decision is already made; change the debt in Liability.';

  @override
  String get err_report_last_photo =>
      'The report must keep at least one photo.';

  @override
  String get err_report_no_responsible =>
      'There is no worker to charge the debt to.';

  @override
  String get err_report_not_found => 'Report not found.';

  @override
  String get err_report_not_yours => 'This is not assigned to you.';

  @override
  String get err_report_object_required => 'Choose a site.';

  @override
  String get err_report_payer_unknown => 'Unknown payer.';

  @override
  String err_report_photos_range(String max) {
    return 'Add from 1 to $max photos.';
  }

  @override
  String get err_report_photos_too_large =>
      'The report photos are larger than 15 MB in total.';

  @override
  String get err_report_severity_required => 'Choose the severity.';

  @override
  String get err_report_stage_unknown => 'Unknown report stage.';

  @override
  String get err_report_status_invalid =>
      'The status is accepted or needs_info.';

  @override
  String get err_report_status_unknown => 'Unknown status.';

  @override
  String get err_report_subject_required =>
      'Choose a tool or a piece of equipment.';

  @override
  String err_report_too_many_photos(String max) {
    return 'No more than $max photos.';
  }

  @override
  String get err_report_too_many_tools => 'Too many tools.';

  @override
  String get err_report_tool_not_found =>
      'A tool from the report was not found.';

  @override
  String get err_report_type_unknown => 'Unknown report type.';

  @override
  String get err_request_file_not_image =>
      'Only a photo or a screenshot can be attached.';

  @override
  String get err_request_text_required => 'Describe the request.';

  @override
  String get err_request_type_unknown => 'There is no such request type.';

  @override
  String get err_role_already_exists => 'Role: this record already exists.';

  @override
  String get err_role_assign_forbidden => 'You cannot assign this role.';

  @override
  String get err_role_in_use =>
      'The role is assigned to users, so it cannot be deleted.';

  @override
  String get err_role_not_found => 'Role not found.';

  @override
  String get err_role_not_found_for_authentication => 'Role not found.';

  @override
  String get err_role_not_found_for_user => 'Role not found.';

  @override
  String get err_self_coupling => 'Equipment cannot be coupled to itself.';

  @override
  String get err_serial_too_long =>
      'SerialNumber cannot be longer than 100 characters.';

  @override
  String get err_session_disabled => 'This device has been disabled.';

  @override
  String get err_session_ended => 'The session has ended.';

  @override
  String get err_session_required => 'The photo session is required.';

  @override
  String get err_shift_already_open => 'A shift is already open.';

  @override
  String get err_shift_end_before_start =>
      'The shift must end after it starts.';

  @override
  String get err_shift_end_earlier => 'The shift ends before it starts.';

  @override
  String get err_shift_end_in_future => 'The shift cannot end in the future.';

  @override
  String get err_shift_not_found => 'Shift not found.';

  @override
  String get err_shift_not_open => 'There is no open shift.';

  @override
  String get err_shift_reopen_forbidden => 'A closed shift cannot be reopened.';

  @override
  String get err_shifts_overlap => 'Shifts must not overlap.';

  @override
  String get err_sign_in_required => 'You need to sign in.';

  @override
  String get err_status_unknown => 'There is no such status.';

  @override
  String get err_subscription_expired =>
      'The subscription has ended: new check-outs, transfers and shifts are unavailable. Pay to continue.';

  @override
  String get err_subscription_payment_required =>
      'Company data is available after the subscription is paid. Only the demo works for now.';

  @override
  String get err_subscription_period_invalid =>
      'The period is month, quarter or year.';

  @override
  String get err_showcase_action_unavailable =>
      'This action is not available in presentation mode.';

  @override
  String get err_showcase_ended =>
      'Presentation mode has ended. Turn it on again.';

  @override
  String get err_showcase_missing => 'There is no presentation yet.';

  @override
  String get err_comparison_limit_reached =>
      'The daily AI check limit has been reached.';

  @override
  String get err_comparison_photos_invalid =>
      'Choose two different photos from this report.';

  @override
  String get err_comparison_failed =>
      'The photos could not be compared. Try again later.';

  @override
  String get err_subscription_required =>
      'The admin panel opens after the subscription is paid.';

  @override
  String get err_sync_action_invalid =>
      'Every action must have an identifier and a type.';

  @override
  String get err_sync_action_unknown =>
      'The server does not know this action. Update the app.';

  @override
  String get err_sync_file_broken => 'The action file is damaged.';

  @override
  String get err_sync_key_reused =>
      'An action with this key has already been sent.';

  @override
  String get err_sync_module_disabled =>
      'This module is turned off in the company.';

  @override
  String get err_sync_rental_admin_only =>
      'Only the company owner or an administrator can hand a tool over to a customer and take it back.';

  @override
  String get err_sync_subscription_expired =>
      'The subscription has ended: new check-outs and transfers are unavailable. Pay to continue.';

  @override
  String get err_sync_subscription_required =>
      'Company data is available after the subscription is paid.';

  @override
  String err_sync_too_many_actions(String max) {
    return 'No more than $max actions in one request.';
  }

  @override
  String get err_system_role_protected =>
      'A system role cannot be changed or deleted.';

  @override
  String get err_temporary_password_change_required =>
      'Change the temporary password first.';

  @override
  String get err_theme_unknown => 'There is no such theme.';

  @override
  String get err_time_in_future => 'A time in the future is not allowed.';

  @override
  String get err_too_many_attempts =>
      'Too many attempts. Try again a bit later.';

  @override
  String get err_too_many_ids => 'No more than 200 ids per request.';

  @override
  String get err_too_many_password_attempts =>
      'Too many password attempts. Try again later.';

  @override
  String get err_too_many_session_photos =>
      'Too many photos in the session: 20 at most.';

  @override
  String get err_tool_already_exists => 'Tool: this record already exists.';

  @override
  String get err_tool_already_rented =>
      'The tool is already in another rental.';

  @override
  String get err_tool_already_taken => 'The tool is already taken.';

  @override
  String get err_tool_assignment_already_exists =>
      'Check-out: this record already exists.';

  @override
  String get err_tool_assignment_already_returned =>
      'The tool is already returned.';

  @override
  String get err_tool_assignment_due_date_in_past =>
      'The due date must be in the future.';

  @override
  String get err_tool_assignment_evidence =>
      'The action was not accepted without evidence.';

  @override
  String get err_tool_assignment_not_damaged =>
      'The check-out is not marked as damaged, so a damage photo cannot be attached.';

  @override
  String get err_tool_assignment_not_found => 'Check-out not found.';

  @override
  String get err_tool_assignment_not_found_for_tool_transfer =>
      'Check-out not found.';

  @override
  String get err_tool_damage_description_required =>
      'Describe the tool damage.';

  @override
  String get err_tool_liability_already_closed =>
      'The liability record is already closed.';

  @override
  String get err_tool_liability_already_open =>
      'This check-out already has an open liability record.';

  @override
  String get err_tool_liability_assignment_not_found => 'Check-out not found.';

  @override
  String get err_tool_liability_claim_already_pending =>
      'A receipt for this debt is already under review.';

  @override
  String get err_tool_liability_no_pending_claim =>
      'There is no claim waiting for review.';

  @override
  String get err_tool_liability_not_debt => 'This debt no longer exists.';

  @override
  String get err_tool_liability_not_editable =>
      'This is not a debt record and cannot be changed this way.';

  @override
  String get err_tool_liability_not_found => 'Liability record not found.';

  @override
  String get err_tool_liability_not_found_for_assignment =>
      'There is no open liability record for this check-out.';

  @override
  String get err_tool_liability_not_pending_damage =>
      'There is no damage report waiting for review.';

  @override
  String get err_tool_not_assigned_to_user =>
      'The tool is not assigned to this worker.';

  @override
  String get err_tool_not_assigned_to_you =>
      'The tool is no longer assigned to you.';

  @override
  String get err_tool_not_found => 'Tool not found.';

  @override
  String get err_tool_not_found_for_tool_assignment => 'Tool not found.';

  @override
  String get err_tool_not_found_for_tool_photo => 'Tool not found.';

  @override
  String get err_tool_not_found_for_tool_transfer => 'Tool not found.';

  @override
  String get err_tool_photo_already_exists =>
      'Tool photo: this record already exists.';

  @override
  String get err_tool_photo_not_found => 'Tool photo not found.';

  @override
  String get err_tool_rented => 'The tool is rented to a customer.';

  @override
  String get err_tool_status_already_exists =>
      'Tool status: this record already exists.';

  @override
  String get err_tool_status_not_found => 'Tool status not found.';

  @override
  String get err_tool_status_not_found_for_tool => 'Tool status not found.';

  @override
  String get err_tool_status_required => 'ToolStatusId is required.';

  @override
  String get err_tool_transfer_assignment_closed =>
      'It is already returned: the transfer cannot be accepted.';

  @override
  String get err_tool_transfer_evidence =>
      'The action was not accepted without evidence.';

  @override
  String get err_tool_transfer_not_found => 'Transfer not found.';

  @override
  String get err_tool_transfer_not_pending =>
      'The transfer is already processed or cancelled.';

  @override
  String get err_tool_transfer_pending_already_exists =>
      'There is already a transfer request for this.';

  @override
  String get err_tool_transfer_self_transfer =>
      'You cannot transfer a tool to yourself.';

  @override
  String get err_tool_transfer_unauthorized =>
      'You cannot respond to this transfer.';

  @override
  String get err_tool_type_already_exists =>
      'Tool type: this record already exists.';

  @override
  String get err_tool_type_not_found => 'Tool type not found.';

  @override
  String get err_tool_type_not_found_for_detected_tool =>
      'Tool type not found.';

  @override
  String get err_tool_type_not_found_for_model => 'Tool type not found.';

  @override
  String get err_tool_type_not_found_for_tool => 'Tool type not found.';

  @override
  String get err_tool_type_required => 'ToolTypeId is required.';

  @override
  String get err_tool_unavailable =>
      'The tool is lost, written off or in maintenance.';

  @override
  String get err_tool_unavailable_for_transfer =>
      'The tool is lost, written off or in maintenance.';

  @override
  String get err_transfer_not_for_you =>
      'This transfer is not addressed to you.';

  @override
  String get err_transfer_not_found => 'Transfer not found.';

  @override
  String get err_transfer_to_self =>
      'You cannot transfer equipment to yourself.';

  @override
  String get err_translation_fields_required => 'Enter the key and the value.';

  @override
  String get err_unexpected => 'Unexpected error. Please try again.';

  @override
  String get err_usage_negative =>
      'Mileage and engine hours cannot be negative.';

  @override
  String get err_usage_required => 'Enter the mileage or engine hours.';

  @override
  String get err_user_action_forbidden =>
      'You cannot perform this action on the user.';

  @override
  String get err_user_already_exists => 'User: this record already exists.';

  @override
  String get err_user_change_forbidden => 'You cannot change this user.';

  @override
  String get err_user_delete_forbidden => 'You cannot delete this user.';

  @override
  String get err_user_id_required => 'UserId is required.';

  @override
  String get err_user_in_use =>
      'The user appears in history (check-outs, transfers, refuelling and so on), so it cannot be deleted. Deactivate the account.';

  @override
  String get err_user_not_active => 'The user is deactivated.';

  @override
  String get err_user_not_found => 'User not found.';

  @override
  String get err_user_not_found_for_assignment => 'User not found.';

  @override
  String get err_user_not_found_for_fuel_log => 'User not found.';

  @override
  String get err_user_not_found_for_photo_session => 'User not found.';

  @override
  String get err_user_not_found_for_tool_assignment => 'User not found.';

  @override
  String get err_user_not_found_for_tool_transfer => 'User not found.';

  @override
  String get err_user_not_found_for_transfer => 'User not found.';

  @override
  String get err_user_session_not_found => 'There is no such session.';

  @override
  String get err_username_format =>
      'Username: 3–32 Latin letters, digits, dot, hyphen or underscore; starts with a letter.';

  @override
  String get err_username_taken => 'This username is already taken.';

  @override
  String get err_validation_failed => 'Check the entered data.';

  @override
  String get err_value_too_long => 'The value is too long.';

  @override
  String get err_vehicle_already_assigned => 'The equipment is already taken.';

  @override
  String get err_vehicle_already_coupled => 'The equipment is already coupled.';

  @override
  String get err_vehicle_already_exists =>
      'Equipment: this record already exists.';

  @override
  String get err_vehicle_assignment_already_returned =>
      'The equipment is already returned.';

  @override
  String get err_vehicle_assignment_evidence =>
      'The action was not accepted without evidence.';

  @override
  String get err_vehicle_assignment_not_found =>
      'Equipment assignment not found.';

  @override
  String get err_vehicle_brand_already_exists =>
      'Equipment brand: this record already exists.';

  @override
  String get err_vehicle_brand_in_use =>
      'The equipment brand is in use, so it cannot be deleted.';

  @override
  String get err_vehicle_brand_not_found => 'Equipment brand not found.';

  @override
  String get err_vehicle_brand_not_found_for_model =>
      'Equipment brand not found.';

  @override
  String get err_vehicle_category_already_exists =>
      'Equipment category: this record already exists.';

  @override
  String get err_vehicle_category_in_use =>
      'The equipment category is in use, so it cannot be deleted.';

  @override
  String get err_vehicle_category_not_found => 'Equipment category not found.';

  @override
  String get err_vehicle_category_not_found_for_model =>
      'Equipment category not found.';

  @override
  String get err_vehicle_coupling_already_closed =>
      'The coupling is already closed.';

  @override
  String get err_vehicle_coupling_holder_only =>
      'Only the person who has the tractor or an administrator can change the coupling.';

  @override
  String get err_vehicle_coupling_not_found => 'Coupling not found.';

  @override
  String get err_vehicle_document_not_found => 'Equipment document not found.';

  @override
  String get err_vehicle_document_type_already_exists =>
      'Document type: this record already exists.';

  @override
  String get err_vehicle_document_type_in_use =>
      'The document type is in use, so it cannot be deleted.';

  @override
  String get err_vehicle_document_type_not_found => 'Document type not found.';

  @override
  String get err_vehicle_in_use =>
      'The equipment has related records, so it cannot be deleted.';

  @override
  String get err_vehicle_maintenance_not_found =>
      'Maintenance record not found.';

  @override
  String get err_vehicle_model_already_exists =>
      'Equipment model: this record already exists.';

  @override
  String get err_vehicle_model_in_use =>
      'The model is used by equipment, so it cannot be deleted.';

  @override
  String get err_vehicle_model_mismatch =>
      'The model belongs to another category or brand.';

  @override
  String get err_vehicle_model_not_found => 'Equipment model not found.';

  @override
  String get err_vehicle_model_not_found_for_vehicle =>
      'Equipment model not found.';

  @override
  String get err_vehicle_not_assigned_to_user =>
      'The equipment is not assigned to this worker.';

  @override
  String get err_vehicle_not_assigned_to_you =>
      'The equipment is no longer assigned to you.';

  @override
  String get err_vehicle_not_found => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_assignment => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_coupling => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_document => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_fuel_log => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_maintenance => 'Equipment not found.';

  @override
  String get err_vehicle_not_found_for_photo => 'Equipment not found.';

  @override
  String get err_vehicle_photo_not_found => 'Equipment photo not found.';

  @override
  String get err_vehicle_status_already_exists =>
      'Equipment status: this record already exists.';

  @override
  String get err_vehicle_status_in_use =>
      'The status is in use, so it cannot be deleted.';

  @override
  String get err_vehicle_status_not_found => 'Equipment status not found.';

  @override
  String get err_vehicle_transfer_already_pending =>
      'There is already a transfer request for this equipment.';

  @override
  String get err_vehicle_transfer_assignment_closed =>
      'The equipment is already returned: the transfer cannot be accepted.';

  @override
  String get err_vehicle_transfer_evidence =>
      'The action was not accepted without evidence.';

  @override
  String get err_vehicle_transfer_not_found => 'Equipment transfer not found.';

  @override
  String get err_vehicle_transfer_not_pending =>
      'The transfer is already processed or cancelled.';

  @override
  String get err_vehicle_transfer_unauthorized =>
      'You cannot respond to this transfer.';

  @override
  String get err_vehicle_written_off =>
      'The vehicle is written off: it cannot be taken or handed over.';

  @override
  String get err_work_note_required => 'Describe the work done.';

  @override
  String get err_work_report_not_found => 'Report not found.';

  @override
  String get errSide_front => 'front';

  @override
  String get errSide_back => 'back';

  @override
  String get errSide_left => 'left';

  @override
  String get errSide_right => 'right';

  @override
  String get errSide_dashboard => 'dashboard with mileage or engine hours';

  @override
  String get err_photos_locked =>
      'These photos already have an action or a decision: they cannot be changed or added to.';

  @override
  String get errField_fullName => 'Full name';

  @override
  String get errField_email => 'E-mail';

  @override
  String get errField_phone => 'Phone';

  @override
  String get errField_username => 'Username';

  @override
  String get errField_password => 'Password';

  @override
  String get errField_newPassword => 'New password';

  @override
  String get errField_currentPassword => 'Current password';

  @override
  String get errField_companyName => 'Company name';

  @override
  String get errField_title => 'Name';

  @override
  String get errField_name => 'Name';

  @override
  String get errField_address => 'Address';

  @override
  String get errField_latitude => 'Latitude';

  @override
  String get errField_longitude => 'Longitude';

  @override
  String get errField_note => 'Note';

  @override
  String get errField_comment => 'Comment';

  @override
  String get errField_description => 'Description';

  @override
  String get errField_text => 'Text';

  @override
  String get errField_reason => 'Reason';

  @override
  String get errField_price => 'Price';

  @override
  String get errField_amount => 'Amount';

  @override
  String get errField_cost => 'Cost';

  @override
  String get errField_deposit => 'Deposit';

  @override
  String get errField_prepayment => 'Prepayment';

  @override
  String get errField_liters => 'Litres';

  @override
  String get errField_usageAtEvent => 'Mileage or engine hours';

  @override
  String get errField_serialNumber => 'Serial number';

  @override
  String get errField_plateNumber => 'Plate number';

  @override
  String get errField_vin => 'VIN';

  @override
  String get errField_yearMade => 'Year of manufacture';

  @override
  String get errField_number => 'Number';

  @override
  String get errField_dueAt => 'Due date';

  @override
  String get errField_endedAt => 'End';

  @override
  String get errField_file => 'File';

  @override
  String get errField_photos => 'Photos';

  @override
  String get errField_photoSessionId => 'Photos';

  @override
  String get errField_toolId => 'Tool';

  @override
  String get errField_toolTypeId => 'Tool type';

  @override
  String get errField_toolStatusId => 'Status';

  @override
  String get errField_brandId => 'Brand';

  @override
  String get errField_modelId => 'Model';

  @override
  String get errField_locationId => 'Site';

  @override
  String get errField_takenLocationId => 'Site';

  @override
  String get errField_returnedLocationId => 'Site';

  @override
  String get errField_locationTypeId => 'Site type';

  @override
  String get errField_userId => 'Worker';

  @override
  String get errField_toUserId => 'Recipient';

  @override
  String get errField_roleId => 'Role';

  @override
  String get errField_vehicleId => 'Vehicle';

  @override
  String get errField_vehicleCategoryId => 'Category';

  @override
  String get errField_vehicleStatusId => 'Status';

  @override
  String get errField_vehicleBrandId => 'Brand';

  @override
  String get errField_vehicleDocumentTypeId => 'Document type';

  @override
  String get errField_renterId => 'Renter';

  @override
  String errRuleRequired(String field) {
    return '$field: required';
  }

  @override
  String errRuleTooLong(String field, String max) {
    return '$field: at most $max characters';
  }

  @override
  String errRuleTooShort(String field, String min) {
    return '$field: at least $min characters';
  }

  @override
  String errRuleRange(String field, String min, String max) {
    return '$field: from $min to $max';
  }

  @override
  String errRuleRangeMin(String field, String min) {
    return '$field: at least $min';
  }

  @override
  String errRuleRangeMax(String field, String max) {
    return '$field: at most $max';
  }

  @override
  String errRuleFormat(String field) {
    return '$field: wrong format';
  }

  @override
  String errRuleInvalid(String field) {
    return '$field: this value is not accepted';
  }

  @override
  String get openAppSettings => 'Open settings';

  @override
  String get locationApproximate =>
      'The app sees only an approximate location. Turn on “Precise location” in the app settings.';
}
