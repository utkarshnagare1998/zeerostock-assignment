importScripts("https://www.gstatic.com/firebasejs/9.6.11/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.6.11/firebase-messaging-compat.js");

firebase.initializeApp({
      apiKey: "AIzaSyB2PiXqKygv9deQ0dbYDp-z5O_gxqbt0uo",
      authDomain: "school-book-app-cbe4c.firebaseapp.com",
      projectId: "school-book-app-cbe4c",
      storageBucket: "school-book-app-cbe4c.firebasestorage.app",
      messagingSenderId: "618468275065",
      appId: "1:618468275065:web:b093265902d6e57b28f5a8",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('📨 Received background message', payload);

  self.registration.showNotification(
    payload.notification?.title ?? payload.data.title,
    {
      body: payload.notification?.body ?? payload.data.body,
      icon: '/icons/Icon-192.png'
    }
  );
});
