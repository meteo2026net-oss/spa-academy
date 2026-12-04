import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { initializeTestEnvironment, assertFails } from "@firebase/rules-unit-testing";
import { doc, getDoc, setDoc } from "firebase/firestore";
import { getBytes, ref, uploadBytes } from "firebase/storage";

const projectId = "demo-spa-academy";
let testEnv;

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
    await uploadBytes(
      ref(context.storage(), "private/seed.txt"),
      new Uint8Array([1, 2, 3]),
    );
  });
});

after(async () => {
  await testEnv?.cleanup();
});

test("Firestore denies authenticated reads", async () => {
  const db = testEnv.authenticatedContext("learner-1").firestore();
  await assertFails(getDoc(doc(db, "profiles/learner-1")));
});

test("Firestore denies authenticated writes", async () => {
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
