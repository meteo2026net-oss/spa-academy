import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { initializeTestEnvironment, assertFails, assertSucceeds } from "@firebase/rules-unit-testing";
import { deleteDoc, doc, getDoc, setDoc, updateDoc } from "firebase/firestore";
import { getBytes, ref, uploadBytes } from "firebase/storage";

const projectId = "demo-spa-academy";
let testEnv;

const progress = (userId = "learner-1", courseId = "course-1", ids = ["lesson-1"]) => ({
  schemaVersion: 1, userId, courseId, completedLessonIds: ids,
  completedAt: { "lesson-1": "2026-12-04T10:00:00.000Z" },
  updatedAt: "2026-12-04T10:00:00.000Z",
});

const profile = (uid, email, overrides = {}) => ({
  schemaVersion: 1, uid, displayName: "Test learner", email,
  role: "student", status: "pending",
  createdAt: "2026-12-04T10:00:00.000Z",
  updatedAt: "2026-12-04T10:00:00.000Z",
  ...overrides,
});

const verifiedLearner = (uid, email) =>
  testEnv.authenticatedContext(uid, { email, email_verified: true }).firestore();

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules: await readFile("firestore.rules", "utf8") },
    storage: { rules: await readFile("storage.rules", "utf8") },
  });
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), "profiles/learner-1"),
      profile("learner-1", "learner@example.com"));
    await setDoc(doc(context.firestore(), "users/learner-1/progress/course-1"), progress());
    await uploadBytes(ref(context.storage(), "private/seed.txt"), new Uint8Array([1, 2, 3]));
  });
});

after(async () => { await testEnv?.cleanup(); });

test("learner can read only their own profile", async () => {
  const ownDb = verifiedLearner("learner-1", "learner@example.com");
  await assertSucceeds(getDoc(doc(ownDb, "profiles/learner-1")));
  const otherDb = verifiedLearner("another-learner", "other@example.com");
  await assertFails(getDoc(doc(otherDb, "profiles/learner-1")));
});

test("verified learner can create their own pending student profile", async () => {
  const db = verifiedLearner("new-learner", "new@example.com");
  await assertSucceeds(setDoc(doc(db, "profiles/new-learner"),
    profile("new-learner", "new@example.com")));
});

test("profile creation rejects unverified or mismatched email identity", async () => {
  const unverified = testEnv.authenticatedContext("unverified-learner", {
    email: "unverified@example.com", email_verified: false,
  }).firestore();
  await assertFails(setDoc(doc(unverified, "profiles/unverified-learner"),
    profile("unverified-learner", "unverified@example.com")));
  const mismatch = verifiedLearner("mismatch-learner", "actual@example.com");
  await assertFails(setDoc(doc(mismatch, "profiles/mismatch-learner"),
    profile("mismatch-learner", "different@example.com")));
});

test("profile creation cannot self-assign staff roles or active status", async () => {
  const adminDb = verifiedLearner("admin-learner", "admin@example.com");
  await assertFails(setDoc(doc(adminDb, "profiles/admin-learner"),
    profile("admin-learner", "admin@example.com", { role: "administrator" })));
  const instructorDb = verifiedLearner("instructor-learner", "instructor@example.com");
  await assertFails(setDoc(doc(instructorDb, "profiles/instructor-learner"),
    profile("instructor-learner", "instructor@example.com", { role: "instructor" })));
  const activeDb = verifiedLearner("active-learner", "active@example.com");
  await assertFails(setDoc(doc(activeDb, "profiles/active-learner"),
    profile("active-learner", "active@example.com", { status: "active" })));
});

test("learner can update display name but cannot change trusted profile fields", async () => {
  const db = verifiedLearner("learner-1", "learner@example.com");
  const ownProfile = doc(db, "profiles/learner-1");
  await assertSucceeds(updateDoc(ownProfile, {
    displayName: "Updated learner", updatedAt: "2026-12-04T11:00:00.000Z",
  }));
  await assertFails(updateDoc(ownProfile, { role: "administrator" }));
  await assertFails(updateDoc(ownProfile, { status: "active" }));
  await assertFails(updateDoc(ownProfile, { email: "attacker@example.com" }));
  await assertFails(updateDoc(ownProfile, { uid: "another-learner" }));
});

test("learners cannot delete profiles or create another user's profile", async () => {
  const db = verifiedLearner("learner-1", "learner@example.com");
  await assertFails(deleteDoc(doc(db, "profiles/learner-1")));
  await assertFails(setDoc(doc(db, "profiles/another-learner"),
    profile("learner-1", "learner@example.com")));
});

test("Storage denies authenticated reads", async () => {
  const storage = testEnv.authenticatedContext("learner-1").storage();
  await assertFails(getBytes(ref(storage, "private/seed.txt")));
});

test("Storage denies authenticated uploads", async () => {
  const storage = testEnv.authenticatedContext("learner-1").storage();
  await assertFails(uploadBytes(ref(storage, "private/new.txt"), new Uint8Array([4, 5, 6])));
});

test("Firestore denies unauthenticated writes", async () => {
  const db = testEnv.unauthenticatedContext().firestore();
  await assertFails(setDoc(doc(db, "profiles/anonymous"),
    profile("anonymous", "anonymous@example.com")));
});

test("Storage denies unauthenticated uploads", async () => {
  const storage = testEnv.unauthenticatedContext().storage();
  await assertFails(uploadBytes(ref(storage, "private/anonymous.txt"), new Uint8Array([7])));
});

test("learner can read their own course progress", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertSucceeds(getDoc(doc(db, "users/learner-1/progress/course-1")));
});

test("learner can create valid progress only under their own UID", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertSucceeds(setDoc(doc(db, "users/learner-1/progress/course-2"),
    progress("learner-1", "course-2", ["lesson-1"])));
  await assertFails(setDoc(doc(db, "users/another-learner/progress/course-2"),
    progress("learner-1", "course-2", ["lesson-1"])));
});

test("learner cannot read another learner's progress", async () => {
  const db = testEnv.authenticatedContext("another-learner").firestore();
  await assertFails(getDoc(doc(db, "users/learner-1/progress/course-1")));
});

test("progress rejects mismatched identity and malformed fields", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(setDoc(doc(db, "users/learner-1/progress/course-3"),
    progress("another-learner", "course-3")));
  await assertFails(setDoc(doc(db, "users/learner-1/progress/course-3"),
    { ...progress("learner-1", "course-3"), unexpected: true }));
});

test("progress updates cannot remove completed lesson IDs", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  const ownDoc = doc(db, "users/learner-1/progress/course-1");
  await assertFails(updateDoc(ownDoc, {
    completedLessonIds: [], completedAt: {}, updatedAt: "2026-12-04T11:00:00.000Z",
  }));
  await assertSucceeds(updateDoc(ownDoc, {
    completedLessonIds: ["lesson-1", "lesson-2"],
    completedAt: {
      "lesson-1": "2026-12-04T10:00:00.000Z",
      "lesson-2": "2026-12-04T11:00:00.000Z",
    },
    updatedAt: "2026-12-04T11:00:00.000Z",
  }));
});

test("learners cannot delete progress records", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(deleteDoc(doc(db, "users/learner-1/progress/course-1")));
});
