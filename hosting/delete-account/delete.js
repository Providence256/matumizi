// Deletes a Matumizi account from the web, like the app does
// (AccountDeletion): sign in, erase every document under users/<uid>/ and
// the receipt photos, then delete the Firebase account. If erasing fails,
// the account stays and the user can try again: nothing is half-deleted
// for good.
import {
  initializeApp,
  initializeAuth,
  inMemoryPersistence,
  signInWithEmailAndPassword,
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
import { el, badge, show, showMessage, pageLanguage } from '/assets/ui.js';

// Public client settings of the Firebase project (also in the app).
const FIREBASE = {
  apiKey: 'AIzaSyDQsSMCobYzED6mPeXM2xX-JrUAREktdtA',
  authDomain: 'expense-tracker-96bbb.firebaseapp.com',
  projectId: 'expense-tracker-96bbb',
  storageBucket: 'expense-tracker-96bbb.firebasestorage.app',
};

const TEXTS = {
  fr: {
    title: 'Supprimer votre compte',
    intro: 'Vous pouvez supprimer votre compte Matumizi et toutes vos données, depuis l’app ou depuis cette page.',
    inAppTitle: 'Depuis l’app',
    inAppSteps: [
      'Ouvrez l’onglet Profil, puis Paramètres.',
      'Dans « Compte », touchez « Supprimer mon compte ».',
      'Confirmez avec votre mot de passe.',
    ],
    deletedTitle: 'Ce qui est supprimé',
    deletedItems: [
      'Votre compte : adresse e-mail et mot de passe.',
      'Toutes vos données en ligne : comptes, transactions, catégories, virements, budgets, rappels, opérations récurrentes, objectifs d’épargne, dettes et réglages.',
      'Les photos de reçus enregistrées en ligne.',
    ],
    retention: 'La suppression est immédiate et définitive : Matumizi ne conserve aucune de ces données.',
    device: 'La photo de profil n’est enregistrée que sur votre téléphone : elle disparaît quand vous désinstallez l’app.',
    formTitle: 'Depuis cette page',
    email: 'Adresse e-mail',
    password: 'Mot de passe',
    confirm: 'Je comprends que mon compte et mes données seront supprimés définitivement.',
    submit: 'Supprimer mon compte',
    forgot: 'Mot de passe oublié ?',
    needEmail: 'Saisissez votre adresse e-mail.',
    needPassword: 'Saisissez votre mot de passe.',
    needConfirm: 'Cochez la case pour confirmer.',
    resetSent: 'Si un compte existe pour cette adresse, un lien pour choisir un nouveau mot de passe vient d’être envoyé.',
    deleting: 'Suppression en cours…',
    doneTitle: 'Compte supprimé',
    doneBody: 'Votre compte Matumizi et vos données en ligne ont été supprimés.',
    doneDevice: 'Si l’app est encore installée sur un téléphone, désinstallez-la pour effacer aussi les données qui y restent.',
    wrong: 'Adresse e-mail ou mot de passe incorrect.',
    tooMany: 'Trop de tentatives. Réessayez dans quelques minutes.',
    network: 'Pas de connexion Internet. Réessayez.',
    failed: 'La suppression n’a pas pu se terminer. Réessayez : votre compte existe encore.',
  },
  en: {
    title: 'Delete your account',
    intro: 'You can delete your Matumizi account and all your data, from the app or from this page.',
    inAppTitle: 'From the app',
    inAppSteps: [
      'Open the Profile tab, then Settings.',
      'Under “Account”, tap “Delete my account”.',
      'Confirm with your password.',
    ],
    deletedTitle: 'What is deleted',
    deletedItems: [
      'Your account: email address and password.',
      'All your online data: accounts, transactions, categories, transfers, budgets, reminders, recurring transactions, savings goals, debts and settings.',
      'Receipt photos stored online.',
    ],
    retention: 'Deletion is immediate and permanent: Matumizi keeps none of this data.',
    device: 'The profile photo is only stored on your phone: it goes away when you uninstall the app.',
    formTitle: 'From this page',
    email: 'Email address',
    password: 'Password',
    confirm: 'I understand that my account and my data will be permanently deleted.',
    submit: 'Delete my account',
    forgot: 'Forgot your password?',
    needEmail: 'Enter your email address.',
    needPassword: 'Enter your password.',
    needConfirm: 'Tick the box to confirm.',
    resetSent: 'If an account exists for this address, a link to choose a new password is on its way.',
    deleting: 'Deleting…',
    doneTitle: 'Account deleted',
    doneBody: 'Your Matumizi account and your online data have been deleted.',
    doneDevice: 'If the app is still installed on a phone, uninstall it to also erase the data left there.',
    wrong: 'Incorrect email address or password.',
    tooMany: 'Too many attempts. Try again in a few minutes.',
    network: 'No internet connection. Try again.',
    failed: 'Deletion couldn’t finish. Try again: your account still exists.',
  },
};

const language = pageLanguage(TEXTS);
const t = TEXTS[language];

const app = initializeApp(FIREBASE);
// Nothing is remembered in this browser: the session ends with the page.
const auth = initializeAuth(app, { persistence: inMemoryPersistence });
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

async function deleteAccount(email, password) {
  const { user } = await signInWithEmailAndPassword(auth, email, password);
  await eraseUserData(user.uid);
  // Just signed in, so Firebase accepts the deletion without asking again.
  await deleteUser(user);
}

function list(tag, items) {
  return el(tag, {}, items.map((item) => el('li', { text: item })));
}

function renderForm() {
  const email = el('input', { attrs: { id: 'email', type: 'email', autocomplete: 'username', required: '' } });
  const password = el('input', { attrs: { id: 'password', type: 'password', autocomplete: 'current-password', required: '' } });
  const confirm = el('input', { attrs: { id: 'confirm', type: 'checkbox' } });
  const fieldError = el('p', { className: 'field-error', attrs: { role: 'alert' } });
  const submit = el('button', { className: 'danger', text: t.submit, attrs: { type: 'submit' } });
  const forgot = el('button', { className: 'link', text: t.forgot, attrs: { type: 'button' } });
  const notice = el('p', { className: 'notice hint', attrs: { role: 'status' } });

  const form = el('form', { attrs: { novalidate: '' } }, [
    el('label', { text: t.email, attrs: { for: 'email' } }), email,
    el('label', { text: t.password, attrs: { for: 'password' } }), password,
    el('label', { className: 'check', attrs: { for: 'confirm' } }, [confirm, el('span', { text: t.confirm })]),
    fieldError,
    submit,
  ]);

  forgot.addEventListener('click', async () => {
    fieldError.textContent = '';
    notice.textContent = '';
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

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    fieldError.textContent = '';
    notice.textContent = '';
    if (!email.value.trim()) return void (fieldError.textContent = t.needEmail);
    if (!password.value) return void (fieldError.textContent = t.needPassword);
    if (!confirm.checked) return void (fieldError.textContent = t.needConfirm);

    submit.disabled = true;
    forgot.disabled = true;
    submit.textContent = t.deleting;
    try {
      await deleteAccount(email.value.trim(), password.value);
      showMessage(
        'check',
        t.doneTitle,
        el('p', { text: t.doneBody }),
        el('p', { className: 'hint', text: t.doneDevice }),
      );
    } catch (error) {
      fieldError.textContent = messageFor(error);
      submit.disabled = false;
      forgot.disabled = false;
      submit.textContent = t.submit;
    }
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
    el('div', { className: 'steps' }, [el('h2', { text: t.formTitle }), form, forgot, notice]),
  );
}

renderForm();
