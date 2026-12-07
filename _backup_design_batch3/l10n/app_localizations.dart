import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'HTI Reporting System',
      'language': 'English',
      'toggleLanguage': 'Switch Language',
      'arabic': 'Ø§Ù„Ø¹Ø±Ø¨ÙŠØ©',
      'english': 'English',
      
      // Roles
      'citizen': 'Student',
      'officer': 'Security',
      'lawyer': 'Lawyer',

      // Login Screen
      'welcomeBack': 'Welcome Back',
      'signInSub': 'Sign in with your university ID',
      'nationalId': 'University ID',
      'password': 'Password',
      'login': 'Login',
      'noAccountRegister': "Don't have an account? Register here",
      'pleaseEnterNationalId': 'Please enter your university ID',
      'pleaseEnterPassword': 'Please enter password',
      'loginFailed': 'Login failed: {error}',
      'accountNotFound': 'Account, National ID, or Email not found.',
      'incorrectPassword': 'Incorrect password. Please check and try again.',

      // Register Screen
      'register': 'Register',
      'createAccount': 'Create Account',
      'joinCommunity': 'Join the community reporting system',
      'email': 'Email',
      'phoneOptional': 'Phone Number (Optional)',
      'passwordTooShort': 'Password too short',
      'pleaseEnterEmail': 'Please enter email',
      'registrationSuccess': 'Registration successful! Please login.',
      'registrationFailed': 'Registration failed: {error}',
      'syndicateIdBarId': 'Syndicate ID / Bar ID',
      'digitalSignatureUrl': 'Digital Signature URL (Optional)',
      'pleaseEnterSyndicateId': 'Please enter Syndicate ID',

      // Main Navigation / Citizen Dashboard
      'home': 'Home',
      'chatbot': 'University Assistant',
      'legalAdvisor': 'Legal AI Assistant',
      'askLegalQuestion': 'Ask Legal Assistant',
      'chatbotSub': 'Get legal guidance based on Egyptian Law books',
      'typeQuestionHint': 'Type your question or report inquiry here...',
      'clearChat': 'Clear Chat',
      'report': 'Report',
      'history': 'History',
      'profile': 'Profile',
      'dashboard': 'Dashboard',
      'welcomeBackUser': 'Welcome back,',
      'quickStats': 'Quick Stats',
      'active': 'Active',
      'resolved': 'Resolved',
      'total': 'Total',
      'quickActions': 'Quick Actions',
      'fileNewReport': 'File a New Report',
      'viewGuidelines': 'View Guidelines',
      'guidelinesSoon': 'Guidelines coming soon!',
      'refresh': 'Refresh',

      // Profile Screen
      'citizenAccount': 'Citizen Account',
      'accountSettings': 'Account Settings',
      'helpSupport': 'Help & Support',
      'logout': 'Logout',
      'settingsSoon': 'Settings coming soon!',
      'helpSoon': 'Help & Support coming soon!',
      'associatedLawyer': 'Associated Lawyer',
      'linkLawyerSub': 'Link your primary lawyer using their Syndicate ID',
      'linkPrimaryLawyer': 'Link Primary Lawyer',
      'enterSyndicateIdInstruction': "Enter your lawyer's Syndicate ID or Bar ID to establish the link:",
      'syndicateId': 'Syndicate ID',
      'cancel': 'Cancel',
      'link': 'Link',
      'lawyerLinkedSuccess': 'Lawyer linked successfully!',
      'failedLinkLawyer': 'Failed to link lawyer: {error}',

      // Report Form Screen
      'newReport': 'New Report',
      'submitIncident': 'Submit an Incident',
      'enterDetailsSub': 'Enter details below to report an issue to the MoI.',
      'title': 'Title',
      'category': 'Category',
      'description': 'Description',
      'pleaseEnterTitle': 'Please enter a title',
      'titleMinChars': 'Title must be at least 3 characters',
      'pleaseEnterDesc': 'Please enter a description',
      'descMinChars': 'Description must be at least 10 characters',
      'recordDescription': 'Record Description',
      'stopRecording': 'Stop Recording',
      'transcribing': 'Transcribing voice...',
      'voiceTranscribedSuccess': 'Voice transcribed successfully',
      'useCurrentLocation': 'Use Current Location',
      'pressToFetchLocation': 'Press button to fetch location',
      'manualLocation': 'Manual Location',
      'enterCityOrAddress': 'Enter city or address',
      'addMoreFiles': 'Add More Files',
      'submitReport': 'Submit Report',
      'reportSubmittedSuccess': 'Report submitted successfully!',
      'maxFilesAllowed': 'Maximum 5 files allowed',
      'fileTooLarge': 'File is too large. Max size: 10MB',
      'fetchLocationFirst': 'Please fetch current location first',
      'sendReportTo': 'Send Report To',
      'sendToOfficer': 'Officer (Directly)',
      'sendToOfficerDesc': 'Send directly to police officers for immediate handling',
      'sendToLawyer': 'Your Lawyer (For Review)',
      'sendToLawyerDesc': 'Send report to your linked lawyer for legal review first',
      'noLawyerLinkedWarning': 'No lawyer linked to your account. Please link a lawyer in your profile or choose to send directly to an officer.',

      // Report History Screen
      'myReports': 'My Reports',
      'errorLoadingReports': 'Error loading reports',
      'noReportsFound': 'No reports found.',

      // Officer Dashboard & Map
      'officerDashboard': 'Officer Dashboard',
      'greetingsOfficer': 'Greetings, Officer',
      'liveStatistics': 'Live Statistics',
      'submitted': 'Submitted',
      'execution': 'Execution',
      'nearbyReports': 'Nearby Reports',
      'noNearbyReports': 'No nearby reports found in your active service area.',
      'viewReportsMap': 'View Reports on Map',
      'incidentMap': 'Incident Map',
      'viewFullDetails': 'View Full Details',
      'locationServicesDisabled': 'Location services are disabled. Please enable them.',
      'locationPermissionDenied': 'Location permission is required',
      'locationPermissionPermanentlyDenied': 'Location permission is permanently denied. Please enable it in app settings.',
      'errorFetchingLocation': 'Error fetching location',
      'fetchingLocation': 'Fetching location...',
      'zone': 'Zone',
      'waitForLocation': 'Wait for location to be fetched...',

      // Officer Report Details Screen
      'reportDetailsTitle': 'Report Details',
      'reportNotFound': 'Report not found.',
      'location': 'Location',
      'locationUnknown': 'Location unknown',
      'couldNotOpenMaps': 'Could not open maps',
      'evidence': 'Evidence',
      'noEvidence': 'No evidence attached to this report.',
      'updateStatus': 'Update Status',
      'officerNotesHint': 'Write officer notes here...',
      'submitUpdate': 'Submit Update',
      'statusUpdatedSuccess': 'Status updated successfully!',
      'failedToLoadReport': 'Failed to load report',
      'updateFailed': 'Update failed',
      'attachment': 'Attachment',
      'of': 'of',
      'officerNotes': "Officer's Notes",
      'noOfficerNotesYet': 'No officer notes added yet.',
      'updated': 'Updated',

      // Lawyer / Advocate Portal
      'advocatePortal': 'MoI Advocate Portal',
      'incidents': 'Incidents',
      'myClients': 'My Clients',
      'viewQrCode': 'View QR Code',
      'myAdvocateQrCode': 'My Advocate QR Code',
      'shareQrInstruction': 'Share this QR code string or Syndicate ID with clients to link their accounts:',
      'close': 'Close',
      'noClientIncidents': 'No client incidents reported yet.',
      'urgentEscalation': 'URGENT ESCALATION',
      'noClientsLinked': 'No citizens are linked to your profile.',
      'anonymousEmail': 'Anonymous Email',
      'phone': 'Phone',
      'approveAndEndorse': 'Approve & Endorse',
      'returnToCitizen': 'Return to Citizen',
      'directEscalation': 'Direct Escalation',
      'legalDiscussionChat': 'Legal Discussion & Chat',
      'typeMessage': 'Type a message...',
      'send': 'Send',
      'legalFeedback': 'Legal Feedback / Requirements',
      'returnFeedbackInstruction': 'Please provide specific feedback on what the client needs to correct or add to this incident report:',
      'actionExecutedSuccess': 'Action "{action}" executed successfully!',
      'failedExecuteAction': 'Failed to execute action: {error}',
      'noMessagesYet': 'No messages yet. Start the legal discussion!',

      // Statuses
      'status_submitted': 'Submitted',
      'status_pendinglawyerreview': 'Pending Review',
      'status_returnedtocitizen': 'Returned to Citizen',
      'status_assigned': 'Assigned',
      'status_inprogress': 'In Progress',
      'status_resolved': 'Resolved',
      'status_rejected': 'Rejected',
          'universityId': 'University ID',
      'pleaseEnterUniversityId': 'Please enter your university ID',
      'cardRequired': 'University card image is required',
      'couldNotOpenGallery': 'Could not open the gallery, try again',
      'accountRejected': 'Your account was rejected. Contact student affairs.',
      'accountPendingTitle': 'Your account is awaiting approval',
      'anonymousReport': 'Anonymous report',
      'building': 'Building',
      'selectBuilding': 'Select building',
      'team': 'Team',
      'priority': 'Priority',
      'cat_security_safety': 'Security & safety',
      'cat_conduct_violations': 'Conduct violations',
      'cat_bullying_harassment': 'Bullying / harassment',
      'cat_maintenance_faults': 'Maintenance faults',
      'cat_cleanliness': 'Cleanliness',
      'cat_utilities': 'Electricity & water',
      'cat_halls_facilities': 'Halls & facilities',
      'cat_network_it': 'Network & IT',
      'cat_transport_waiting': 'Transport & waiting',
      'cat_medical_emergency': 'Medical emergency',
      'cat_admin_complaints': 'Administrative complaints',
    },
    'ar': {
      'appTitle': 'Ø§Ù„Ù…Ø¹Ù‡Ø¯ Ø§Ù„Ø¹Ø§Ù„ÙŠ Ø§Ù„ØªÙƒÙ†ÙˆÙ„ÙˆØ¬ÙŠ Ø¨Ø§Ù„Ø¹Ø§Ø´Ø± Ù…Ù† Ø±Ù…Ø¶Ø§Ù†',
      'language': 'Ø§Ù„Ø¹Ø±Ø¨ÙŠØ©',
      'toggleLanguage': 'ØªØºÙŠÙŠØ± Ø§Ù„Ù„ØºØ©',
      'arabic': 'Ø§Ù„Ø¹Ø±Ø¨ÙŠØ©',
      'english': 'English',

      // Roles
      'citizen': 'Ø·Ø§Ù„Ø¨',
      'officer': 'Ø§Ù„Ø£Ù…Ù†',
      'lawyer': 'Ù…Ø­Ø§Ù…ÙŠ',

      // Login Screen
      'welcomeBack': 'Ù…Ø±Ø­Ø¨Ø§Ù‹ Ø¨Ùƒ Ù…Ø¬Ø¯Ø¯Ø§Ù‹',
      'signInSub': 'Ø³Ø¬Ù‘Ù„ Ø¯Ø®ÙˆÙ„Ùƒ Ø¨Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
      'nationalId': 'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
      'password': 'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±',
      'login': 'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„',
      'noAccountRegister': 'Ù„ÙŠØ³ Ù„Ø¯ÙŠÙƒ Ø­Ø³Ø§Ø¨ØŸ Ø³Ø¬Ù„ Ù‡Ù†Ø§',
      'pleaseEnterNationalId': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
      'pleaseEnterPassword': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ±',
      'loginFailed': 'ÙØ´Ù„ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„: {error}',
      'accountNotFound': 'Ø§Ù„Ø­Ø³Ø§Ø¨ Ø£Ùˆ Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ ØºÙŠØ± Ù…Ø³Ø¬Ù„.',
      'incorrectPassword': 'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± ØºÙŠØ± ØµØ­ÙŠØ­Ø©. ÙŠØ±Ø¬Ù‰ Ø§Ù„ØªØ£ÙƒØ¯ ÙˆØ¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ù…Ø­Ø§ÙˆÙ„Ø©.',

      // Register Screen
      'register': 'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø³Ø§Ø¨',
      'createAccount': 'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø³Ø§Ø¨ Ø¬Ø¯ÙŠØ¯',
      'joinCommunity': 'Ø§Ù†Ø¶Ù… Ø¥Ù„Ù‰ Ù†Ø¸Ø§Ù… Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„Ù…Ø¬ØªÙ…Ø¹',
      'email': 'Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ',
      'phoneOptional': 'Ø±Ù‚Ù… Ø§Ù„Ù‡Ø§ØªÙ (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)',
      'passwordTooShort': 'ÙƒÙ„Ù…Ø© Ø§Ù„Ù…Ø±ÙˆØ± Ù‚ØµÙŠØ±Ø© Ø¬Ø¯Ø§Ù‹',
      'pleaseEnterEmail': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ',
      'registrationSuccess': 'ØªÙ… Ø§Ù„ØªØ³Ø¬ÙŠÙ„ Ø¨Ù†Ø¬Ø§Ø­! ÙŠØ±Ø¬Ù‰ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„.',
      'registrationFailed': 'ÙØ´Ù„ Ø§Ù„ØªØ³Ø¬ÙŠÙ„: {error}',
      'syndicateIdBarId': 'Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ù†Ù‚Ø§Ø¨Ø© Ø§Ù„Ù…Ø­Ø§Ù…ÙŠÙ†',
      'digitalSignatureUrl': 'Ø±Ø§Ø¨Ø· Ø§Ù„ØªÙˆÙ‚ÙŠØ¹ Ø§Ù„Ø±Ù‚Ù…ÙŠ (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)',
      'pleaseEnterSyndicateId': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ø§Ù„Ù†Ù‚Ø§Ø¨Ø©',

      // Main Navigation / Citizen Dashboard
      'home': 'Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠØ©',
      'chatbot': 'Ù…Ø³Ø§Ø¹Ø¯ Ø§Ù„Ù„Ø§Ø¦Ø­Ø©',
      'legalAdvisor': 'Ø§Ù„Ù…Ø³ØªØ´Ø§Ø± Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠ Ø§Ù„Ø°ÙƒÙŠ',
      'askLegalQuestion': 'Ø§Ø³ØªØ´Ø§Ø±Ø© Ù‚Ø§Ù†ÙˆÙ†ÙŠØ© Ø°ÙƒÙŠØ©',
      'chatbotSub': 'Ø§Ø³ØªÙØ³Ø± Ø¹Ù† Ø§Ù„Ø¹Ù‚ÙˆØ¨Ø§Øª ÙˆØ§Ù„Ø¥Ø¬Ø±Ø§Ø¡Ø§Øª ÙÙŠ Ø§Ù„Ù‚Ø§Ù†ÙˆÙ† Ø§Ù„Ù…ØµØ±ÙŠ',
      'typeQuestionHint': 'Ø§ÙƒØªØ¨ Ø³Ø¤Ø§Ù„Ùƒ Ø£Ùˆ Ø§Ø³ØªÙØ³Ø§Ø±Ùƒ Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠ Ù‡Ù†Ø§...',
      'clearChat': 'Ù…Ø³Ø­ Ø§Ù„Ù…Ø­Ø§Ø¯Ø«Ø©',
      'report': 'Ø¥Ø¨Ù„Ø§Øº',
      'history': 'Ø§Ù„Ø³Ø¬Ù„',
      'profile': 'Ø§Ù„Ù…Ù„Ù Ø§Ù„Ø´Ø®ØµÙŠ',
      'dashboard': 'Ù„ÙˆØ­Ø© Ø§Ù„ØªØ­ÙƒÙ…',
      'welcomeBackUser': 'Ù…Ø±Ø­Ø¨Ø§Ù‹ Ø¨ÙƒØŒ',
      'quickStats': 'Ø¥Ø­ØµØ§Ø¦ÙŠØ§Øª Ø³Ø±ÙŠØ¹Ø©',
      'active': 'Ù†Ø´Ø·',
      'resolved': 'ØªÙ… Ø§Ù„Ø­Ù„',
      'total': 'Ø§Ù„Ø¥Ø¬Ù…Ø§Ù„ÙŠ',
      'quickActions': 'Ø¥Ø¬Ø±Ø§Ø¡Ø§Øª Ø³Ø±ÙŠØ¹Ø©',
      'fileNewReport': 'ØªÙ‚Ø¯ÙŠÙ… Ø¨Ù„Ø§Øº Ø¬Ø¯ÙŠØ¯',
      'viewGuidelines': 'Ø¹Ø±Ø¶ Ø§Ù„Ø¥Ø±Ø´Ø§Ø¯Ø§Øª',
      'guidelinesSoon': 'Ø§Ù„Ø¥Ø±Ø´Ø§Ø¯Ø§Øª Ù‚Ø±ÙŠØ¨Ø§Ù‹!',
      'refresh': 'ØªØ­Ø¯ÙŠØ«',

      // Profile Screen
      'citizenAccount': 'Ø­Ø³Ø§Ø¨ Ù…ÙˆØ§Ø·Ù†',
      'accountSettings': 'Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª Ø§Ù„Ø­Ø³Ø§Ø¨',
      'helpSupport': 'Ø§Ù„Ø¯Ø¹Ù… ÙˆØ§Ù„Ù…Ø³Ø§Ø¹Ø¯Ø©',
      'logout': 'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬',
      'settingsSoon': 'Ø§Ù„Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª Ù‚Ø±ÙŠØ¨Ø§Ù‹!',
      'helpSoon': 'Ø§Ù„Ù…Ø³Ø§Ø¹Ø¯Ø© ÙˆØ§Ù„Ø¯Ø¹Ù… Ù‚Ø±ÙŠØ¨Ø§Ù‹!',
      'associatedLawyer': 'Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ Ø§Ù„Ù…Ø±ØªØ¨Ø·',
      'linkLawyerSub': 'Ø±Ø¨Ø· Ù…Ø­Ø§Ù…ÙŠÙƒ Ø§Ù„Ø®Ø§Øµ Ø¨Ø§Ø³ØªØ®Ø¯Ø§Ù… Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ø§Ù„Ù†Ù‚Ø§Ø¨Ø©',
      'linkPrimaryLawyer': 'Ø±Ø¨Ø· Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ Ø§Ù„Ø®Ø§Øµ',
      'enterSyndicateIdInstruction': 'Ø£Ø¯Ø®Ù„ Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ø§Ù„Ù†Ù‚Ø§Ø¨Ø© Ù„Ù„Ù…Ø­Ø§Ù…ÙŠ Ø§Ù„Ø®Ø§Øµ Ø¨Ùƒ Ù„Ø±Ø¨Ø· Ø§Ù„Ø­Ø³Ø§Ø¨:',
      'syndicateId': 'Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ø§Ù„Ù†Ù‚Ø§Ø¨Ø©',
      'cancel': 'Ø¥Ù„ØºØ§Ø¡',
      'link': 'Ø±Ø¨Ø·',
      'lawyerLinkedSuccess': 'ØªÙ… Ø±Ø¨Ø· Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ Ø¨Ù†Ø¬Ø§Ø­!',
      'failedLinkLawyer': 'ÙØ´Ù„ Ø±Ø¨Ø· Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ: {error}',

      // Report Form Screen
      'newReport': 'Ø¨Ù„Ø§Øº Ø¬Ø¯ÙŠØ¯',
      'submitIncident': 'ØªÙ‚Ø¯ÙŠÙ… Ø¨Ù„Ø§Øº',
      'enterDetailsSub': 'Ø£Ø¯Ø®Ù„ Ø§Ù„ØªÙØ§ØµÙŠÙ„ Ø£Ø¯Ù†Ø§Ù‡ Ù„Ù„Ø¥Ø¨Ù„Ø§Øº Ø¹Ù† Ù…Ø´ÙƒÙ„Ø© Ù„ÙˆØ²Ø§Ø±Ø© Ø§Ù„Ø¯Ø§Ø®Ù„ÙŠØ©.',
      'title': 'Ø§Ù„Ø¹Ù†ÙˆØ§Ù†',
      'category': 'Ø§Ù„ÙØ¦Ø©',
      'description': 'Ø§Ù„ÙˆØµÙ',
      'pleaseEnterTitle': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ Ø¹Ù†ÙˆØ§Ù† Ø§Ù„Ø¨Ù„Ø§Øº',
      'titleMinChars': 'ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø§Ù„Ø¹Ù†ÙˆØ§Ù† 3 Ø£Ø­Ø±Ù Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„',
      'pleaseEnterDesc': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ ÙˆØµÙ Ø§Ù„Ø¨Ù„Ø§Øº',
      'descMinChars': 'ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø§Ù„ÙˆØµÙ 10 Ø£Ø­Ø±Ù Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„',
      'recordDescription': 'ØªØ³Ø¬ÙŠÙ„ Ø§Ù„ÙˆØµÙ ØµÙˆØªØ§Ù‹',
      'stopRecording': 'Ø¥ÙŠÙ‚Ø§Ù Ø§Ù„ØªØ³Ø¬ÙŠÙ„',
      'transcribing': 'Ø¬Ø§Ø±ÙŠ ØªØ­ÙˆÙŠÙ„ Ø§Ù„ØµÙˆØª Ø¥Ù„Ù‰ Ù†Øµ...',
      'voiceTranscribedSuccess': 'ØªÙ… ØªØ­ÙˆÙŠÙ„ Ø§Ù„ØµÙˆØª Ø¥Ù„Ù‰ Ù†Øµ Ø¨Ù†Ø¬Ø§Ø­',
      'useCurrentLocation': 'Ø§Ø³ØªØ®Ø¯Ø§Ù… Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ø§Ù„Ø­Ø§Ù„ÙŠ',
      'pressToFetchLocation': 'Ø§Ø¶ØºØ· Ø¹Ù„Ù‰ Ø§Ù„Ø²Ø± Ù„Ø¬Ù„Ø¨ Ø§Ù„Ù…ÙˆÙ‚Ø¹',
      'manualLocation': 'Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ø§Ù„ÙŠØ¯ÙˆÙŠ',
      'enterCityOrAddress': 'Ø£Ø¯Ø®Ù„ Ø§Ù„Ù…Ø¯ÙŠÙ†Ø© Ø£Ùˆ Ø§Ù„Ø¹Ù†ÙˆØ§Ù†',
      'addMoreFiles': 'Ø¥Ø¶Ø§ÙØ© Ø§Ù„Ù…Ø²ÙŠØ¯ Ù…Ù† Ø§Ù„Ù…Ù„ÙØ§Øª',
      'submitReport': 'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ù„Ø§Øº',
      'reportSubmittedSuccess': 'ØªÙ… Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ù„Ø§Øº Ø¨Ù†Ø¬Ø§Ø­!',
      'maxFilesAllowed': 'Ø§Ù„Ø­Ø¯ Ø§Ù„Ø£Ù‚ØµÙ‰ 5 Ù…Ù„ÙØ§Øª ÙÙ‚Ø·',
      'fileTooLarge': 'Ø§Ù„Ù…Ù„Ù ÙƒØ¨ÙŠØ± Ø¬Ø¯Ø§Ù‹. Ø§Ù„Ø­Ø¯ Ø§Ù„Ø£Ù‚ØµÙ‰: 10 Ù…ÙŠØ¬Ø§Ø¨Ø§ÙŠØª',
      'fetchLocationFirst': 'ÙŠØ±Ø¬Ù‰ Ø¬Ù„Ø¨ Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ø§Ù„Ø­Ø§Ù„ÙŠ Ø£ÙˆÙ„Ø§Ù‹',
      'sendReportTo': 'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ù„Ø§Øº Ø¥Ù„Ù‰',
      'sendToOfficer': 'Ø§Ù„Ø¸Ø§Ø¨Ø· (Ù…Ø¨Ø§Ø´Ø±Ø©)',
      'sendToOfficerDesc': 'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ù„Ø§Øº Ù…Ø¨Ø§Ø´Ø±Ø© Ù„Ø¶Ø¨Ø§Ø· Ø§Ù„Ø´Ø±Ø·Ø© Ù„Ø§ØªØ®Ø§Ø° Ø§Ù„Ø¥Ø¬Ø±Ø§Ø¡Ø§Øª',
      'sendToLawyer': 'Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ Ø§Ù„Ø®Ø§Øµ Ø¨Ùƒ (Ù„Ù„Ù…Ø±Ø§Ø¬Ø¹Ø©)',
      'sendToLawyerDesc': 'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„Ø¨Ù„Ø§Øº Ù„Ù„Ù…Ø­Ø§Ù…ÙŠ Ø§Ù„Ù…Ø±ØªØ¨Ø· Ø¨Ø­Ø³Ø§Ø¨Ùƒ Ù„Ù…Ø±Ø§Ø¬Ø¹ØªÙ‡ Ø£ÙˆÙ„Ø§Ù‹',
      'noLawyerLinkedWarning': 'Ù„Ù… ØªÙ‚Ù… Ø¨Ø±Ø¨Ø· Ø­Ø³Ø§Ø¨Ùƒ Ø¨Ù…Ø­Ø§Ù…Ù Ø­ØªÙ‰ Ø§Ù„Ø¢Ù†. ÙŠØ±Ø¬Ù‰ Ø±Ø¨Ø· Ù…Ø­Ø§Ù…Ù Ù…Ù† Ù…Ù„ÙÙƒ Ø§Ù„Ø´Ø®ØµÙŠ Ø£Ùˆ Ø§Ø®ØªÙŠØ§Ø± Ø§Ù„Ø¥Ø±Ø³Ø§Ù„ Ù„Ù„Ø¸Ø§Ø¨Ø· Ù…Ø¨Ø§Ø´Ø±Ø©.',

      // Report History Screen
      'myReports': 'Ø¨Ù„Ø§ØºØ§ØªÙŠ',
      'errorLoadingReports': 'Ø®Ø·Ø£ ÙÙŠ ØªØ­Ù…ÙŠÙ„ Ø§Ù„Ø¨Ù„Ø§ØºØ§Øª',
      'noReportsFound': 'Ù„Ù… ÙŠØªÙ… Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„Ù‰ Ø¨Ù„Ø§ØºØ§Øª.',

      // Officer Dashboard & Map
      'officerDashboard': 'Ù„ÙˆØ­Ø© ØªØ­ÙƒÙ… Ø§Ù„Ø¶Ø§Ø¨Ø·',
      'greetingsOfficer': 'ØªØ­ÙŠØ§ØªÙ†Ø§ØŒ Ø³ÙŠØ§Ø¯Ø© Ø§Ù„Ø¶Ø§Ø¨Ø·',
      'liveStatistics': 'Ø§Ù„Ø¥Ø­ØµØ§Ø¦ÙŠØ§Øª Ø§Ù„Ù…Ø¨Ø§Ø´Ø±Ø©',
      'submitted': 'ØªÙ… Ø§Ù„ØªÙ‚Ø¯ÙŠÙ…',
      'execution': 'Ù‚ÙŠØ¯ Ø§Ù„ØªÙ†ÙÙŠØ°',
      'nearbyReports': 'Ø§Ù„Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„Ù‚Ø±ÙŠØ¨Ø©',
      'noNearbyReports': 'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø¨Ù„Ø§ØºØ§Øª Ù‚Ø±ÙŠØ¨Ø© ÙÙŠ Ù…Ù†Ø·Ù‚Ø© Ø®Ø¯Ù…ØªÙƒ Ø§Ù„Ù†Ø´Ø·Ø©.',
      'viewReportsMap': 'Ø¹Ø±Ø¶ Ø§Ù„Ø¨Ù„Ø§ØºØ§Øª Ø¹Ù„Ù‰ Ø§Ù„Ø®Ø±ÙŠØ·Ø©',
      'incidentMap': 'Ø®Ø±ÙŠØ·Ø© Ø§Ù„Ø­ÙˆØ§Ø¯Ø«',
      'viewFullDetails': 'Ø¹Ø±Ø¶ Ø§Ù„ØªÙØ§ØµÙŠÙ„ Ø§Ù„ÙƒØ§Ù…Ù„Ø©',
      'locationServicesDisabled': 'Ø®Ø¯Ù…Ø§Øª Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ù…Ø¹Ø·Ù„Ø©. ÙŠØ±Ø¬Ù‰ ØªÙØ¹ÙŠÙ„Ù‡Ø§.',
      'locationPermissionDenied': 'Ø¥Ø°Ù† Ø§Ù„ÙˆØµÙˆÙ„ Ù„Ù„Ù…ÙˆÙ‚Ø¹ Ù…Ø·Ù„ÙˆØ¨',
      'locationPermissionPermanentlyDenied': 'Ø¥Ø°Ù† Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ù…Ø¹Ø·Ù„ Ø¨Ø´ÙƒÙ„ Ø¯Ø§Ø¦Ù…. ÙŠØ±Ø¬Ù‰ ØªÙØ¹ÙŠÙ„Ù‡ Ù…Ù† Ø¥Ø¹Ø¯Ø§Ø¯Ø§Øª Ø§Ù„ØªØ·Ø¨ÙŠÙ‚.',
      'errorFetchingLocation': 'Ø®Ø·Ø£ ÙÙŠ Ø¬Ù„Ø¨ Ø§Ù„Ù…ÙˆÙ‚Ø¹',
      'fetchingLocation': 'Ø¬Ø§Ø±ÙŠ Ø¬Ù„Ø¨ Ø§Ù„Ù…ÙˆÙ‚Ø¹...',
      'zone': 'Ø§Ù„Ù…Ù†Ø·Ù‚Ø©',
      'waitForLocation': 'Ø§Ù†ØªØ¸Ø± Ù„Ø­ÙŠÙ† Ø¬Ù„Ø¨ Ø§Ù„Ù…ÙˆÙ‚Ø¹...',

      // Officer Report Details Screen
      'reportDetailsTitle': 'ØªÙØ§ØµÙŠÙ„ Ø§Ù„Ø¨Ù„Ø§Øº',
      'reportNotFound': 'Ù„Ù… ÙŠØªÙ… Ø§Ù„Ø¹Ø«ÙˆØ± Ø¹Ù„Ù‰ Ø§Ù„Ø¨Ù„Ø§Øº.',
      'location': 'Ø§Ù„Ù…ÙˆÙ‚Ø¹',
      'locationUnknown': 'Ø§Ù„Ù…ÙˆÙ‚Ø¹ ØºÙŠØ± Ù…Ø¹Ø±ÙˆÙ',
      'couldNotOpenMaps': 'ØªØ¹Ø°Ø± ÙØªØ­ Ø§Ù„Ø®Ø±Ø§Ø¦Ø·',
      'evidence': 'Ø§Ù„Ø£Ø¯Ù„Ø© ÙˆØ§Ù„Ù…Ø±ÙÙ‚Ø§Øª',
      'noEvidence': 'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø£Ø¯Ù„Ø© Ù…Ø±ÙÙ‚Ø© Ø¨Ù‡Ø°Ø§ Ø§Ù„Ø¨Ù„Ø§Øº.',
      'updateStatus': 'ØªØ­Ø¯ÙŠØ« Ø§Ù„Ø­Ø§Ù„Ø©',
      'officerNotesHint': 'Ø§ÙƒØªØ¨ Ù…Ù„Ø§Ø­Ø¸Ø§Øª Ø§Ù„Ø¶Ø§Ø¨Ø· Ù‡Ù†Ø§...',
      'submitUpdate': 'Ø¥Ø±Ø³Ø§Ù„ Ø§Ù„ØªØ­Ø¯ÙŠØ«',
      'statusUpdatedSuccess': 'ØªÙ… ØªØ­Ø¯ÙŠØ« Ø§Ù„Ø­Ø§Ù„Ø© Ø¨Ù†Ø¬Ø§Ø­!',
      'failedToLoadReport': 'ÙØ´Ù„ ÙÙŠ ØªØ­Ù…ÙŠÙ„ Ø§Ù„Ø¨Ù„Ø§Øº',
      'updateFailed': 'ÙØ´Ù„ Ø§Ù„ØªØ­Ø¯ÙŠØ«',
      'attachment': 'Ù…Ø±ÙÙ‚',
      'of': 'Ù…Ù†',
      'officerNotes': 'Ù…Ù„Ø§Ø­Ø¸Ø§Øª Ø§Ù„Ø¶Ø§Ø¨Ø·',
      'noOfficerNotesYet': 'Ù„Ù… ÙŠÙ‚Ù… Ø§Ù„Ø¶Ø§Ø¨Ø· Ø¨Ø¥Ø¶Ø§ÙØ© Ù…Ù„Ø§Ø­Ø¸Ø§Øª Ø¨Ø¹Ø¯.',
      'updated': 'ØªÙ… Ø§Ù„ØªØ­Ø¯ÙŠØ«',

      // Lawyer / Advocate Portal
      'advocatePortal': 'Ø¨ÙˆØ§Ø¨Ø© Ø§Ù„Ù…Ø­Ø§Ù…ÙŠÙ† - ÙˆØ²Ø§Ø±Ø© Ø§Ù„Ø¯Ø§Ø®Ù„ÙŠØ©',
      'incidents': 'Ø§Ù„Ø¨Ù„Ø§ØºØ§Øª ÙˆØ§Ù„Ù‚Ø¶Ø§ÙŠØ§',
      'myClients': 'Ø§Ù„Ù…ÙˆÙƒÙ„ÙŠÙ†',
      'viewQrCode': 'Ø¹Ø±Ø¶ Ø±Ù…Ø² QR',
      'myAdvocateQrCode': 'Ø±Ù…Ø² QR Ù„Ù„Ù…Ø­Ø§Ù…ÙŠ',
      'shareQrInstruction': 'Ø´Ø§Ø±Ùƒ Ø±Ù…Ø² QR Ø£Ùˆ Ø±Ù‚Ù… Ø§Ù„Ù‚ÙŠØ¯ Ø¨Ø§Ù„Ù†Ù‚Ø§Ø¨Ø© Ù…Ø¹ Ø§Ù„Ù…ÙˆÙƒÙ„ÙŠÙ† Ù„Ø±Ø¨Ø· Ø­Ø³Ø§Ø¨Ø§ØªÙ‡Ù…:',
      'close': 'Ø¥ØºÙ„Ø§Ù‚',
      'noClientIncidents': 'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø¨Ù„Ø§ØºØ§Øª Ù„Ù„Ù…ÙˆÙƒÙ„ÙŠÙ† Ø­Ø§Ù„ÙŠØ§Ù‹.',
      'urgentEscalation': 'ØªØµØ¹ÙŠØ¯ Ø¹Ø§Ø¬Ù„',
      'noClientsLinked': 'Ù„Ø§ ÙŠÙˆØ¬Ø¯ Ù…ÙˆØ§Ø·Ù†ÙˆÙ† Ù…Ø±ØªØ¨Ø·ÙˆÙ† Ø¨Ø­Ø³Ø§Ø¨Ùƒ Ø­Ø§Ù„ÙŠØ§Ù‹.',
      'anonymousEmail': 'Ø¨Ø±ÙŠØ¯ Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ',
      'phone': 'Ø§Ù„Ù‡Ø§ØªÙ',
      'approveAndEndorse': 'Ø§Ù„Ù…ÙˆØ§ÙÙ‚Ø© ÙˆØ§Ù„Ø¥Ø¹ØªÙ…Ø§Ø¯',
      'returnToCitizen': 'Ø¥Ø¹Ø§Ø¯Ø© Ù„Ù„Ù…ÙˆØ§Ø·Ù† Ù„ØªØ¹Ø¯ÙŠÙ„ Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª',
      'directEscalation': 'ØªØµØ¹ÙŠØ¯ Ù…Ø¨Ø§Ø´Ø±',
      'legalDiscussionChat': 'Ø§Ù„Ù…Ù†Ø§Ù‚Ø´Ø§Øª ÙˆØ§Ù„Ø§Ø³ØªØ´Ø§Ø±Ø§Øª Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠØ©',
      'typeMessage': 'Ø§ÙƒØªØ¨ Ø±Ø³Ø§Ù„Ø©...',
      'send': 'Ø¥Ø±Ø³Ø§Ù„',
      'legalFeedback': 'Ø§Ù„Ù…Ù„Ø§Ø­Ø¸Ø§Øª ÙˆØ§Ù„Ù…ØªØ·Ù„Ø¨Ø§Øª Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠØ©',
      'returnFeedbackInstruction': 'ÙŠØ±Ø¬Ù‰ ØªØ²ÙˆÙŠØ¯ Ø§Ù„Ù…ÙˆØ§Ø·Ù† Ø¨Ù…ØªØ·Ù„Ø¨Ø§Øª Ø£Ùˆ ØªØ¹Ø¯ÙŠÙ„Ø§Øª Ø§Ù„Ù…Ù„Ø§Ø­Ø¸Ø§Øª Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠØ© Ù„Ù„Ø¨Ù„Ø§Øº:',
      'actionExecutedSuccess': 'ØªÙ… ØªÙ†ÙÙŠØ° Ø§Ù„Ø¥Ø¬Ø±Ø§Ø¡ "{action}" Ø¨Ù†Ø¬Ø§Ø­!',
      'failedExecuteAction': 'ÙØ´Ù„ ØªÙ†ÙÙŠØ° Ø§Ù„Ø¥Ø¬Ø±Ø§Ø¡: {error}',
      'noMessagesYet': 'Ù„Ø§ ØªÙˆØ¬Ø¯ Ø±Ø³Ø§Ø¦Ù„ Ø¨Ø¹Ø¯. Ø§Ø¨Ø¯Ø£ Ø§Ù„Ù…Ù†Ø§Ù‚Ø´Ø© Ø§Ù„Ù‚Ø§Ù†ÙˆÙ†ÙŠØ©!',

      // Statuses
      'status_submitted': 'ØªÙ… Ø§Ù„ØªÙ‚Ø¯ÙŠÙ…',
      'status_pendinglawyerreview': 'Ù‚ÙŠØ¯ Ù…Ø±Ø§Ø¬Ø¹Ø© Ø§Ù„Ù…Ø­Ø§Ù…ÙŠ',
      'status_returnedtocitizen': 'ØªÙ… Ø§Ù„Ø¥Ø¹Ø§Ø¯Ø© Ù„Ù„Ù…ÙˆØ§Ø·Ù†',
      'status_assigned': 'Ù…ÙØ³Ù†Ø¯',
      'status_inprogress': 'Ù‚ÙŠØ¯ Ø§Ù„ØªÙ†ÙÙŠØ°',
      'status_resolved': 'ØªÙ… Ø§Ù„Ø­Ù„',
      'status_rejected': 'Ù…Ø±ÙÙˆØ¶',
          'universityId': 'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
      'pleaseEnterUniversityId': 'Ø§Ù„Ø±Ø¬Ø§Ø¡ Ø¥Ø¯Ø®Ø§Ù„ Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
      'cardRequired': 'ØµÙˆØ±Ø© ÙƒØ§Ø±Ù†ÙŠÙ‡ Ø§Ù„Ø¬Ø§Ù…Ø¹Ø© Ù…Ø·Ù„ÙˆØ¨Ø©',
      'couldNotOpenGallery': 'ØªØ¹Ø°Ø± ÙØªØ­ Ù…Ø¹Ø±Ø¶ Ø§Ù„ØµÙˆØ±ØŒ Ø¬Ø±Ù‘Ø¨ ØªØ§Ù†ÙŠ',
      'accountRejected': 'ØªÙ… Ø±ÙØ¶ Ø­Ø³Ø§Ø¨Ùƒ. ØªÙˆØ§ØµÙ„ Ù…Ø¹ Ø´Ø¤ÙˆÙ† Ø§Ù„Ø·Ù„Ø§Ø¨.',
      'accountPendingTitle': 'Ø­Ø³Ø§Ø¨Ùƒ ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ù…ÙˆØ§ÙÙ‚Ø© Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©',
      'anonymousReport': 'Ø¨Ù„Ø§Øº Ù…Ø¬Ù‡ÙˆÙ„',
      'building': 'Ø§Ù„Ù…Ø¨Ù†Ù‰',
      'selectBuilding': 'Ø§Ø®ØªØ± Ø§Ù„Ù…Ø¨Ù†Ù‰',
      'team': 'Ø§Ù„ÙØ±ÙŠÙ‚',
      'priority': 'Ø§Ù„Ø£ÙˆÙ„ÙˆÙŠØ©',
      'cat_security_safety': 'Ø£Ù…Ù† ÙˆØ³Ù„Ø§Ù…Ø©',
      'cat_conduct_violations': 'Ø³Ù„ÙˆÙƒ ÙˆÙ…Ø®Ø§Ù„ÙØ§Øª',
      'cat_bullying_harassment': 'ØªÙ†Ù…Ù‘Ø± Ø£Ùˆ ØªØ­Ø±Ù‘Ø´',
      'cat_maintenance_faults': 'ØµÙŠØ§Ù†Ø© ÙˆØ£Ø¹Ø·Ø§Ù„',
      'cat_cleanliness': 'Ù†Ø¸Ø§ÙØ©',
      'cat_utilities': 'ÙƒÙ‡Ø±Ø¨Ø§Ø¡ ÙˆÙ…ÙŠØ§Ù‡',
      'cat_halls_facilities': 'Ù‚Ø§Ø¹Ø§Øª ÙˆÙ…Ø±Ø§ÙÙ‚',
      'cat_network_it': 'Ø´Ø¨ÙƒØ© ÙˆØªÙƒÙ†ÙˆÙ„ÙˆØ¬ÙŠØ§',
      'cat_transport_waiting': 'Ù…ÙˆØ§ØµÙ„Ø§Øª ÙˆØ§Ù†ØªØ¸Ø§Ø±',
      'cat_medical_emergency': 'Ø·Ø¨ÙŠ ÙˆØ¥Ø³Ø¹Ø§Ù',
      'cat_admin_complaints': 'Ø´ÙƒØ§ÙˆÙ‰ Ø¥Ø¯Ø§Ø±ÙŠØ©',
    },
  };

  String translate(String key, {Map<String, String>? params}) {
    String value = _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
    if (params != null) {
      params.forEach((paramKey, paramValue) {
        value = value.replaceAll('{$paramKey}', paramValue);
      });
    }
    return value;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}