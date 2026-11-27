"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.workerProfiles = void 0;
const pg_core_1 = require("drizzle-orm/pg-core");
const users_1 = require("./users");
exports.workerProfiles = (0, pg_core_1.pgTable)("worker_profiles", {
    userId: (0, pg_core_1.uuid)("user_id")
        .primaryKey()
        .references(() => users_1.users.id, { onDelete: "cascade" }),
    profession: (0, pg_core_1.varchar)("profession", {
        length: 100,
    }).notNull(),
    experience: (0, pg_core_1.integer)("experience").notNull(),
});
