// Give the service worker access to Firebase SDK.
// The Firebase SDK is not available in the service worker directly,
// so you need to import it from a CDN.
// This example uses Firebase v9 modular SDK.
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js');

// Initialize the Firebase app in the service worker by passing in
// your app's Firebase config object.
// IMPORTANT: Replace these with your actual Firebase project configuration values.
// These values are found in your `lib/firebase_options.dart` file under `DefaultFirebaseOptions.web`.
const firebaseConfig = {
  apiKey: "YOUR_WEB_API_KEY", // Replace with your actual API Key
  authDomain: "YOUR_WEB_AUTH_DOMAIN", // Replace with your actual Auth Domain
  projectId: "YOUR_WEB_PROJECT_ID", // Replace with your actual Project ID
  storageBucket: "YOUR_WEB_STORAGE_BUCKET", // Replace with your actual Storage Bucket
  messagingSenderId: "YOUR_WEB_MESSAGING_SENDER_ID", // Replace with your actual Messaging Sender ID
  appId: "YOUR_WEB_APP_ID", // Replace with your actual App ID
  measurementId: "YOUR_WEB_MEASUREMENT_ID" // Optional: Replace with your actual Measurement ID if you have it
};

// Initialize Firebase if it hasn't been initialized already
if (!firebase.apps.length) {
  firebase.initializeApp(firebaseConfig);
}

// Retrieve Firebase Messaging object.
const messaging = firebase.messaging();

// Handle background messages.
// This is where you can perform actions when a notification is received
// while the app is in the background or terminated.
messaging.onBackgroundMessage(async (payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);

  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png' // Optional: path to your notification icon (e.g., in your web folder)
  };

  // Display the notification
  self.registration.showNotification(notificationTitle, notificationOptions);
});

// Optional: Add event listener for notification clicks
self.addEventListener('notificationclick', (event) => {
  console.log('[firebase-messaging-sw.js] Notification click received.');
  event.notification.close(); // Close the notification

  // Open the app or a specific URL when notification is clicked
  // You can pass a URL in the notification's data payload
  event.waitUntil(
    clients.openWindow(event.notification.data.url || '/')
  );
});
