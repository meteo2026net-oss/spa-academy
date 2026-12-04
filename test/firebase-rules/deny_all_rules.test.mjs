import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from "@firebase/rules-unit-testing";
import {
  deleteDoc,
  doc,
  getDoc,
  setDoc,
  updateDoc,
} from "firebase/firestore";
import { getBytes, ref, uploadBytes } from "firebase/storage";

const projectId = "demo-spa-academy";
let testEnv;

const progress = (userId = "learner-1", courseId = "course-1", ids = ["lesson-1"]) => ({
  schemaVersion: 1,
  userId,
  courseId,
  completedLessonIds: ids,
  completedAt: { "lesson-1": "2026-12-04T10:00:00.000Z" },
  updatedAt: "2026-12-04T10:00:00.000Z",
});

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules: await readFile("firestore.rules", "utf8") },
    storage: { rules: await readFile("storage.rules", "utf8") },
  });

  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), "profiles/learner-1"), {
      displayName: "Test learner",
    });
    await setDoc(
      doc(context.firestore(), "users/learner-1/progress/course-1"),
      progress(),
    );
    await uploadBytes(
      ref(context.storage(), "private/seed.txt"),
      new Uint8Array([1, 2, 3]),
    );
  });
});

after(async () => {
  await testEnv?.cleanup();
});

test("Firestore keeps profile reads closed", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(getDoc(doc(db, "profiles/learner-1")));
});

test("Firestore keeps profile writes closed", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(
    setDoc(doc(db, "profiles/another-learner"), { displayName: "No access" }),
  );
});

test("Storage denies authenticated reads", async () => {
  const storage = testEnv.authenticatedContext("learner-1").storage();
  await assertFails(getBytes(ref(storage, "private/seed.txt")));
});

test("Storage denies authenticated uploads", async () => {
  const storage = testEnv.authenticatedContext("learner-1").storage();
  await assertFails(
    uploadBytes(ref(storage, "private/new.txt"), new Uint8Array([4, 5, 6])),
  );
});

test("Firestore denies unauthenticated writes", async () => {
  const db = testEnv.unauthenticatedContext().firestore();
  await assertFails(
    setDoc(doc(db, "profiles/anonymous"), { displayName: "Anonymous" }),
  );
});

test("Storage denies unauthenticated uploads", async () => {
  const storage = testEnv.unauthenticatedContext().storage();
  await assertFails(
    uploadBytes(ref(storage, "private/anonymous.txt"), new Uint8Array([7])),
  );
});

test("learner can read their own course progress", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertSucceeds(getDoc(doc(db, "users/learner-1/progress/course-1")));
});

test("learner can create valid progress only under their own UID", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertSucceeds(
    setDoc(
      doc(db, "users/learner-1/progress/course-2"),
      progress("learner-1", "course-2", ["lesson-1"]),
    ),
  );
  await assertFails(
    setDoc(
      doc(db, "users/another-learner/progress/course-2"),
      progress("learner-1", "course-2", ["lesson-1"]),
    ),
  );
});

test("learner cannot read another learner's progress", async () => {
  const db = testEnv.authenticatedContext("another-learner").firestore();
  await assertFails(getDoc(doc(db, "users/learner-1/progress/course-1")));
});

test("progress rejects mismatched identity and malformed fields", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(
    setDoc(
      doc(db, "users/learner-1/progress/course-3"),
      progress("another-learner", "course-3"),
    ),
  );
  await assertFails(
    setDoc(
      doc(db, "users/learner-1/progress/course-3"),
      { ...progress("learner-1", "course-3"), unexpected: true },
    ),
  );
});

test("progress updates cannot remove completed lesson IDs", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  const ownDoc = doc(db, "users/learner-1/progress/course-1");
  await assertFails(
    updateDoc(ownDoc, {
      completedLessonIds: [],
      completedAt: {},
      updatedAt: "2026-12-04T11:00:00.000Z",
    }),
  );
  await assertSucceeds(
    updateDoc(ownDoc, {
      completedLessonIds: ["lesson-1", "lesson-2"],
      completedAt: {
        "lesson-1": "2026-12-04T10:00:00.000Z",
        "lesson-2": "2026-12-04T11:00:00.000Z",
      },
      updatedAt: "2026-12-04T11:00:00.000Z",
    }),
  );
});

test("learners cannot delete progress records", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(
    deleteDoc(doc(db, "users/learner-1/progress/course-1")),
  );
});
