// Firebase Cloud Messaging service worker for the web build.
// Copied into build/web automatically by `flutter build web`.
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts(
  'https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyCRoGKAslkm3nAPsYhstr138C5OvT8VcrU',
  appId: '1:477126136938:web:1be51589f246de9ac3a613',
  messagingSenderId: '477126136938',
  projectId: 'foundly-mobile',
  authDomain: 'foundly-mobile.firebaseapp.com',
});

// Notification payloads are displayed by the SDK automatically. Keeping the
// instance alive is enough for web push handling.
firebase.messaging();
