
import {
  pgTable,
  uuid,
  text,
  varchar,
  doublePrecision,
  timestamp,
  index,
} from "drizzle-orm/pg-core";

import { users } from "./users";
import { taskStatusEnum } from "./enums";

export const tasks = pgTable(
  "tasks",
  {
    id: uuid("id").defaultRandom().primaryKey(),

    clientId: uuid("client_id")
      .notNull()
      .references(() => users.id),

    workerId: uuid("worker_id")
      .references(() => users.id),

    dateTime: timestamp("date_time", {
      withTimezone: true,
    }).notNull(),

    durationHours: doublePrecision("duration_hours").notNull(),

    location: text("location").notNull(),

    description: text("description").notNull(),

    profession: varchar("profession", {
      length: 100,
    }).notNull(),

    status: taskStatusEnum("status")
      .default("OPEN")
      .notNull(),

    createdAt: timestamp("created_at", {
      withTimezone: true,
    }).defaultNow().notNull(),

    updatedAt: timestamp("updated_at", {
      withTimezone: true,
    }).defaultNow().notNull(),
  },
  (table) => [
    index("tasks_status_idx").on(table.status),
    index("tasks_profession_idx").on(table.profession),
    index("tasks_date_time_idx").on(table.dateTime),
    index("tasks_client_id_idx").on(table.clientId),
    index("tasks_worker_id_idx").on(table.workerId),
  ],
);
