// Tests of ../firestore.rules, run by `npm test` inside the Firestore
// emulator. Documents have the shape FirestoreRemoteStore writes.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  collection,
  serverTimestamp,
  setDoc,
  Timestamp,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-matumizi',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();
const guest = () => env.unauthenticatedContext().firestore();

const account = (id = 'a1') => ({
  id,
  name: 'Cash',
  currency: { code: 'USD', name: 'US Dollar', symbol: '$', flag: null },
  openingBalance: 10,
  iconName: 'wallet',
  iconColor: 4280391411,
  isDefault: true,
});
const put = (data) => ({ data, deleted: false, updatedAt: serverTimestamp() });
const removed = () => ({ deleted: true, updatedAt: serverTimestamp() });

const ref = (db, path) => doc(db, path);

describe('owner', () => {
  test('writes, reads, soft-deletes and deletes a model', async () => {
    const db = alice();
    const a1 = ref(db, 'users/alice/accounts/a1');
    await assertSucceeds(setDoc(a1, put(account())));
    await assertSucceeds(getDoc(a1));
    await assertSucceeds(getDocs(collection(db, 'users/alice/accounts')));
    await assertSucceeds(setDoc(a1, removed()));
    await assertSucceeds(deleteDoc(a1));
  });

  test('writes the settings document', async () => {
    const profile = ref(alice(), 'users/alice/settings/profile');
    await assertSucceeds(
      setDoc(profile, put({ defaultCurrency: account().currency, didAddFirstAccount: true })),
    );
    await assertSucceeds(
      setDoc(profile, put({ defaultCurrency: null, didAddFirstAccount: false })),
    );
  });

  test('every synced collection is allowed', async () => {
    const db = alice();
    for (const name of [
      'accounts', 'categories', 'transactions', 'transfers', 'budgets',
      'reminders', 'recurring', 'goals', 'goalContributions', 'debts',
      'debtPayments',
    ]) {
      await assertSucceeds(setDoc(ref(db, `users/alice/${name}/x1`), put({ id: 'x1' })));
    }
  });
});

describe('other people', () => {
  beforeEach(() =>
    env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/alice/accounts/a1'), put(account())),
    ),
  );

  test('another user can neither read nor write', async () => {
    const a1 = ref(bob(), 'users/alice/accounts/a1');
    await assertFails(getDoc(a1));
    await assertFails(getDocs(collection(bob(), 'users/alice/accounts')));
    await assertFails(setDoc(a1, put(account())));
    await assertFails(deleteDoc(a1));
  });

  test('a signed-out visitor can do nothing', async () => {
    const a1 = ref(guest(), 'users/alice/accounts/a1');
    await assertFails(getDoc(a1));
    await assertFails(setDoc(a1, put(account())));
  });
});

describe('shape of the data', () => {
  test('unknown collection', async () => {
    await assertFails(setDoc(ref(alice(), 'users/alice/secrets/x1'), put({ id: 'x1' })));
    await assertFails(getDoc(ref(alice(), 'users/alice/secrets/x1')));
  });

  test('outside users/<uid>/<collection>/<id>', async () => {
    await assertFails(setDoc(ref(alice(), 'users/alice'), { name: 'Alice' }));
    await assertFails(setDoc(ref(alice(), 'accounts/a1'), put(account())));
  });

  test('model id must match the document id', async () => {
    await assertFails(setDoc(ref(alice(), 'users/alice/accounts/a1'), put(account('a2'))));
    await assertFails(setDoc(ref(alice(), 'users/alice/accounts/a1'), put({ name: 'no id' })));
  });

  test('envelope fields', async () => {
    const a1 = ref(alice(), 'users/alice/accounts/a1');
    // Extra top-level field.
    await assertFails(setDoc(a1, { ...put(account()), admin: true }));
    // Client clock instead of the server time.
    await assertFails(setDoc(a1, { ...put(account()), updatedAt: Timestamp.now() }));
    // deleted must be a bool.
    await assertFails(setDoc(a1, { ...put(account()), deleted: 'no' }));
    // data must be a map.
    await assertFails(setDoc(a1, put('text')));
    // A soft delete carries no data.
    await assertFails(setDoc(a1, { ...removed(), data: account() }));
  });

  test('too many fields in a model', async () => {
    const big = { id: 'a1' };
    for (let i = 0; i < 30; i++) big[`f${i}`] = i;
    await assertFails(setDoc(ref(alice(), 'users/alice/accounts/a1'), put(big)));
  });

  test('document id too long', async () => {
    const id = 'x'.repeat(129);
    await assertFails(setDoc(ref(alice(), `users/alice/accounts/${id}`), put({ id })));
  });

  test('settings: only the profile document and its two fields', async () => {
    const db = alice();
    await assertFails(setDoc(ref(db, 'users/alice/settings/other'), put({ didAddFirstAccount: true })));
    await assertFails(setDoc(ref(db, 'users/alice/settings/profile'), put({ isAdmin: true })));
    await assertFails(setDoc(ref(db, 'users/alice/settings/profile'), put({ didAddFirstAccount: 'yes' })));
    await assertFails(setDoc(ref(db, 'users/alice/settings/profile'), put({ defaultCurrency: 'USD' })));
  });
});
