importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: "AIzaSyAoRxCsZagiAeRooRTEIa_-lVu9YttAEPE",
    authDomain: "fir-test-9c9ee.firebaseapp.com",
    projectId: "fir-test-9c9ee",
    storageBucket: "fir-test-9c9ee.firebasestorage.app",
    messagingSenderId: "164531003367",
    appId: "1:164531003367:android:6baf8bf3f69354af23a742",
});

const messaging = firebase.messaging();