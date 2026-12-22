// Completes the action of a Firebase Authentication email link:
//   ?mode=verifyEmail|resetPassword|recoverEmail&oobCode=…&apiKey=…&lang=fr
// See https://firebase.google.com/docs/auth/custom-email-handler
import {
  initializeApp,
  getAuth,
  applyActionCode,
  checkActionCode,
  verifyPasswordResetCode,
  confirmPasswordReset,
} from './sdk.js';
import { el, badge, show, showMessage, pageLanguage } from '/assets/ui.js';

const TEXTS = {
  fr: {
    loading: 'Un instant…',
    verifiedTitle: 'Adresse confirmée',
    verifiedBody: 'Votre adresse e-mail est confirmée. Retournez dans l’app Matumizi : elle continue toute seule.',
    resetTitle: 'Nouveau mot de passe',
    resetBody: 'Choisissez un nouveau mot de passe pour',
    password: 'Nouveau mot de passe',
    confirm: 'Confirmez le mot de passe',
    save: 'Enregistrer',
    tooShort: 'Au moins 6 caractères.',
    mismatch: 'Les deux mots de passe ne sont pas identiques.',
    weak: 'Ce mot de passe est trop faible. Choisissez-en un plus long.',
    resetDoneTitle: 'Mot de passe changé',
    resetDoneBody: 'Connectez-vous dans l’app Matumizi avec votre nouveau mot de passe.',
    recoveredTitle: 'Adresse rétablie',
    recoveredBody: 'Votre compte utilise de nouveau l’adresse',
    recoveredHint: 'Si vous n’êtes pas à l’origine du changement, changez aussi votre mot de passe depuis l’app.',
    expiredTitle: 'Ce lien n’est plus valable',
    expiredBody: 'Il a expiré ou a déjà servi. Si besoin, demandez un nouveau lien depuis l’app Matumizi.',
    errorTitle: 'Une erreur est survenue',
    errorBody: 'Vérifiez votre connexion Internet, puis rouvrez le lien.',
  },
  en: {
    loading: 'One moment…',
    verifiedTitle: 'Address confirmed',
    verifiedBody: 'Your email address is confirmed. Go back to the Matumizi app: it carries on by itself.',
    resetTitle: 'New password',
    resetBody: 'Choose a new password for',
    password: 'New password',
    confirm: 'Confirm the password',
    save: 'Save',
    tooShort: 'At least 6 characters.',
    mismatch: 'The two passwords don’t match.',
    weak: 'This password is too weak. Choose a longer one.',
    resetDoneTitle: 'Password changed',
    resetDoneBody: 'Sign in to the Matumizi app with your new password.',
    recoveredTitle: 'Address restored',
    recoveredBody: 'Your account uses this address again:',
    recoveredHint: 'If you didn’t make the change, also change your password from the app.',
    expiredTitle: 'This link is no longer valid',
    expiredBody: 'It has expired or was already used. If needed, ask for a new link from the Matumizi app.',
    errorTitle: 'Something went wrong',
    errorBody: 'Check your internet connection, then open the link again.',
  },
};

const params = new URLSearchParams(location.search);
const mode = params.get('mode');
const code = params.get('oobCode');
const apiKey = params.get('apiKey');
const language = pageLanguage(TEXTS);
const t = TEXTS[language];

// The code works once: keep it out of the history and the address bar.
history.replaceState(null, '', location.pathname);

document.getElementById('loading').textContent = t.loading;

function showFailure(error) {
  const expired = [
    'auth/invalid-action-code',
    'auth/expired-action-code',
    'auth/user-not-found',
    'auth/user-disabled',
    'auth/missing-code',
  ].includes(error?.code);
  if (!expired) console.error(error);
  showMessage(
    'alert',
    expired ? t.expiredTitle : t.errorTitle,
    el('p', { text: expired ? t.expiredBody : t.errorBody }),
  );
}

async function verifyEmail(auth) {
  await applyActionCode(auth, code);
  showMessage('check', t.verifiedTitle, el('p', { text: t.verifiedBody }));
}

async function recoverEmail(auth) {
  const info = await checkActionCode(auth, code);
  await applyActionCode(auth, code);
  showMessage(
    'check',
    t.recoveredTitle,
    el('p', {}, [`${t.recoveredBody} `, el('span', { className: 'email', text: info.data.email })]),
    el('p', { className: 'hint', text: t.recoveredHint }),
  );
}

async function resetPassword(auth) {
  const email = await verifyPasswordResetCode(auth, code);

  const password = el('input', { attrs: { id: 'password', type: 'password', autocomplete: 'new-password', required: '' } });
  const confirm = el('input', { attrs: { id: 'confirm', type: 'password', autocomplete: 'new-password', required: '' } });
  const fieldError = el('p', { className: 'field-error', attrs: { role: 'alert' } });
  const submit = el('button', { text: t.save, attrs: { type: 'submit' } });
  const form = el('form', { attrs: { novalidate: '' } }, [
    // Lets password managers save the new password for the right account.
    el('input', { attrs: { type: 'email', value: email, autocomplete: 'username', hidden: '' } }),
    el('label', { text: t.password, attrs: { for: 'password' } }), password,
    el('label', { text: t.confirm, attrs: { for: 'confirm' } }), confirm,
    fieldError,
    submit,
  ]);

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    fieldError.textContent = '';
    if (password.value.length < 6) return void (fieldError.textContent = t.tooShort);
    if (password.value !== confirm.value) return void (fieldError.textContent = t.mismatch);
    submit.disabled = true;
    try {
      await confirmPasswordReset(auth, code, password.value);
      showMessage('check', t.resetDoneTitle, el('p', { text: t.resetDoneBody }));
    } catch (error) {
      submit.disabled = false;
      if (error?.code === 'auth/weak-password') fieldError.textContent = t.weak;
      else showFailure(error);
    }
  });

  show(
    badge('lock'),
    el('h1', { text: t.resetTitle }),
    el('p', {}, [`${t.resetBody} `, el('span', { className: 'email', text: email })]),
    form,
  );
  password.focus();
}

async function main() {
  const handlers = { verifyEmail, recoverEmail, resetPassword };
  const handler = handlers[mode];
  if (!handler || !code || !apiKey) return showFailure({ code: 'auth/missing-code' });
  try {
    const auth = getAuth(initializeApp({ apiKey }));
    auth.languageCode = language;
    await handler(auth);
  } catch (error) {
    showFailure(error);
  }
}

main();
