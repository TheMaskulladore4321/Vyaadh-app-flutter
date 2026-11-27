import { hash } from "bcryptjs";
import { eq } from "drizzle-orm";
import { db, pool } from "./index";
import { users, workerProfiles } from "./schema";

const CLIENT_ID = "00000000-0000-4000-8000-000000000001";
const WORKER_ID = "00000000-0000-4000-8000-000000000002";
const DEMO_PASSWORD = "Demo1234!";

async function seed() {
  const passwordHash = await hash(DEMO_PASSWORD, 12);

  await db.insert(users).values([
    {
      id: CLIENT_ID,
      phoneNumber: "+910000000001",
      name: "Demo Client",
      passwordHash,
      role: "CLIENT",
      location: "Demo location",
    },
    {
      id: WORKER_ID,
      phoneNumber: "+910000000002",
      name: "Demo Worker",
      passwordHash,
      role: "WORKER",
      location: "Demo location",
    },
  ]).onConflictDoUpdate({
    target: users.id,
    set: { passwordHash, updatedAt: new Date() },
  });

  await db.insert(workerProfiles).values({
    userId: WORKER_ID,
    profession: "Electrician",
    experience: 2,
  }).onConflictDoNothing();

  console.log("Demo accounts seeded. Password for both: " + DEMO_PASSWORD);
}

seed()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await pool.end();
  });
