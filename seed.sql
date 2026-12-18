-- HELP ME LK seed (idempotent)
-- Run AFTER Prisma schema is pushed:  psql "$DATABASE_URL" -f seed.sql
-- Temporary admin login: admin@helpmelk.lk / Admin@12345  (CHANGE after first login)

BEGIN;

-- 1) Settings: 10% commission (cash + bank), first 5 jobs free, 3-day grace
INSERT INTO "Setting" (
  "id", "cashCommissionRate", "bankCommissionRate", "freeJobsCount",
  "commissionGraceDays", "payoutDueDays", "holdPayoutUntilCustomerSlipVerified",
  "setOffMode", "jobMinWorkMinutes", "confirmTimeoutMinutes",
  "customerConfirmTimeoutHours", "overdueBlockDays", "autoSuspendOverdue",
  "reminderSchedule", "notificationChannels",
  "adminBankName", "adminBankAccountNo", "adminBankAccountHolder", "adminBankBranch",
  "adminWhatsAppNumber", "supportContactEmail", "supportContactPhone", "updatedAt"
) VALUES (
  'default', 0.1000, 0.1000, 5,
  3, 2, true,
  'MANUAL', 30, 10,
  24, 7, false,
  '{"beforeDueDays":[1],"onDueDay":true,"dailyAfterDue":true}'::jsonb,
  '{"inApp":true,"webPush":true,"whatsappLink":true,"smsAdapter":false}'::jsonb,
  'BOC', '00950009081', 'J.A.I.P JAYASINHGHA', '',
  '0763887385', 'admin@helpmelk.lk', '0763887385', now()
)
ON CONFLICT ("id") DO UPDATE SET
  "cashCommissionRate" = EXCLUDED."cashCommissionRate",
  "bankCommissionRate" = EXCLUDED."bankCommissionRate",
  "freeJobsCount" = EXCLUDED."freeJobsCount",
  "commissionGraceDays" = EXCLUDED."commissionGraceDays",
  "adminBankName" = EXCLUDED."adminBankName",
  "adminBankAccountNo" = EXCLUDED."adminBankAccountNo",
  "adminBankAccountHolder" = EXCLUDED."adminBankAccountHolder",
  "adminBankBranch" = EXCLUDED."adminBankBranch",
  "adminWhatsAppNumber" = EXCLUDED."adminWhatsAppNumber",
  "updatedAt" = now();

-- 2) Admin user (bcrypt cost 12 hash of temporary password Admin@12345)
INSERT INTO "User" (
  "id", "email", "name", "passwordHash", "role", "permissions",
  "isActive", "totpEnabled", "failedLoginAttempts", "createdAt", "updatedAt"
) VALUES (
  'seed_admin_001', 'admin@helpmelk.lk', 'Super Admin',
  '$2b$12$I07p3sY9L0zFhjoiJoeedOngujbzUX4MiH/g66zP5TYg4h77KJaEm',
  'SUPER_ADMIN', '{}'::"StaffPermission"[], true, false, 0, now(), now()
)
ON CONFLICT ("email") DO NOTHING;

-- 3) 12 form categories
INSERT INTO "Category" ("id", "name", "slug", "isActive", "sortOrder", "createdAt", "updatedAt") VALUES
  ('seed_cat_plumber',        'Plumber',        'plumber',        true, 1,  now(), now()),
  ('seed_cat_electrician',    'Electrician',    'electrician',    true, 2,  now(), now()),
  ('seed_cat_carpenter',      'Carpenter',      'carpenter',      true, 3,  now(), now()),
  ('seed_cat_painter',        'Painter',        'painter',        true, 4,  now(), now()),
  ('seed_cat_mason',          'Mason',          'mason',          true, 5,  now(), now()),
  ('seed_cat_ac_technician',  'AC Technician',  'ac-technician',  true, 6,  now(), now()),
  ('seed_cat_cctv_technician','CCTV Technician','cctv-technician',true, 7,  now(), now()),
  ('seed_cat_welder',         'Welder',         'welder',         true, 8,  now(), now()),
  ('seed_cat_tile_worker',    'Tile Worker',    'tile-worker',    true, 9,  now(), now()),
  ('seed_cat_cleaner',        'Cleaner',        'cleaner',        true, 10, now(), now()),
  ('seed_cat_gardener',       'Gardener',       'gardener',       true, 11, now(), now()),
  ('seed_cat_mechanic',       'Mechanic',       'mechanic',       true, 12, now(), now())
ON CONFLICT ("slug") DO UPDATE SET
  "name" = EXCLUDED."name", "isActive" = true,
  "sortOrder" = EXCLUDED."sortOrder", "updatedAt" = now();

-- 4) 25 districts
INSERT INTO "LocationDistrict" ("id", "name", "createdAt") VALUES
  ('seed_dist_ampara',       'Ampara',       now()),
  ('seed_dist_anuradhapura', 'Anuradhapura', now()),
  ('seed_dist_badulla',      'Badulla',      now()),
  ('seed_dist_batticaloa',   'Batticaloa',   now()),
  ('seed_dist_colombo',      'Colombo',      now()),
  ('seed_dist_galle',        'Galle',        now()),
  ('seed_dist_gampaha',      'Gampaha',      now()),
  ('seed_dist_hambantota',   'Hambantota',   now()),
  ('seed_dist_jaffna',       'Jaffna',       now()),
  ('seed_dist_kalutara',     'Kalutara',     now()),
  ('seed_dist_kandy',        'Kandy',        now()),
  ('seed_dist_kegalle',      'Kegalle',      now()),
  ('seed_dist_kilinochchi',  'Kilinochchi',  now()),
  ('seed_dist_kurunegala',   'Kurunegala',   now()),
  ('seed_dist_mannar',       'Mannar',       now()),
  ('seed_dist_matale',       'Matale',       now()),
  ('seed_dist_matara',       'Matara',       now()),
  ('seed_dist_monaragala',   'Monaragala',   now()),
  ('seed_dist_mullaitivu',   'Mullaitivu',   now()),
  ('seed_dist_nuwara_eliya', 'Nuwara Eliya', now()),
  ('seed_dist_polonnaruwa',  'Polonnaruwa',  now()),
  ('seed_dist_puttalam',     'Puttalam',     now()),
  ('seed_dist_ratnapura',    'Ratnapura',    now()),
  ('seed_dist_trincomalee',  'Trincomalee',  now()),
  ('seed_dist_vavuniya',     'Vavuniya',     now())
ON CONFLICT ("name") DO NOTHING;

COMMIT;
