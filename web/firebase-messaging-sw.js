importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyBs4PFewGBS-KG8vkEmNv5iQB1xjxVGWLA",
  authDomain: "wired-sign-473105-c4.firebaseapp.com",
  projectId: "wired-sign-473105-c4",
  storageBucket: "wired-sign-473105-c4.appspot.com",
  messagingSenderId: "480172290874",
  appId: "1:480172290874:web:5c3efbdede96f4cede1603",
});

const messaging = firebase.messaging();
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png'
  };
  return self.registration.showNotification(notificationTitle,
    notificationOptions);
});
