class EndPoints {
  // Only the live HTTPS host is allowed. Legacy HTTP/other hosts were removed
  // so they cannot be accidentally reactivated (F-04).
  static const baseUrl = "https://by3li.axeviadigital.com/api/";

  /// GET: certificate pin manifest used for remote anchor rotation.
  /// Contract: docs/certificate_pinning.md
  static const certificatePins = "security/pins";

  /// GET: latest app version + store links (startup check).
  static const appVersion = "app-version";
  static const viewAllCategories = "viewAllCategories";
  static const register = "register";
  static const home = "home";
  static const bestAllView = "bestAllView";
  static const login = "login";
  static const getProfileData = "getProfileData";
  static const logout = "logout";
  static const verifyCode = "verifyCode";
  static const getCities = "getCities";
  static const addLocation = "addLocation";

  /// Favourites: GET = all, POST = add, DELETE = remove.
  static const favourites = "favourites";
  static const searchProducts = "searchProducts";
  static const deleteAccount = "deleteAccount";
  static const productDetials = "productDetials";
  static const rateProduct = "rateProduct";

  /// Pause / resume the seller's own ad.
  static const pauseAd = "pauseAd";
  static const resumeAd = "resumeAd";

  /// POST: republishes an expired ad.
  static const republishAd = "republishAd";

  /// GET `?ad_id=`: tips shown before republishing or resuming an ad.
  static const adRepublishAdvice = "adRepublishAdvice";
  static const compareProducts = "compareProducts";
  static const addCompare = "addCompare";
  static const makePurchase = "makePurchase";
  static const purchaseInstructions = "purchaseInstructions";
  static const myAds = "getAllAds";
  static const deleteAds = "deleteAds";
  static const addNewAds = "addNewAds";
  static const editAd = "editAds";
  static const getSubCategories = "getSubCategories";
  static const productBySubCategory = "productBySubCategory";
  static const sellerProduct = "sellerDetails";

  /// Notifications: GET list, PATCH read, DELETE remove.
  static const notifications = "notifications";
  static const notificationsReadAll = "notifications/read-all";
  static String notificationRead(String id) => "notifications/$id/read";
  static String notificationById(String id) => "notifications/$id";
  static const complaintsTypes = "complaintsTypes";
  static const addComplaint = "addComplaint";
  static const reportReasons = "reportReasons";
  static const reportAd = "reportAd";
  static const resendCode = "resendCode";
  static const updateProfile = "updateProfile";
  static const resetPassword = "resetPassword";
  static const changePassword = "changePassword";

  /// Rotates the logged-in user's FCM token. Accepts `{ "device_token": "..." }`.
  static const String updateFirebaseToken = "updateFirebaseToken";

  /// Account settings / privacy: GET = read, PATCH = update.
  static const settings = "settings";

  /// Static legal pages: GET = HTML content (about / terms / privacy).
  static const about = "about";
  static const terms = "terms";
  static const privacy = "privacy";

  /// "ناقصني": free requests for things customers could not find.
  static const wanted = "wanted";
  static const wantedDetails = "wantedDetails";
  static const addWanted = "addWanted";
  static const getMyWanted = "getMyWanted";
  static const deleteWanted = "deleteWanted";

  /// GET: signed url of the assistant page, opened in a WebView.
  static const chatbot = "chatbot";

  static const getBanners = "getBanners";
  static const products = "products";
  static const subscriptionPackages = "subscriptionPackages";
  static const subscriptions = "subscriptions";
  static const subscriptionsCheckout = "subscriptions/checkout";
  static const paymentMethods = "payment-methods";
  static const subscriptionsCurrent = "subscriptions/current";
  static const adPublishingSettings = "ad-publishing-settings";
  static const walletTopUp = "wallet/top-up";
  static const walletHistory = "wallet/history";

  /// Seller statistics: `?month=YYYY-MM`, `?date=YYYY-MM-DD`, `?page=`.
  static const statistics = "statistics";

  /// Marketplace chat: buyer <-> seller conversations.
  /// GET = list, POST = create, DELETE = hide from the current user only.
  static const conversations = "conversations";
  static const conversationsUnreadCount = "conversations/unread-count";
  static String conversationById(int id) => "conversations/$id";
  static String conversationMessages(int id) => "conversations/$id/messages";
  static String conversationRead(int id) => "conversations/$id/read";
  static String conversationMessage(int conversationId, int messageId) =>
      "conversations/$conversationId/messages/$messageId";

  /// Support chat: customer <-> platform support.
  /// One conversation per user; reopened automatically on the next customer
  /// message if support closed it. Image streaming requires the bearer token.
  static const supportConversation = "support/conversation";
  static const supportUnreadCount = "support/unread-count";
  static const supportMessages = "support/messages";
  static const supportRead = "support/read";
  static String supportMessageImage(int id) => "support/messages/$id/image";
}
