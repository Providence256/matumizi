// Deletes a Matumizi account from the web, like the app does
// (AccountDeletion): sign in (e-mail and password, or Google), erase every document under users/<uid>/ and
// the receipt photos, then delete the Firebase account. If erasing fails,
// the account stays and the user can try again: nothing is half-deleted
// for good.
import {
  initializeApp,
  initializeAppCheck,
  ReCaptchaEnterpriseProvider,
  initializeAuth,
  inMemoryPersistence,
  browserPopupRedirectResolver,
  signInWithEmailAndPassword,
  GoogleAuthProvider,
  signInWithPopup,
  getAdditionalUserInfo,
  sendPasswordResetEmail,
  deleteUser,
  getFirestore,
  collection,
  getDocsFromServer,
  writeBatch,
  getStorage,
  storageRef,
  listAll,
  deleteObject,
} from './sdk.js';
import { USER_COLLECTIONS } from './collections.js';
import { TEXTS } from './texts.js';
import { el, badge, show, showMessage, pageLanguage } from '/assets/ui.js';

// Public client settings of the Firebase project (also in the app).
const FIREBASE = {
  apiKey: 'AIzaSyDQsSMCobYzED6mPeXM2xX-JrUAREktdtA',
  authDomain: 'expense-tracker-96bbb.firebaseapp.com',
  projectId: 'expense-tracker-96bbb',
  storageBucket: 'expense-tracker-96bbb.firebasestorage.app',
  // The page's entry in Firebase (« matumizi (web) »), for App Check.
  appId: '1:567896834896:web:2ddceb1cc179184a5ae255',
};

// reCAPTCHA Enterprise key of this page (public, works on the site's two
// domains only). App Check proves the requests come from this page: once
// it is enforced on Firestore and Storage, others are refused. Elsewhere
// (localhost) there is no token, which is fine while it isn't enforced.
const RECAPTCHA_SITE_KEY = '6Lf7FlEuAAAAAOdbCIueWhoj7WV-qCQBaPfBPHzb';

const language = pageLanguage(TEXTS);
const t = TEXTS[language];

const app = initializeApp(FIREBASE);
// First: Auth, Firestore and Storage then send its token with each request.
initializeAppCheck(app, {
  provider: new ReCaptchaEnterpriseProvider(RECAPTCHA_SITE_KEY),
  isTokenAutoRefreshEnabled: true,
});
// Nothing is remembered in this browser: the session ends with the page.
// The resolver opens Google's sign-in window.
const auth = initializeAuth(app, {
  persistence: inMemoryPersistence,
  popupRedirectResolver: browserPopupRedirectResolver,
});
auth.languageCode = language;
const db = getFirestore(app);
const storage = getStorage(app);

function messageFor(error) {
  switch (error?.code) {
    case 'auth/invalid-credential':
    case 'auth/wrong-password':
    case 'auth/user-not-found':
    case 'auth/invalid-email':
    case 'auth/user-disabled':
      return t.wrong;
    case 'auth/too-many-requests':
      return t.tooMany;
    // Google's window closed: not an error.
    case 'auth/popup-closed-by-user':
    case 'auth/cancelled-popup-request':
    case 'auth/user-cancelled':
      return '';
    case 'auth/popup-blocked':
      return t.popupBlocked;
    case 'auth/account-exists-with-different-credential':
      return t.usePassword;
    case 'matumizi/no-account':
      return t.noAccount;
    case 'auth/network-request-failed':
    case 'unavailable':
      return t.network;
    default:
      console.error(error);
      return t.failed;
  }
}

/// Every document under users/<uid>/, read from the server first so an
/// offline browser fails before anything is deleted (as in the app).
async function eraseUserData(uid) {
  const refs = [];
  for (const name of USER_COLLECTIONS) {
    const snapshot = await getDocsFromServer(collection(db, 'users', uid, name));
    refs.push(...snapshot.docs.map((doc) => doc.ref));
  }
  // A batch holds at most 500 writes.
  for (let i = 0; i < refs.length; i += 450) {
    const batch = writeBatch(db);
    for (const ref of refs.slice(i, i + 450)) batch.delete(ref);
    await batch.commit();
  }
  // Then the receipt photos (users/<uid>/attachments/), as the app does.
  const photos = await listAll(storageRef(storage, `users/${uid}/attachments`));
  for (const photo of photos.items) await deleteObject(photo);
}

async function eraseAndDelete(user) {
  await eraseUserData(user.uid);
  // Just signed in, so Firebase accepts the deletion without asking again.
  await deleteUser(user);
}

async function deleteAccount(email, password) {
  const { user } = await signInWithEmailAndPassword(auth, email, password);
  await eraseAndDelete(user);
}

/// For the accounts created with "Continue with Google" (no password).
async function deleteGoogleAccount() {
  const provider = new GoogleAuthProvider();
  provider.setCustomParameters({ prompt: 'select_account' });
  const result = await signInWithPopup(auth, provider);
  if (getAdditionalUserInfo(result)?.isNewUser) {
    // Google signed in to a Firebase account that didn't exist, so it was
    // just created, empty: remove it, there was no Matumizi account.
    await deleteUser(result.user);
    throw { code: 'matumizi/no-account' };
  }
  await eraseAndDelete(result.user);
}

function list(tag, items) {
  return el(tag, {}, items.map((item) => el('li', { text: item })));
}

function renderForm() {
  const confirm = el('input', { attrs: { id: 'confirm', type: 'checkbox' } });
  const google = el('button', { className: 'google', attrs: { type: 'button' } }, [
    el('img', { attrs: { src: '/assets/google.png', alt: '', width: '20', height: '20' } }),
    el('span', { text: t.google }),
  ]);
  const email = el('input', { attrs: { id: 'email', type: 'email', autocomplete: 'username', required: '' } });
  const password = el('input', { attrs: { id: 'password', type: 'password', autocomplete: 'current-password', required: '' } });
  const fieldError = el('p', { className: 'field-error', attrs: { role: 'alert' } });
  const submit = el('button', { className: 'danger', text: t.submit, attrs: { type: 'submit' } });
  const forgot = el('button', { className: 'link', text: t.forgot, attrs: { type: 'button' } });
  const notice = el('p', { className: 'notice hint', attrs: { role: 'status' } });

  const form = el('form', { attrs: { novalidate: '' } }, [
    el('label', { text: t.email, attrs: { for: 'email' } }), email,
    el('label', { text: t.password, attrs: { for: 'password' } }), password,
    submit,
  ]);

  function clearMessages() {
    fieldError.textContent = '';
    notice.textContent = '';
  }

  /// Runs a deletion with the buttons disabled; [busy] shows progress.
  async function run(deletion, busy) {
    const buttons = [google, submit, forgot];
    const label = busy.textContent;
    buttons.forEach((button) => (button.disabled = true));
    busy.textContent = t.deleting;
    try {
      await deletion();
      showMessage(
        'check',
        t.doneTitle,
        el('p', { text: t.doneBody }),
        el('p', { className: 'hint', text: t.doneDevice }),
      );
    } catch (error) {
      fieldError.textContent = messageFor(error);
      buttons.forEach((button) => (button.disabled = false));
      busy.textContent = label;
    }
  }

  forgot.addEventListener('click', async () => {
    clearMessages();
    if (!email.value.trim()) return void (fieldError.textContent = t.needEmail);
    try {
      await sendPasswordResetEmail(auth, email.value.trim());
      notice.textContent = t.resetSent;
    } catch (error) {
      // An unknown address is not an error: saying so would tell anyone
      // which addresses have an account.
      if (error?.code === 'auth/user-not-found') notice.textContent = t.resetSent;
      else fieldError.textContent = messageFor(error);
    }
  });

  google.addEventListener('click', () => {
    clearMessages();
    if (!confirm.checked) return void (fieldError.textContent = t.needConfirm);
    // Straight from the click: browsers only allow the window then.
    run(deleteGoogleAccount, google.querySelector('span'));
  });

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    clearMessages();
    if (!confirm.checked) return void (fieldError.textContent = t.needConfirm);
    if (!email.value.trim()) return void (fieldError.textContent = t.needEmail);
    if (!password.value) return void (fieldError.textContent = t.needPassword);
    run(() => deleteAccount(email.value.trim(), password.value), submit);
  });

  show(
    badge('trash', true),
    el('h1', { text: t.title }),
    el('p', { text: t.intro }),
    el('div', { className: 'steps' }, [el('h2', { text: t.inAppTitle }), list('ol', t.inAppSteps)]),
    el('div', { className: 'steps' }, [
      el('h2', { text: t.deletedTitle }),
      list('ul', t.deletedItems),
      el('p', { className: 'notice hint', text: t.retention }),
      el('p', { className: 'hint', text: t.device }),
    ]),
    el('div', { className: 'steps' }, [
      el('h2', { text: t.formTitle }),
      el('label', { className: 'check', attrs: { for: 'confirm' } }, [confirm, el('span', { text: t.confirm })]),
      google,
      el('p', { className: 'separator', text: t.orEmail }),
      form,
      fieldError,
      forgot,
      notice,
    ]),
    recaptchaNotice(),
  );
}

// Google asks for this line when its reCAPTCHA badge is hidden (style.css).
function recaptchaNotice() {
  const [before, privacy, middle, terms, after] = t.recaptcha;
  const link = (text, href) =>
    el('a', { text, attrs: { href, target: '_blank', rel: 'noopener noreferrer' } });
  return el('p', { className: 'hint recaptcha' }, [
    before,
    link(privacy, 'https://policies.google.com/privacy'),
    middle,
    link(terms, 'https://policies.google.com/terms'),
    after,
  ]);
}

renderForm();
