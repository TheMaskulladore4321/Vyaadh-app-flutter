"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const bcryptjs_1 = require("bcryptjs");
const index_1 = require("./index");
const schema_1 = require("./schema");
const CLIENT_ID = "00000000-0000-4000-8000-000000000001";
const WORKER_ID = "00000000-0000-4000-8000-000000000002";
const DEMO_PASSWORD = "Demo1234!";
async function seed() {
    const passwordHash = await (0, bcryptjs_1.hash)(DEMO_PASSWORD, 12);
    await index_1.db.insert(schema_1.users).values([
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
        target: schema_1.users.id,
        set: { passwordHash, updatedAt: new Date() },
    });
    await index_1.db.insert(schema_1.workerProfiles).values({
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
    await index_1.pool.end();
});
