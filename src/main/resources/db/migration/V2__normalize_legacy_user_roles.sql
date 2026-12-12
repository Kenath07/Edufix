-- V2: normalize legacy short role values in users.role to the canonical
-- UserRole enum names that the application code expects.
--
-- Historical demo databases were created with short uppercase values
-- (ADMIN / SYSADMIN / SUPPORT) instead of the enum names
-- (ADMINISTRATIVE_STAFF / SYSTEM_ADMINISTRATOR / SUPPORT_STAFF).
-- Hibernate EnumType.STRING cannot map the short values, so those
-- accounts fail to sign in (login error) even though the rows look fine.
--
-- This migration only rewrites the role text in existing rows. It never
-- inserts, deletes, or renames account rows, and it does not touch any
-- other column. Rows whose role is already canonical are unchanged.
--
-- Note on column size: users.role is varchar(20) in V1, but
-- ADMINISTRATIVE_STAFF is 21 characters. MySQL would truncate it to a
-- value the enum cannot read. The column is widened first, so no data
-- is lost and no truncated half-name can appear.

ALTER TABLE `users`
  MODIFY COLUMN `role` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL;

UPDATE `users` SET `role` = 'ADMINISTRATIVE_STAFF' WHERE `role` = 'ADMIN';
UPDATE `users` SET `role` = 'SYSTEM_ADMINISTRATOR' WHERE `role` = 'SYSADMIN';
UPDATE `users` SET `role` = 'SUPPORT_STAFF'        WHERE `role` = 'SUPPORT';
