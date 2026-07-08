/// Centralized copy for the entire app.
///
/// Tone rule (firm requirement from the PRD): every string here is neutral,
/// polite, and procedural. Never phrased as a denial, fault, or failure
/// directed at the officer or the department. This file is the single place
/// to review that tone in one pass — please read through it and flag
/// anything that reads wrong before I wire it into screens.
///
/// This is seeded with the flows built so far (auth → registration →
/// pending approval) plus shared generic/error/permission copy. I'll extend
/// this file as each subsequent feature is built, rather than scattering new
/// strings inline in widgets.
class AppStrings {
  AppStrings._();

  // ---- App-wide ----------------------------------------------------------
  static const appName = 'Nirikshan';
  static const genericErrorTitle = 'Something needs a moment';
  static const genericErrorBody =
      'This information is not yet available. Please try again shortly.';
  static const retry = 'Try again';
  static const cancel = 'Cancel';
  static const confirm = 'Confirm';
  static const loading = 'Loading…';

  // ---- Auth: login ---------------------------------------------------------
  static const loginTitle = 'Officer Sign In';
  static const loginSubtitle = 'Sign in with your registered credentials.';
  static const emailLabel = 'Email';
  static const passwordLabel = 'Password';
  static const loginButton = 'Sign In';
  static const loginGoToSignup = "Don't have an account? Register";
  static const loginFailed =
      'Those details did not match our records. Please check and try again.';
  static const loginNetworkIssue =
      'Sign in is not available right now. Please check your connection and try again.';
  static const emailRequired = 'Please enter your email address.';
  static const passwordRequired = 'Please enter your password.';

  // ---- Auth: signup / registration ----------------------------------------
  static const registrationTitle = 'Officer Registration';
  static const registrationSubtitle =
      'Enter your details below. Your registration will be reviewed by your station administrator.';
  static const fullNameLabel = 'Full Name';
  static const rankLabel = 'Rank';
  static const badgeNumberLabel = 'Badge Number';
  static const phoneLabel = 'Phone Number';
  static const districtLabel = 'District';
  static const stationLabel = 'Station';
  static const submitRegistration = 'Submit Registration';
  static const registrationSubmitted =
      'Your registration has been submitted for review.';
  static const registrationFailed =
      'Your registration could not be submitted just now. Please review the details and try again.';
  static const registrationDuplicate =
      'A registration with these details already exists. Please sign in instead, or contact your station administrator.';
  static const registrationGoToLogin = 'Already registered? Sign in';

  // ---- Pending approval ------------------------------------------------------
  static const pendingTitle = 'Registration Under Review';
  static const pendingBody =
      'Your registration is being reviewed by your station administrator. This screen will update automatically once a decision is recorded.';
  static const pendingWaitHint = 'No action is needed from you right now.';
  static const rejectedTitle = 'Registration Not Approved';
  static const rejectedBody =
      'Your registration was not approved at this time. Please contact your station administrator for details.';
  static const rejectedReviewNoteLabel = 'Note from review:';
  static const signOut = 'Sign Out';

  // ---- Permissions (polite, never framed as denial) --------------------------
  static const locationPermissionTitle = 'Location Access';
  static const locationPermissionBody =
      'Location access is used to record your position while on duty. Please allow location access to continue.';
  static const locationPermissionUnavailable =
      'Location access is not yet available. Please enable it from your device settings to use live tracking.';
  static const cameraPermissionUnavailable =
      'Camera access is not yet available. Please contact your station administrator.';
  static const notificationPermissionUnavailable =
      'Notifications are not yet enabled. You can turn these on from your device settings.';

  // ---- Home ------------------------------------------------------------------
  static const homeGreeting = 'Welcome back';
  static const homeNoUnit = 'No unit assigned yet.';
  static const homeNoDeployment = 'No deployment assigned yet.';
  static const quickActionStartDuty = 'Start Duty';
  static const quickActionEndDuty = 'End Duty';
  static const quickActionTracking = 'Live Tracking';
  static const quickActionAttendance = 'Attendance';
  static const quickActionAlerts = 'Alerts';
  static const quickActionVideoRequest = 'Video Request';
  static const quickActionProfile = 'Profile';
  static const quickActionDeployment = 'Deployment';

  // ---- Deployment --------------------------------------------------------------
  static const deploymentTitle = 'Deployment Details';
  static const deploymentNoneAssigned =
      'You do not have an active deployment assigned yet.';
  static const deploymentInstructionsLabel = 'Instructions';
  static const deploymentZoneLabel = 'Zone';
  static const deploymentPriorityLabel = 'Priority';
  static const deploymentUnavailable =
      'Your assignment details are not yet available.';

  // ---- Tracking / geofence (never phrased as fault) ------------------------------
  static const trackingTitle = 'Live Tracking';
  static const complianceInside = 'Within assigned zone';
  static const complianceOutside = 'Outside assigned zone';
  static const complianceUnknown = 'Zone status not yet available';
  static const trackingStartHint = 'Tracking begins once duty has started.';

  // ---- Attendance ----------------------------------------------------------------
  static const attendanceTitle = 'Attendance';
  static const attendanceStartDuty = 'Start Duty';
  static const attendanceEndDuty = 'End Duty';
  static const attendanceTodayLabel = "Today's Record";
  static const attendanceHistoryLabel = 'Recent History';
  static const attendanceNoRecord = 'No attendance recorded for today yet.';
  static const attendanceStartFailed =
      'Duty could not be started just now. Please try again.';
  static const attendanceEndFailed =
      'Duty could not be ended just now. Please try again.';

  // ---- SOS / Alerts ------------------------------------------------------------
  static const sosButtonLabel = 'SOS';
  static const sosConfirmTitle = 'Send Emergency Alert?';
  static const sosConfirmBody =
      'This will immediately notify your station with your current location. Only proceed if this is a genuine emergency.';
  static const sosConfirmSend = 'Send Alert';
  static const sosSentConfirmation = 'Your alert has been sent.';
  static const sosSendFailed =
      'Your alert could not be sent just now. Please try again immediately, or contact your station directly.';
  static const alertHistoryTitle = 'Alert History';
  static const alertHistoryEmpty = 'No alerts recorded yet.';

  // Stored on the officer_alerts row itself (title/message columns) —
  // distinct from the UI copy above, which is for the confirm dialog
  // and toast. This is what supervisors/dashboard and the alert
  // history list actually display per alert.
  static const alertSosTitle = 'Emergency Alert';
  static const alertSosMessage =
      'An SOS alert has been raised. Immediate assistance may be required at the reported location.';
  static const alertGeofenceBreachTitle = 'Zone Status Update';
  static const alertGeofenceBreachMessage =
      'Officer position is currently outside the assigned zone.';
  static const alertLowBatteryTitle = 'Battery Level Notice';
  static const alertLowBatteryMessage =
      'Device battery level is low and may affect location reporting.';

  // ---- Video request --------------------------------------------------------------
  static const videoRequestTitle = 'Video Request';
  static const videoRequestNone = 'No video request at this time.';
  static const videoRequestPending = 'A video request is awaiting your response.';
  static const videoRequestActive = 'Video session in progress.';
  static const videoRequestEnded = 'Video session ended.';
  static const videoRequestAccept = 'Accept Request';
  static const videoRequestDecline = 'Decline';
  static const videoRequestEndSession = 'End Session';
  // ---- Profile -----------------------------------------------------------------
  static const profileTitle = 'Profile';
  static const profileUnitLabel = 'Unit';
  static const profileStationLabel = 'Station';
  static const profileStatusLabel = 'Status';
  static const trackingStartAction = 'Start Tracking';
  static const trackingStopAction = 'Stop Tracking';
  // ---- Empty states (shared) -----------------------------------------------------
  static const emptyGeneric = 'Nothing to show here yet.';
}