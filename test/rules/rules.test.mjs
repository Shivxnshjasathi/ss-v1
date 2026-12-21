// Firestore security rules tests. Run with `npm test` in this directory.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';

let env;
const db = (uid) => (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sampatti-bazar',
    firestore: {
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 8181,
    },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const admin = ctx.firestore();
    await setDoc(doc(admin, 'users/owner'), { uid: 'owner', role: 'consumerBuyer', phoneNumber: '', trustScore: 4, ratingCount: 1 });
    await setDoc(doc(admin, 'users/owner/private/contact'), { phoneNumber: '+919999999999' });
    await setDoc(doc(admin, 'users/buyer'), { uid: 'buyer', role: 'Consumer / Buyer' });
    await setDoc(doc(admin, 'users/lawyer'), { uid: 'lawyer', role: 'legalAdvisor', providerApproved: true });
    await setDoc(doc(admin, 'users/newlawyer'), { uid: 'newlawyer', role: 'legalAdvisor' });
    await setDoc(doc(admin, 'properties/p1'), { ownerId: 'owner', title: 'Home', isVerified: false });
    await setDoc(doc(admin, 'chats/c1'), { memberIds: ['owner', 'buyer'] });
    await setDoc(doc(admin, 'chats/c1/messages/m1'), { senderId: 'owner', text: 'hi', isSeen: false });
    await setDoc(doc(admin, 'bookings/b1'), { buyerId: 'buyer', ownerId: 'owner', status: 'pending' });
    await setDoc(doc(admin, 'service_requests/s1'), { userId: 'buyer', category: 'legal', status: 'pending' });
    await setDoc(doc(admin, 'service_requests/a1'), { userId: 'owner', category: 'RentAgreement', tenantEmail: 't@example.com', tenantId: 'buyer' });
    await setDoc(doc(admin, 'documents/d1'), { userId: 'buyer', name: 'PAN' });
  });
});

test('signed-out users can read nothing', async () => {
  await assertFails(getDoc(doc(db(null), 'properties/p1')));
  await assertFails(getDoc(doc(db(null), 'users/owner')));
});

test('masked phone is readable only by its owner', async () => {
  await assertSucceeds(getDoc(doc(db('buyer'), 'users/owner')));
  await assertFails(getDoc(doc(db('buyer'), 'users/owner/private/contact')));
  await assertSucceeds(getDoc(doc(db('owner'), 'users/owner/private/contact')));
});

test('profile save batch used by the app is allowed for self only', async () => {
  const mine = db('owner');
  const batch = writeBatch(mine);
  batch.set(doc(mine, 'users/owner/private/contact'), { phoneNumber: '+911' });
  batch.set(doc(mine, 'users/owner'), { name: 'New', trustScore: 4, ratingCount: 1 }, { merge: true });
  await assertSucceeds(batch.commit());
  await assertFails(setDoc(doc(db('buyer'), 'users/owner'), { name: 'Hacked' }, { merge: true }));
});

test('users cannot rate themselves; others can add one rating', async () => {
  await assertFails(updateDoc(doc(db('owner'), 'users/owner'), { trustScore: 5, ratingCount: 2 }));
  await assertSucceeds(updateDoc(doc(db('buyer'), 'users/owner'), { trustScore: 4.5, ratingCount: 2 }));
  await assertFails(updateDoc(doc(db('buyer'), 'users/owner'), { trustScore: 5, ratingCount: 50 }));
  // New profiles store ratingCount: null.
  await env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), 'users/fresh'), { uid: 'fresh', trustScore: null, ratingCount: null, totalDeals: null }));
  await assertSucceeds(updateDoc(doc(db('buyer'), 'users/fresh'), { trustScore: 5, ratingCount: 1, totalDeals: 1 }));
});

test('only the owner edits a listing and nobody self-verifies', async () => {
  await assertSucceeds(updateDoc(doc(db('owner'), 'properties/p1'), { title: 'Better' }));
  await assertFails(updateDoc(doc(db('buyer'), 'properties/p1'), { title: 'Mine' }));
  await assertFails(updateDoc(doc(db('owner'), 'properties/p1'), { isVerified: true }));
  await assertFails(setDoc(doc(db('buyer'), 'properties/p2'), { ownerId: 'owner', isVerified: false }));
  await assertSucceeds(setDoc(doc(db('buyer'), 'properties/p2'), { ownerId: 'buyer', isVerified: false }));
  await assertFails(deleteDoc(doc(db('buyer'), 'properties/p1')));
});

test('saved properties are private to the saver', async () => {
  await assertSucceeds(setDoc(doc(db('buyer'), 'saved_properties/buyer_p1'), { userId: 'buyer', propertyId: 'p1' }));
  await assertSucceeds(getDoc(doc(db('buyer'), 'saved_properties/buyer_p9')));
  await assertSucceeds(getDocs(query(collection(db('buyer'), 'saved_properties'), where('userId', '==', 'buyer'))));
  await assertFails(getDocs(query(collection(db('owner'), 'saved_properties'), where('userId', '==', 'buyer'))));
  await assertFails(setDoc(doc(db('owner'), 'saved_properties/buyer_p1'), { userId: 'buyer', propertyId: 'p1' }));
});

test('chats are visible to members only', async () => {
  await assertSucceeds(getDocs(query(collection(db('buyer'), 'chats'), where('memberIds', 'array-contains', 'buyer'))));
  await assertFails(getDoc(doc(db('lawyer'), 'chats/c1')));
  await assertFails(getDocs(collection(db('lawyer'), 'chats/c1/messages')));
  await assertSucceeds(getDocs(collection(db('buyer'), 'chats/c1/messages')));
});

test('sendMessage batch works for members and cannot spoof the sender', async () => {
  const mine = db('buyer');
  const batch = writeBatch(mine);
  batch.set(doc(mine, 'chats/c1/messages/m2'), { senderId: 'buyer', text: 'yo' });
  batch.update(doc(mine, 'chats/c1'), { lastMessage: 'yo', lastMessageSenderId: 'buyer' });
  await assertSucceeds(batch.commit());
  await assertFails(setDoc(doc(mine, 'chats/c1/messages/m3'), { senderId: 'owner', text: 'fake' }));
  await assertSucceeds(updateDoc(doc(mine, 'chats/c1/messages/m1'), { isSeen: true, seenAt: 'now' }));
  await assertFails(updateDoc(doc(mine, 'chats/c1/messages/m1'), { text: 'edited' }));
  await assertFails(updateDoc(doc(mine, 'chats/c1'), { memberIds: ['buyer', 'lawyer'] }));
});

test('a new chat must include its creator', async () => {
  await assertSucceeds(setDoc(doc(db('buyer'), 'chats/c2'), { memberIds: ['buyer', 'lawyer'] }));
  await assertFails(setDoc(doc(db('buyer'), 'chats/c3'), { memberIds: ['owner', 'lawyer'] }));
});

test('bookings are limited to their two parties', async () => {
  await assertSucceeds(getDocs(query(collection(db('owner'), 'bookings'), where('ownerId', '==', 'owner'))));
  await assertFails(getDoc(doc(db('lawyer'), 'bookings/b1')));
  await assertSucceeds(updateDoc(doc(db('owner'), 'bookings/b1'), { status: 'confirmed' }));
  await assertFails(updateDoc(doc(db('owner'), 'bookings/b1'), { buyerId: 'lawyer' }));
  await assertFails(updateDoc(doc(db('buyer'), 'bookings/b1'), { status: 'confirmed' }));
  await assertSucceeds(updateDoc(doc(db('buyer'), 'bookings/b1'), { status: 'cancelled' }));
  await assertFails(setDoc(doc(db('buyer'), 'bookings/b2'), { buyerId: 'buyer', ownerId: 'owner', status: 'confirmed' }));
});

test('service requests: requester and providers only', async () => {
  await assertSucceeds(getDocs(query(collection(db('buyer'), 'service_requests'), where('userId', '==', 'buyer'))));
  await assertSucceeds(getDocs(query(collection(db('lawyer'), 'service_requests'), where('category', '==', 'legal'))));
  await assertFails(getDocs(query(collection(db('owner'), 'service_requests'), where('category', '==', 'legal'))));
  await assertSucceeds(updateDoc(doc(db('lawyer'), 'service_requests/s1'), { status: 'accepted' }));
  await assertFails(updateDoc(doc(db('lawyer'), 'service_requests/s1'), { userId: 'lawyer' }));
  await assertFails(setDoc(doc(db('owner'), 'service_requests/s2'), { userId: 'buyer' }));
});

test('providers need admin approval', async () => {
  const pending = db('newlawyer');
  await assertFails(getDocs(query(collection(pending, 'service_requests'), where('category', '==', 'legal'))));
  await assertFails(updateDoc(doc(pending, 'service_requests/s1'), { status: 'accepted' }));
  await assertFails(updateDoc(doc(pending, 'users/newlawyer'), { providerApproved: true }));
  await assertFails(setDoc(doc(db('fresh'), 'users/fresh'), { uid: 'fresh', role: 'legalAdvisor', providerApproved: true }));
  await assertSucceeds(setDoc(doc(db('fresh'), 'users/fresh'), { uid: 'fresh', role: 'legalAdvisor' }));
  await assertSucceeds(updateDoc(doc(db('lawyer'), 'users/lawyer'), { name: 'A' }));
  await assertFails(updateDoc(doc(db('lawyer'), 'users/lawyer'), { role: 'loanExpert' }));
});

test('unverified password accounts are treated as signed out', async () => {
  const as = (verified) => env.authenticatedContext('buyer', {
    email: 'b@example.com', email_verified: verified, firebase: { sign_in_provider: 'password' },
  }).firestore();
  await assertFails(getDoc(doc(as(false), 'properties/p1')));
  await assertFails(setDoc(doc(as(false), 'service_requests/s9'), { userId: 'buyer' }));
  await assertSucceeds(getDoc(doc(as(true), 'properties/p1')));
});

test('tenant agreements need a verified sign-in email', async () => {
  const as = (uid, token) => env.authenticatedContext(uid, token).firestore();
  await assertSucceeds(getDoc(doc(as('tenant', { email: 't@example.com', email_verified: true }), 'service_requests/a1')));
  await assertFails(getDoc(doc(as('tenant', { email: 't@example.com', email_verified: false }), 'service_requests/a1')));
  // tenantId comes from a user-editable profile email, so it grants nothing.
  await assertFails(getDoc(doc(db('buyer'), 'service_requests/a1')));
});

test('document vault is private', async () => {
  await assertSucceeds(getDocs(query(collection(db('buyer'), 'documents'), where('userId', '==', 'buyer'))));
  await assertFails(getDoc(doc(db('owner'), 'documents/d1')));
});
