// The Firebase functions the page uses, in one place (pinned version).
export { initializeApp } from 'https://www.gstatic.com/firebasejs/13.5.1/firebase-app.js';
export {
  initializeAppCheck,
  ReCaptchaEnterpriseProvider,
} from 'https://www.gstatic.com/firebasejs/13.5.1/firebase-app-check.js';
export {
  initializeAuth,
  inMemoryPersistence,
  browserPopupRedirectResolver,
  signInWithEmailAndPassword,
  GoogleAuthProvider,
  signInWithPopup,
  getAdditionalUserInfo,
  sendPasswordResetEmail,
  deleteUser,
} from 'https://www.gstatic.com/firebasejs/13.5.1/firebase-auth.js';
export {
  getFirestore,
  collection,
  getDocsFromServer,
  writeBatch,
} from 'https://www.gstatic.com/firebasejs/13.5.1/firebase-firestore.js';
export {
  getStorage,
  ref as storageRef,
  listAll,
  deleteObject,
} from 'https://www.gstatic.com/firebasejs/13.5.1/firebase-storage.js';
