-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('SUPER_ADMIN', 'STAFF', 'PROVIDER');

-- CreateEnum
CREATE TYPE "StaffPermission" AS ENUM ('VIEW_DASHBOARD', 'MANAGE_JOBS', 'MANAGE_PROVIDERS', 'MANAGE_CUSTOMERS', 'MANAGE_REVIEWS', 'MANAGE_COMPLAINTS', 'VIEW_COMMISSIONS', 'VIEW_REPORTS', 'VIEW_AUDIT_LOG');

-- CreateEnum
CREATE TYPE "ProviderStatus" AS ENUM ('AVAILABLE', 'BUSY', 'SUSPENDED', 'REMOVED');

-- CreateEnum
CREATE TYPE "JobStatus" AS ENUM ('PENDING', 'ACTIVE', 'PROVIDER_COMPLETED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'BANK_TRANSFER');

-- CreateEnum
CREATE TYPE "CustomerPaymentStatus" AS ENUM ('AWAITING_VERIFICATION', 'RECEIVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "CommissionStatus" AS ENUM ('PENDING', 'OVERDUE', 'PENDING_VERIFICATION', 'ON_HOLD', 'PAID');

-- CreateEnum
CREATE TYPE "CommissionPaymentStatus" AS ENUM ('PENDING_VERIFICATION', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "PayoutStatus" AS ENUM ('ON_HOLD', 'PENDING', 'PAID');

-- CreateEnum
CREATE TYPE "AdjustmentTargetType" AS ENUM ('COMMISSION', 'PAYOUT');

-- CreateEnum
CREATE TYPE "AdjustmentDirection" AS ENUM ('INCREASE', 'DECREASE');

-- CreateEnum
CREATE TYPE "RefundStatus" AS ENUM ('REQUESTED', 'APPROVED', 'REJECTED', 'COMPLETED');

-- CreateEnum
CREATE TYPE "ComplaintParty" AS ENUM ('CUSTOMER', 'PROVIDER', 'ADMIN');

-- CreateEnum
CREATE TYPE "ComplaintStatus" AS ENUM ('OPEN', 'IN_REVIEW', 'RESOLVED');

-- CreateEnum
CREATE TYPE "SetOffMode" AS ENUM ('MANUAL');

-- CreateEnum
CREATE TYPE "NotificationChannel" AS ENUM ('IN_APP', 'WEB_PUSH', 'WHATSAPP_LINK', 'SMS');

-- CreateEnum
CREATE TYPE "NotificationType" AS ENUM ('JOB_ASSIGNED', 'JOB_REASSIGNED', 'JOB_CANCELLED', 'JOB_DECLINED', 'JOB_COUNTDOWN_FINISHED', 'JOB_CUSTOMER_CONFIRMED', 'JOB_CONFIRM_TIMEOUT', 'CUSTOMER_CONFIRM_TIMEOUT', 'COMMISSION_DUE_SOON', 'COMMISSION_DUE_TODAY', 'COMMISSION_OVERDUE', 'SLIP_SUBMITTED', 'SLIP_APPROVED', 'SLIP_REJECTED', 'CUSTOMER_SLIP_SUBMITTED', 'CUSTOMER_SLIP_VERIFIED', 'CUSTOMER_SLIP_REJECTED', 'PAYOUT_PAID', 'REFUND_UPDATE', 'NEW_REVIEW', 'NEW_COMPLAINT');

-- CreateEnum
CREATE TYPE "LanguageCode" AS ENUM ('EN', 'SI', 'TA');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "role" "UserRole" NOT NULL,
    "permissions" "StaffPermission"[] DEFAULT ARRAY[]::"StaffPermission"[],
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "totpEnabled" BOOLEAN NOT NULL DEFAULT false,
    "totpSecretEncrypted" TEXT,
    "failedLoginAttempts" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" TIMESTAMP(3),
    "lastLoginAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Category" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LocationDistrict" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LocationDistrict_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LocationCity" (
    "id" TEXT NOT NULL,
    "districtId" TEXT NOT NULL,
    "name" TEXT NOT NULL,

    CONSTRAINT "LocationCity_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Provider" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "nic" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "district" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "experienceYears" INTEGER NOT NULL DEFAULT 0,
    "profileImageUrl" TEXT,
    "bankName" TEXT NOT NULL,
    "bankAccountNo" TEXT NOT NULL,
    "bankAccountHolder" TEXT NOT NULL,
    "bankBranch" TEXT NOT NULL,
    "status" "ProviderStatus" NOT NULL DEFAULT 'AVAILABLE',
    "isOffDuty" BOOLEAN NOT NULL DEFAULT false,
    "overdueBlockOverride" BOOLEAN NOT NULL DEFAULT false,
    "overdueBlockOverrideReason" TEXT,
    "overdueBlockOverrideAt" TIMESTAMP(3),
    "suspendedAt" TIMESTAMP(3),
    "suspendReason" TEXT,
    "removedAt" TIMESTAMP(3),
    "removeReason" TEXT,
    "completedJobsCount" INTEGER NOT NULL DEFAULT 0,
    "freeJobsUsedCount" INTEGER NOT NULL DEFAULT 0,
    "declineCount" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Provider_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProviderCategory" (
    "providerId" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ProviderCategory_pkey" PRIMARY KEY ("providerId","categoryId")
);

-- CreateTable
CREATE TABLE "Customer" (
    "id" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "district" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "isFlagged" BOOLEAN NOT NULL DEFAULT false,
    "flagReason" TEXT,
    "flaggedAt" TIMESTAMP(3),
    "flaggedById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Customer_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Job" (
    "id" TEXT NOT NULL,
    "jobCode" TEXT NOT NULL,
    "customerId" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "createdById" TEXT NOT NULL,
    "status" "JobStatus" NOT NULL DEFAULT 'PENDING',
    "workDescription" TEXT NOT NULL,
    "customerName" TEXT NOT NULL,
    "customerPhone" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "district" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "expectedAmount" DECIMAL(14,2) NOT NULL,
    "providerAmount" DECIMAL(14,2),
    "customerAmount" DECIMAL(14,2),
    "finalAmount" DECIMAL(14,2),
    "tipAmount" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "isAmountFlagged" BOOLEAN NOT NULL DEFAULT false,
    "amountFlagReason" TEXT,
    "paymentMethod" "PaymentMethod",
    "paymentStatus" "CustomerPaymentStatus",
    "isFreeJob" BOOLEAN NOT NULL DEFAULT false,
    "commissionRateSnapshot" DECIMAL(5,4),
    "commissionAmountSnapshot" DECIMAL(14,2),
    "providerNetSnapshot" DECIMAL(14,2),
    "assignedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "confirmDueAt" TIMESTAMP(3),
    "confirmedAt" TIMESTAMP(3),
    "completeEnabledAt" TIMESTAMP(3),
    "providerCompletedAt" TIMESTAMP(3),
    "customerConfirmDueAt" TIMESTAMP(3),
    "completedAt" TIMESTAMP(3),
    "declinedAt" TIMESTAMP(3),
    "declineReason" TEXT,
    "cancelledAt" TIMESTAMP(3),
    "cancelReason" TEXT,
    "unlockedEarlyAt" TIMESTAMP(3),
    "unlockedEarlyReason" TEXT,
    "unlockedEarlyById" TEXT,
    "confirmedOnBehalfAt" TIMESTAMP(3),
    "confirmedOnBehalfReason" TEXT,
    "confirmedOnBehalfById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Job_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "JobEditHistory" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "fieldName" TEXT NOT NULL,
    "oldValue" TEXT,
    "newValue" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "editedByRole" TEXT NOT NULL,
    "editedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "JobEditHistory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QRCode" (
    "id" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT false,
    "lastActivatedAt" TIMESTAMP(3),
    "lastDeactivatedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "QRCode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "JobConfirmToken" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "usedAt" TIMESTAMP(3),
    "invalidatedAt" TIMESTAMP(3),
    "ipUsed" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "JobConfirmToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CustomerPayment" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "tipAmount" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "referenceNo" TEXT NOT NULL,
    "imageHash" TEXT NOT NULL,
    "slipUrl" TEXT NOT NULL,
    "paidDate" TIMESTAMP(3) NOT NULL,
    "status" "CustomerPaymentStatus" NOT NULL DEFAULT 'AWAITING_VERIFICATION',
    "isDuplicateFlag" BOOLEAN NOT NULL DEFAULT false,
    "duplicateNote" TEXT,
    "verifiedById" TEXT,
    "verifiedAt" TIMESTAMP(3),
    "rejectReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CustomerPayment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Commission" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "isFreeJob" BOOLEAN NOT NULL DEFAULT false,
    "rateApplied" DECIMAL(5,4) NOT NULL,
    "originalAmount" DECIMAL(14,2) NOT NULL,
    "adjustedAmount" DECIMAL(14,2) NOT NULL,
    "paidAmount" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "outstandingAmount" DECIMAL(14,2) NOT NULL,
    "dueDate" TIMESTAMP(3) NOT NULL,
    "status" "CommissionStatus" NOT NULL DEFAULT 'PENDING',
    "isOverdue" BOOLEAN NOT NULL DEFAULT false,
    "overdueSince" TIMESTAMP(3),
    "holdReason" TEXT,
    "paidAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Commission_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CommissionPayment" (
    "id" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "slipUrl" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "referenceNo" TEXT NOT NULL,
    "imageHash" TEXT NOT NULL,
    "paidDate" TIMESTAMP(3) NOT NULL,
    "status" "CommissionPaymentStatus" NOT NULL DEFAULT 'PENDING_VERIFICATION',
    "isDuplicateFlag" BOOLEAN NOT NULL DEFAULT false,
    "duplicateNote" TEXT,
    "notes" TEXT,
    "reviewedById" TEXT,
    "reviewedAt" TIMESTAMP(3),
    "rejectReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CommissionPayment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CommissionPaymentAllocation" (
    "id" TEXT NOT NULL,
    "commissionPaymentId" TEXT NOT NULL,
    "commissionId" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CommissionPaymentAllocation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Payout" (
    "id" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "grossAmount" DECIMAL(14,2) NOT NULL,
    "tipIncluded" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "commissionDeducted" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "originalAmount" DECIMAL(14,2) NOT NULL,
    "adjustedAmount" DECIMAL(14,2) NOT NULL,
    "paidAmount" DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    "outstandingAmount" DECIMAL(14,2) NOT NULL,
    "status" "PayoutStatus" NOT NULL DEFAULT 'ON_HOLD',
    "holdReason" TEXT,
    "dueDate" TIMESTAMP(3) NOT NULL,
    "paidAt" TIMESTAMP(3),
    "notes" TEXT,
    "slipUrl" TEXT,
    "referenceNo" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Payout_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PayoutPayment" (
    "id" TEXT NOT NULL,
    "payoutId" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "slipUrl" TEXT NOT NULL,
    "referenceNo" TEXT NOT NULL,
    "imageHash" TEXT,
    "paidAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "paidById" TEXT NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PayoutPayment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Adjustment" (
    "id" TEXT NOT NULL,
    "targetType" "AdjustmentTargetType" NOT NULL,
    "commissionId" TEXT,
    "payoutId" TEXT,
    "direction" "AdjustmentDirection" NOT NULL,
    "originalAmount" DECIMAL(14,2) NOT NULL,
    "deltaAmount" DECIMAL(14,2) NOT NULL,
    "adjustedAmount" DECIMAL(14,2) NOT NULL,
    "reason" TEXT NOT NULL,
    "adjustedById" TEXT NOT NULL,
    "adjustedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Adjustment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SetOff" (
    "id" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "totalAmount" DECIMAL(14,2) NOT NULL,
    "notes" TEXT,
    "confirmedById" TEXT NOT NULL,
    "confirmedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "SetOff_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SetOffAllocation" (
    "id" TEXT NOT NULL,
    "setOffId" TEXT NOT NULL,
    "commissionId" TEXT,
    "payoutId" TEXT,
    "amount" DECIMAL(14,2) NOT NULL,

    CONSTRAINT "SetOffAllocation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Refund" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "customerPaymentId" TEXT,
    "providerId" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "reason" TEXT NOT NULL,
    "status" "RefundStatus" NOT NULL DEFAULT 'REQUESTED',
    "requestedById" TEXT NOT NULL,
    "approvedById" TEXT,
    "approvedAt" TIMESTAMP(3),
    "rejectReason" TEXT,
    "refundSlipUrl" TEXT,
    "refundReferenceNo" TEXT,
    "completedAt" TIMESTAMP(3),
    "commissionRecalcNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Refund_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Review" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "customerId" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "wouldRecommend" BOOLEAN NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Review_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Complaint" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "raisedByRole" "ComplaintParty" NOT NULL,
    "customerId" TEXT,
    "providerId" TEXT,
    "createdByUserId" TEXT,
    "subject" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "status" "ComplaintStatus" NOT NULL DEFAULT 'OPEN',
    "attachments" JSONB,
    "notes" TEXT,
    "resolution" TEXT,
    "resolvedById" TEXT,
    "resolvedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Complaint_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Setting" (
    "id" TEXT NOT NULL DEFAULT 'default',
    "cashCommissionRate" DECIMAL(5,4) NOT NULL DEFAULT 0.1000,
    "bankCommissionRate" DECIMAL(5,4) NOT NULL DEFAULT 0.1000,
    "freeJobsCount" INTEGER NOT NULL DEFAULT 5,
    "commissionGraceDays" INTEGER NOT NULL DEFAULT 2,
    "payoutDueDays" INTEGER NOT NULL DEFAULT 2,
    "holdPayoutUntilCustomerSlipVerified" BOOLEAN NOT NULL DEFAULT true,
    "setOffMode" "SetOffMode" NOT NULL DEFAULT 'MANUAL',
    "jobMinWorkMinutes" INTEGER NOT NULL DEFAULT 30,
    "confirmTimeoutMinutes" INTEGER NOT NULL DEFAULT 10,
    "customerConfirmTimeoutHours" INTEGER NOT NULL DEFAULT 24,
    "overdueBlockDays" INTEGER NOT NULL DEFAULT 7,
    "autoSuspendOverdue" BOOLEAN NOT NULL DEFAULT false,
    "reminderSchedule" JSONB NOT NULL,
    "notificationChannels" JSONB NOT NULL,
    "adminBankName" TEXT NOT NULL DEFAULT '',
    "adminBankAccountNo" TEXT NOT NULL DEFAULT '',
    "adminBankAccountHolder" TEXT NOT NULL DEFAULT '',
    "adminBankBranch" TEXT NOT NULL DEFAULT '',
    "adminWhatsAppNumber" TEXT NOT NULL DEFAULT '',
    "supportContactEmail" TEXT NOT NULL DEFAULT '',
    "supportContactPhone" TEXT NOT NULL DEFAULT '',
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Setting_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Notification" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "role" "UserRole",
    "providerId" TEXT,
    "jobId" TEXT,
    "type" "NotificationType" NOT NULL,
    "channel" "NotificationChannel" NOT NULL DEFAULT 'IN_APP',
    "title" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "payload" JSONB,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "readAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Notification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PushSubscription" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "endpoint" TEXT NOT NULL,
    "p256dh" TEXT NOT NULL,
    "auth" TEXT NOT NULL,
    "userAgent" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PushSubscription_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" TEXT NOT NULL,
    "actorUserId" TEXT,
    "actorRole" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" TEXT NOT NULL,
    "beforeData" JSONB,
    "afterData" JSONB,
    "reason" TEXT,
    "ipAddress" TEXT,
    "userAgent" TEXT,
    "requestId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "IdempotencyKey" (
    "id" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "scope" TEXT NOT NULL,
    "userId" TEXT,
    "requestHash" TEXT,
    "responseStatus" INTEGER,
    "responseBody" JSONB,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "IdempotencyKey_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "User_role_isActive_idx" ON "User"("role", "isActive");

-- CreateIndex
CREATE UNIQUE INDEX "Category_name_key" ON "Category"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Category_slug_key" ON "Category"("slug");

-- CreateIndex
CREATE INDEX "Category_isActive_sortOrder_idx" ON "Category"("isActive", "sortOrder");

-- CreateIndex
CREATE UNIQUE INDEX "LocationDistrict_name_key" ON "LocationDistrict"("name");

-- CreateIndex
CREATE UNIQUE INDEX "LocationDistrict_code_key" ON "LocationDistrict"("code");

-- CreateIndex
CREATE INDEX "LocationCity_name_idx" ON "LocationCity"("name");

-- CreateIndex
CREATE UNIQUE INDEX "LocationCity_districtId_name_key" ON "LocationCity"("districtId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "Provider_userId_key" ON "Provider"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Provider_phone_key" ON "Provider"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "Provider_nic_key" ON "Provider"("nic");

-- CreateIndex
CREATE INDEX "Provider_phone_idx" ON "Provider"("phone");

-- CreateIndex
CREATE INDEX "Provider_district_city_idx" ON "Provider"("district", "city");

-- CreateIndex
CREATE INDEX "Provider_status_isOffDuty_idx" ON "Provider"("status", "isOffDuty");

-- CreateIndex
CREATE INDEX "Provider_createdAt_idx" ON "Provider"("createdAt");

-- CreateIndex
CREATE INDEX "ProviderCategory_categoryId_idx" ON "ProviderCategory"("categoryId");

-- CreateIndex
CREATE UNIQUE INDEX "Customer_phone_key" ON "Customer"("phone");

-- CreateIndex
CREATE INDEX "Customer_phone_idx" ON "Customer"("phone");

-- CreateIndex
CREATE INDEX "Customer_district_city_idx" ON "Customer"("district", "city");

-- CreateIndex
CREATE INDEX "Customer_isFlagged_idx" ON "Customer"("isFlagged");

-- CreateIndex
CREATE INDEX "Customer_createdAt_idx" ON "Customer"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Job_jobCode_key" ON "Job"("jobCode");

-- CreateIndex
CREATE INDEX "Job_status_idx" ON "Job"("status");

-- CreateIndex
CREATE INDEX "Job_providerId_status_idx" ON "Job"("providerId", "status");

-- CreateIndex
CREATE INDEX "Job_customerId_idx" ON "Job"("customerId");

-- CreateIndex
CREATE INDEX "Job_categoryId_idx" ON "Job"("categoryId");

-- CreateIndex
CREATE INDEX "Job_district_city_idx" ON "Job"("district", "city");

-- CreateIndex
CREATE INDEX "Job_paymentMethod_paymentStatus_idx" ON "Job"("paymentMethod", "paymentStatus");

-- CreateIndex
CREATE INDEX "Job_isAmountFlagged_idx" ON "Job"("isAmountFlagged");

-- CreateIndex
CREATE INDEX "Job_isFreeJob_idx" ON "Job"("isFreeJob");

-- CreateIndex
CREATE INDEX "Job_createdAt_idx" ON "Job"("createdAt");

-- CreateIndex
CREATE INDEX "Job_completedAt_idx" ON "Job"("completedAt");

-- CreateIndex
CREATE INDEX "Job_customerPhone_idx" ON "Job"("customerPhone");

-- CreateIndex
CREATE INDEX "JobEditHistory_jobId_createdAt_idx" ON "JobEditHistory"("jobId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "QRCode_providerId_key" ON "QRCode"("providerId");

-- CreateIndex
CREATE UNIQUE INDEX "QRCode_code_key" ON "QRCode"("code");

-- CreateIndex
CREATE INDEX "QRCode_code_isActive_idx" ON "QRCode"("code", "isActive");

-- CreateIndex
CREATE UNIQUE INDEX "JobConfirmToken_tokenHash_key" ON "JobConfirmToken"("tokenHash");

-- CreateIndex
CREATE INDEX "JobConfirmToken_jobId_idx" ON "JobConfirmToken"("jobId");

-- CreateIndex
CREATE INDEX "JobConfirmToken_expiresAt_idx" ON "JobConfirmToken"("expiresAt");

-- CreateIndex
CREATE INDEX "CustomerPayment_jobId_idx" ON "CustomerPayment"("jobId");

-- CreateIndex
CREATE INDEX "CustomerPayment_status_idx" ON "CustomerPayment"("status");

-- CreateIndex
CREATE INDEX "CustomerPayment_referenceNo_idx" ON "CustomerPayment"("referenceNo");

-- CreateIndex
CREATE INDEX "CustomerPayment_imageHash_idx" ON "CustomerPayment"("imageHash");

-- CreateIndex
CREATE INDEX "CustomerPayment_paidDate_idx" ON "CustomerPayment"("paidDate");

-- CreateIndex
CREATE INDEX "CustomerPayment_createdAt_idx" ON "CustomerPayment"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Commission_jobId_key" ON "Commission"("jobId");

-- CreateIndex
CREATE INDEX "Commission_providerId_status_idx" ON "Commission"("providerId", "status");

-- CreateIndex
CREATE INDEX "Commission_status_isOverdue_idx" ON "Commission"("status", "isOverdue");

-- CreateIndex
CREATE INDEX "Commission_dueDate_idx" ON "Commission"("dueDate");

-- CreateIndex
CREATE INDEX "Commission_isFreeJob_idx" ON "Commission"("isFreeJob");

-- CreateIndex
CREATE INDEX "Commission_createdAt_idx" ON "Commission"("createdAt");

-- CreateIndex
CREATE INDEX "CommissionPayment_providerId_status_idx" ON "CommissionPayment"("providerId", "status");

-- CreateIndex
CREATE INDEX "CommissionPayment_status_idx" ON "CommissionPayment"("status");

-- CreateIndex
CREATE INDEX "CommissionPayment_referenceNo_idx" ON "CommissionPayment"("referenceNo");

-- CreateIndex
CREATE INDEX "CommissionPayment_imageHash_idx" ON "CommissionPayment"("imageHash");

-- CreateIndex
CREATE INDEX "CommissionPayment_paidDate_idx" ON "CommissionPayment"("paidDate");

-- CreateIndex
CREATE INDEX "CommissionPayment_createdAt_idx" ON "CommissionPayment"("createdAt");

-- CreateIndex
CREATE INDEX "CommissionPaymentAllocation_commissionId_idx" ON "CommissionPaymentAllocation"("commissionId");

-- CreateIndex
CREATE UNIQUE INDEX "CommissionPaymentAllocation_commissionPaymentId_commissionI_key" ON "CommissionPaymentAllocation"("commissionPaymentId", "commissionId");

-- CreateIndex
CREATE UNIQUE INDEX "Payout_jobId_key" ON "Payout"("jobId");

-- CreateIndex
CREATE INDEX "Payout_providerId_status_idx" ON "Payout"("providerId", "status");

-- CreateIndex
CREATE INDEX "Payout_status_idx" ON "Payout"("status");

-- CreateIndex
CREATE INDEX "Payout_dueDate_idx" ON "Payout"("dueDate");

-- CreateIndex
CREATE INDEX "Payout_referenceNo_idx" ON "Payout"("referenceNo");

-- CreateIndex
CREATE INDEX "Payout_createdAt_idx" ON "Payout"("createdAt");

-- CreateIndex
CREATE INDEX "PayoutPayment_payoutId_idx" ON "PayoutPayment"("payoutId");

-- CreateIndex
CREATE INDEX "PayoutPayment_referenceNo_idx" ON "PayoutPayment"("referenceNo");

-- CreateIndex
CREATE INDEX "PayoutPayment_paidAt_idx" ON "PayoutPayment"("paidAt");

-- CreateIndex
CREATE INDEX "Adjustment_targetType_adjustedAt_idx" ON "Adjustment"("targetType", "adjustedAt");

-- CreateIndex
CREATE INDEX "Adjustment_commissionId_idx" ON "Adjustment"("commissionId");

-- CreateIndex
CREATE INDEX "Adjustment_payoutId_idx" ON "Adjustment"("payoutId");

-- CreateIndex
CREATE INDEX "SetOff_providerId_confirmedAt_idx" ON "SetOff"("providerId", "confirmedAt");

-- CreateIndex
CREATE INDEX "SetOffAllocation_setOffId_idx" ON "SetOffAllocation"("setOffId");

-- CreateIndex
CREATE INDEX "SetOffAllocation_commissionId_idx" ON "SetOffAllocation"("commissionId");

-- CreateIndex
CREATE INDEX "SetOffAllocation_payoutId_idx" ON "SetOffAllocation"("payoutId");

-- CreateIndex
CREATE INDEX "Refund_jobId_idx" ON "Refund"("jobId");

-- CreateIndex
CREATE INDEX "Refund_providerId_status_idx" ON "Refund"("providerId", "status");

-- CreateIndex
CREATE INDEX "Refund_status_idx" ON "Refund"("status");

-- CreateIndex
CREATE INDEX "Refund_refundReferenceNo_idx" ON "Refund"("refundReferenceNo");

-- CreateIndex
CREATE INDEX "Refund_createdAt_idx" ON "Refund"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Review_jobId_key" ON "Review"("jobId");

-- CreateIndex
CREATE INDEX "Review_providerId_rating_idx" ON "Review"("providerId", "rating");

-- CreateIndex
CREATE INDEX "Review_rating_idx" ON "Review"("rating");

-- CreateIndex
CREATE INDEX "Review_createdAt_idx" ON "Review"("createdAt");

-- CreateIndex
CREATE INDEX "Complaint_jobId_idx" ON "Complaint"("jobId");

-- CreateIndex
CREATE INDEX "Complaint_status_idx" ON "Complaint"("status");

-- CreateIndex
CREATE INDEX "Complaint_providerId_idx" ON "Complaint"("providerId");

-- CreateIndex
CREATE INDEX "Complaint_createdAt_idx" ON "Complaint"("createdAt");

-- CreateIndex
CREATE INDEX "Notification_userId_isRead_createdAt_idx" ON "Notification"("userId", "isRead", "createdAt");

-- CreateIndex
CREATE INDEX "Notification_role_isRead_createdAt_idx" ON "Notification"("role", "isRead", "createdAt");

-- CreateIndex
CREATE INDEX "Notification_providerId_isRead_createdAt_idx" ON "Notification"("providerId", "isRead", "createdAt");

-- CreateIndex
CREATE INDEX "Notification_type_idx" ON "Notification"("type");

-- CreateIndex
CREATE UNIQUE INDEX "PushSubscription_endpoint_key" ON "PushSubscription"("endpoint");

-- CreateIndex
CREATE INDEX "PushSubscription_userId_isActive_idx" ON "PushSubscription"("userId", "isActive");

-- CreateIndex
CREATE INDEX "AuditLog_entityType_entityId_idx" ON "AuditLog"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "AuditLog_actorUserId_idx" ON "AuditLog"("actorUserId");

-- CreateIndex
CREATE INDEX "AuditLog_action_idx" ON "AuditLog"("action");

-- CreateIndex
CREATE INDEX "AuditLog_createdAt_idx" ON "AuditLog"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "IdempotencyKey_key_key" ON "IdempotencyKey"("key");

-- CreateIndex
CREATE INDEX "IdempotencyKey_scope_expiresAt_idx" ON "IdempotencyKey"("scope", "expiresAt");

-- CreateIndex
CREATE INDEX "IdempotencyKey_expiresAt_idx" ON "IdempotencyKey"("expiresAt");

-- AddForeignKey
ALTER TABLE "LocationCity" ADD CONSTRAINT "LocationCity_districtId_fkey" FOREIGN KEY ("districtId") REFERENCES "LocationDistrict"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Provider" ADD CONSTRAINT "Provider_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProviderCategory" ADD CONSTRAINT "ProviderCategory_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProviderCategory" ADD CONSTRAINT "ProviderCategory_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Customer" ADD CONSTRAINT "Customer_flaggedById_fkey" FOREIGN KEY ("flaggedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_unlockedEarlyById_fkey" FOREIGN KEY ("unlockedEarlyById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Job" ADD CONSTRAINT "Job_confirmedOnBehalfById_fkey" FOREIGN KEY ("confirmedOnBehalfById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JobEditHistory" ADD CONSTRAINT "JobEditHistory_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JobEditHistory" ADD CONSTRAINT "JobEditHistory_editedByUserId_fkey" FOREIGN KEY ("editedByUserId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QRCode" ADD CONSTRAINT "QRCode_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JobConfirmToken" ADD CONSTRAINT "JobConfirmToken_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CustomerPayment" ADD CONSTRAINT "CustomerPayment_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CustomerPayment" ADD CONSTRAINT "CustomerPayment_verifiedById_fkey" FOREIGN KEY ("verifiedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Commission" ADD CONSTRAINT "Commission_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Commission" ADD CONSTRAINT "Commission_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CommissionPayment" ADD CONSTRAINT "CommissionPayment_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CommissionPayment" ADD CONSTRAINT "CommissionPayment_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CommissionPaymentAllocation" ADD CONSTRAINT "CommissionPaymentAllocation_commissionPaymentId_fkey" FOREIGN KEY ("commissionPaymentId") REFERENCES "CommissionPayment"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CommissionPaymentAllocation" ADD CONSTRAINT "CommissionPaymentAllocation_commissionId_fkey" FOREIGN KEY ("commissionId") REFERENCES "Commission"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Payout" ADD CONSTRAINT "Payout_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Payout" ADD CONSTRAINT "Payout_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PayoutPayment" ADD CONSTRAINT "PayoutPayment_payoutId_fkey" FOREIGN KEY ("payoutId") REFERENCES "Payout"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PayoutPayment" ADD CONSTRAINT "PayoutPayment_paidById_fkey" FOREIGN KEY ("paidById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Adjustment" ADD CONSTRAINT "Adjustment_commissionId_fkey" FOREIGN KEY ("commissionId") REFERENCES "Commission"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Adjustment" ADD CONSTRAINT "Adjustment_payoutId_fkey" FOREIGN KEY ("payoutId") REFERENCES "Payout"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Adjustment" ADD CONSTRAINT "Adjustment_adjustedById_fkey" FOREIGN KEY ("adjustedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SetOff" ADD CONSTRAINT "SetOff_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SetOff" ADD CONSTRAINT "SetOff_confirmedById_fkey" FOREIGN KEY ("confirmedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SetOffAllocation" ADD CONSTRAINT "SetOffAllocation_setOffId_fkey" FOREIGN KEY ("setOffId") REFERENCES "SetOff"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SetOffAllocation" ADD CONSTRAINT "SetOffAllocation_commissionId_fkey" FOREIGN KEY ("commissionId") REFERENCES "Commission"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SetOffAllocation" ADD CONSTRAINT "SetOffAllocation_payoutId_fkey" FOREIGN KEY ("payoutId") REFERENCES "Payout"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_customerPaymentId_fkey" FOREIGN KEY ("customerPaymentId") REFERENCES "CustomerPayment"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_approvedById_fkey" FOREIGN KEY ("approvedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Review" ADD CONSTRAINT "Review_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Review" ADD CONSTRAINT "Review_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Review" ADD CONSTRAINT "Review_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Complaint" ADD CONSTRAINT "Complaint_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Complaint" ADD CONSTRAINT "Complaint_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Complaint" ADD CONSTRAINT "Complaint_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Complaint" ADD CONSTRAINT "Complaint_createdByUserId_fkey" FOREIGN KEY ("createdByUserId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Complaint" ADD CONSTRAINT "Complaint_resolvedById_fkey" FOREIGN KEY ("resolvedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Notification" ADD CONSTRAINT "Notification_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Notification" ADD CONSTRAINT "Notification_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "Provider"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Notification" ADD CONSTRAINT "Notification_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PushSubscription" ADD CONSTRAINT "PushSubscription_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_actorUserId_fkey" FOREIGN KEY ("actorUserId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "IdempotencyKey" ADD CONSTRAINT "IdempotencyKey_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

