
import {
  pgTable,
  uuid,
  varchar,
  integer,
} from "drizzle-orm/pg-core";

import { users } from "./users";

export const workerProfiles = pgTable("worker_profiles", {
  userId: uuid("user_id")
    .primaryKey()
    .references(() => users.id, { onDelete: "cascade" }),

  profession: varchar("profession", {
    length: 100,
  }).notNull(),

  experience: integer("experience").notNull(),
});
