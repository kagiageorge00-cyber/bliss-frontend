importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDGpLtlwILDZjux5i_dvrCNEfTK2B82sic',
  authDomain: 'blisssoftware-a8a73.firebaseapp.com',
  projectId: 'blisssoftware-a8a73',
  storageBucket: 'blisssoftware-a8a73.firebasestorage.app',
  messagingSenderId: '420198943088',
  appId: '1:420198943088:web:1c4fe0715ae469226167b5',
});

const messaging = firebase.messaging();
messaging.onBackgroundMessage((payload) => {
  console.info('[FCM][Bliss Connect] Background message received.', {
    hasNotification: Boolean(payload.notification),
    dataKeys: Object.keys(payload.data || {}),
  });
  const notification = payload.notification || {};
  const data = payload.data || {};
  self.registration.showNotification(
    notification.title || data.title || 'Bliss Connect',
    {
      body: notification.body || data.body || data.message || 'You have a new update.',
      icon: '/icons/bliss-connect-192.png',
      data,
    }
  );
});
