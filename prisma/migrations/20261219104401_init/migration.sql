-- CreateEnum
CREATE TYPE "MemberRole" AS ENUM ('ADMIN', 'VETERINARIAN', 'RECEPTIONIST');

-- CreateEnum
CREATE TYPE "IdentityDocument" AS ENUM ('DNI', 'CUIT', 'CUIL', 'PASSPORT');

-- CreateEnum
CREATE TYPE "PetSex" AS ENUM ('FEMALE', 'MALE', 'UNKNOWN');

-- CreateEnum
CREATE TYPE "RecordKind" AS ENUM ('CONSULTATION', 'SURGERY', 'VACCINATION', 'TREATMENT', 'WEIGHING', 'OTHER');

-- CreateEnum
CREATE TYPE "AppointmentStatus" AS ENUM ('SCHEDULED', 'CONFIRMED', 'COMPLETED', 'CANCELLED', 'NO_SHOW');

-- CreateEnum
CREATE TYPE "StockUnit" AS ENUM ('UNIT', 'GRAM', 'MILLILITER');

-- CreateEnum
CREATE TYPE "MovementKind" AS ENUM ('RECEIPT', 'ADJUSTMENT', 'CONSUMPTION', 'SALE', 'REVERSAL', 'LOSS');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'CARD', 'BANK_TRANSFER', 'DIGITAL_WALLET', 'OTHER');

-- CreateEnum
CREATE TYPE "PaymentKind" AS ENUM ('COLLECTION', 'REFUND');

-- CreateEnum
CREATE TYPE "FiscalEnvironment" AS ENUM ('TEST', 'PRODUCTION');

-- CreateEnum
CREATE TYPE "FiscalStatus" AS ENUM ('PENDING', 'UNDER_REVIEW', 'ISSUED', 'REJECTED');

-- CreateEnum
CREATE TYPE "VoucherType" AS ENUM ('INVOICE_A', 'INVOICE_B', 'INVOICE_C', 'CREDIT_NOTE_A', 'CREDIT_NOTE_B', 'CREDIT_NOTE_C');

-- CreateEnum
CREATE TYPE "MessageDirection" AS ENUM ('INBOUND', 'OUTBOUND');

-- CreateEnum
CREATE TYPE "SubscriptionStatus" AS ENUM ('PENDING', 'ACTIVE', 'PAUSED', 'CANCELLED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "ScheduleKind" AS ENUM ('SHIFT', 'VACATION', 'ABSENCE');

-- CreateEnum
CREATE TYPE "GuardianRole" AS ENUM ('PRIMARY', 'CO_GUARDIAN', 'AUTHORIZED');

-- CreateEnum
CREATE TYPE "ConditionKind" AS ENUM ('ALLERGY', 'CHRONIC', 'HISTORY');

-- CreateEnum
CREATE TYPE "QuoteStatus" AS ENUM ('DRAFT', 'SENT', 'ACCEPTED', 'DECLINED', 'EXPIRED');

-- CreateTable
CREATE TABLE "Tenant" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "kindeOrgId" TEXT,
    "timeZone" TEXT NOT NULL DEFAULT 'America/Argentina/Buenos_Aires',
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Tenant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Member" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "kindeUserId" TEXT NOT NULL,
    "displayName" TEXT NOT NULL,
    "role" "MemberRole" NOT NULL,
    "licenseNumber" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "disabledAt" TIMESTAMPTZ(3),

    CONSTRAINT "Member_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Owner" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fullName" TEXT NOT NULL,
    "searchName" TEXT NOT NULL,
    "phoneE164" VARCHAR(16),
    "email" TEXT,
    "address" TEXT,
    "documentType" "IdentityDocument",
    "documentNumber" TEXT,
    "vatConditionCode" INTEGER,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Owner_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Pet" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ownerId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "searchName" TEXT NOT NULL,
    "species" TEXT NOT NULL,
    "breed" TEXT,
    "sex" "PetSex" NOT NULL DEFAULT 'UNKNOWN',
    "neutered" BOOLEAN,
    "birthDate" DATE,
    "birthDateEstimated" BOOLEAN NOT NULL DEFAULT false,
    "size" TEXT,
    "coatColor" TEXT,
    "microchip" TEXT,
    "deceasedOn" DATE,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),
    "guardianChangeReason" TEXT,

    CONSTRAINT "Pet_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "MedicalRecord" (
    "tenantId" UUID NOT NULL,
    "petId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "authorId" UUID NOT NULL,
    "correctsId" UUID,
    "kind" "RecordKind" NOT NULL,
    "occurredAt" TIMESTAMPTZ(3) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "weightGrams" INTEGER,
    "notes" TEXT NOT NULL,
    "diagnosis" TEXT,
    "treatment" TEXT,
    "followUpOn" DATE,

    CONSTRAINT "MedicalRecord_pkey" PRIMARY KEY ("tenantId","petId","id")
);

-- CreateTable
CREATE TABLE "Appointment" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "petId" UUID NOT NULL,
    "practitionerId" UUID NOT NULL,
    "startsAt" TIMESTAMPTZ(3) NOT NULL,
    "endsAt" TIMESTAMPTZ(3) NOT NULL,
    "status" "AppointmentStatus" NOT NULL DEFAULT 'SCHEDULED',
    "reason" TEXT NOT NULL,
    "cancellationReason" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "branchId" UUID NOT NULL,

    CONSTRAINT "Appointment_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Product" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "sku" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "unit" "StockUnit" NOT NULL,
    "minimumStock" DECIMAL(18,4),
    "maximumStock" DECIMAL(18,4),
    "unitPriceCents" BIGINT NOT NULL,
    "unitCostCents" BIGINT NOT NULL,
    "vatRatePercent" DECIMAL(5,2) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Product_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "StockImport" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "confirmedById" UUID NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "fileName" TEXT NOT NULL,
    "confirmedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "StockImport_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "StockMovement" (
    "tenantId" UUID NOT NULL,
    "productId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "memberId" UUID NOT NULL,
    "kind" "MovementKind" NOT NULL,
    "quantityDelta" DECIMAL(18,4) NOT NULL,
    "reason" TEXT,
    "importId" UUID,
    "importRow" INTEGER,
    "saleItemId" UUID,
    "reversesId" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lotId" UUID NOT NULL,
    "purchaseItemId" UUID,

    CONSTRAINT "StockMovement_pkey" PRIMARY KEY ("tenantId","productId","id")
);

-- CreateTable
CREATE TABLE "Service" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "unitPriceCents" BIGINT NOT NULL,
    "unitCostCents" BIGINT NOT NULL,
    "vatRatePercent" DECIMAL(5,2) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Service_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Sale" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "sellerId" UUID NOT NULL,
    "ownerId" UUID,
    "idempotencyKey" TEXT NOT NULL,
    "totalCents" BIGINT NOT NULL,
    "soldAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "voidedAt" TIMESTAMPTZ(3),
    "voidReason" TEXT,
    "dueOn" DATE,
    "branchId" UUID NOT NULL,
    "quoteId" UUID,

    CONSTRAINT "Sale_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "SaleItem" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "saleId" UUID NOT NULL,
    "lineNumber" INTEGER NOT NULL,
    "productId" UUID,
    "serviceId" UUID,
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(18,4) NOT NULL,
    "unit" "StockUnit",
    "unitPriceCents" BIGINT NOT NULL,
    "unitCostCents" BIGINT NOT NULL,
    "vatRatePercent" DECIMAL(5,2) NOT NULL,
    "vatCents" BIGINT NOT NULL,
    "discountCents" BIGINT NOT NULL DEFAULT 0,
    "totalCents" BIGINT NOT NULL,

    CONSTRAINT "SaleItem_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Payment" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "saleId" UUID NOT NULL,
    "memberId" UUID NOT NULL,
    "kind" "PaymentKind" NOT NULL,
    "method" "PaymentMethod" NOT NULL,
    "amountCents" BIGINT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "paidAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "branchId" UUID NOT NULL,
    "cashSessionId" UUID,

    CONSTRAINT "Payment_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Invoice" (
    "tenantId" UUID NOT NULL,
    "environment" "FiscalEnvironment" NOT NULL DEFAULT 'TEST',
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "saleId" UUID,
    "originalId" UUID,
    "idempotencyKey" TEXT NOT NULL,
    "issuerCuit" VARCHAR(11) NOT NULL,
    "issuerName" TEXT NOT NULL,
    "issuerVatConditionCode" INTEGER NOT NULL,
    "pointOfSale" INTEGER NOT NULL,
    "type" "VoucherType" NOT NULL,
    "number" BIGINT,
    "status" "FiscalStatus" NOT NULL DEFAULT 'PENDING',
    "recipientName" TEXT,
    "recipientDocumentType" "IdentityDocument",
    "recipientDocumentNumber" TEXT,
    "recipientVatConditionCode" INTEGER NOT NULL,
    "netCents" BIGINT NOT NULL,
    "vatCents" BIGINT NOT NULL,
    "totalCents" BIGINT NOT NULL,
    "issueDate" DATE NOT NULL,
    "cae" TEXT,
    "caeExpiresOn" DATE,
    "rejectionReason" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "otherTaxesCents" BIGINT NOT NULL DEFAULT 0,
    "exemptCents" BIGINT NOT NULL DEFAULT 0,
    "nonTaxableCents" BIGINT NOT NULL DEFAULT 0,

    CONSTRAINT "Invoice_pkey" PRIMARY KEY ("tenantId","environment","id")
);

-- CreateTable
CREATE TABLE "WhatsAppNumber" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "providerPhoneId" TEXT NOT NULL,
    "phoneE164" VARCHAR(16) NOT NULL,
    "disabledAt" TIMESTAMPTZ(3),

    CONSTRAINT "WhatsAppNumber_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Conversation" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "numberId" UUID NOT NULL,
    "contactPhoneE164" VARCHAR(16) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "needsHumanAt" TIMESTAMPTZ(3),

    CONSTRAINT "Conversation_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Message" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "conversationId" UUID NOT NULL,
    "waMessageId" TEXT NOT NULL,
    "direction" "MessageDirection" NOT NULL,
    "body" TEXT,
    "sentAt" TIMESTAMPTZ(3) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "urgent" BOOLEAN,
    "processedAt" TIMESTAMPTZ(3),
    "tokensUsed" INTEGER,
    "costUsd" DECIMAL(14,8),

    CONSTRAINT "Message_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "AppointmentRequest" (
    "tenantId" UUID NOT NULL,
    "messageId" UUID NOT NULL,
    "appointmentId" UUID,
    "preferredTime" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "declinedAt" TIMESTAMPTZ(3),

    CONSTRAINT "AppointmentRequest_pkey" PRIMARY KEY ("tenantId","messageId")
);

-- CreateTable
CREATE TABLE "KnowledgeDoc" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "title" TEXT NOT NULL,
    "contentHash" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "KnowledgeDoc_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "DocChunk" (
    "tenantId" UUID NOT NULL,
    "documentId" UUID NOT NULL,
    "position" INTEGER NOT NULL,
    "content" TEXT NOT NULL,

    CONSTRAINT "DocChunk_pkey" PRIMARY KEY ("tenantId","documentId","position")
);

-- CreateTable
CREATE TABLE "Subscription" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "providerSubscriptionId" TEXT,
    "planCode" TEXT NOT NULL,
    "status" "SubscriptionStatus" NOT NULL DEFAULT 'PENDING',
    "memberLimit" INTEGER NOT NULL,
    "monthlyMessageLimit" INTEGER NOT NULL,
    "monthlyTokenLimit" BIGINT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,
    "validUntil" TIMESTAMPTZ(3),

    CONSTRAINT "Subscription_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "SubscriptionEvent" (
    "tenantId" UUID NOT NULL,
    "subscriptionId" UUID NOT NULL,
    "providerEventId" TEXT NOT NULL,
    "eventType" TEXT NOT NULL,
    "providerPaymentId" TEXT,
    "receivedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "processedAt" TIMESTAMPTZ(3),

    CONSTRAINT "SubscriptionEvent_pkey" PRIMARY KEY ("tenantId","providerEventId")
);

-- CreateTable
CREATE TABLE "Branch" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "address" TEXT,
    "archivedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Branch_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "StaffSchedule" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "kind" "ScheduleKind" NOT NULL,
    "startsAt" TIMESTAMPTZ(3) NOT NULL,
    "endsAt" TIMESTAMPTZ(3) NOT NULL,
    "memberId" UUID NOT NULL,
    "branchId" UUID NOT NULL,

    CONSTRAINT "StaffSchedule_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "PetGuardian" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "role" "GuardianRole" NOT NULL,
    "startsAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endsAt" TIMESTAMPTZ(3),
    "reason" TEXT,
    "petId" UUID NOT NULL,
    "ownerId" UUID NOT NULL,

    CONSTRAINT "PetGuardian_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "PetCondition" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "kind" "ConditionKind" NOT NULL,
    "description" TEXT NOT NULL,
    "identifiedOn" DATE,
    "resolvedOn" DATE,
    "petId" UUID NOT NULL,

    CONSTRAINT "PetCondition_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Vaccination" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vaccine" TEXT NOT NULL,
    "manufacturer" TEXT NOT NULL,
    "lotNumber" TEXT NOT NULL,
    "expiresOn" DATE NOT NULL,
    "dose" TEXT NOT NULL,
    "nextDoseOn" DATE,
    "petId" UUID NOT NULL,
    "recordId" UUID NOT NULL,

    CONSTRAINT "Vaccination_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Prescription" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "medication" TEXT NOT NULL,
    "dose" TEXT NOT NULL,
    "frequency" TEXT NOT NULL,
    "route" TEXT NOT NULL,
    "startsOn" DATE NOT NULL,
    "endsOn" DATE,
    "instructions" TEXT,
    "petId" UUID NOT NULL,
    "recordId" UUID NOT NULL,

    CONSTRAINT "Prescription_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Cage" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" TEXT NOT NULL,
    "branchId" UUID NOT NULL,

    CONSTRAINT "Cage_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Hospitalization" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "admittedAt" TIMESTAMPTZ(3) NOT NULL,
    "dischargedAt" TIMESTAMPTZ(3),
    "reason" TEXT NOT NULL,
    "dischargeNotes" TEXT,
    "petId" UUID NOT NULL,
    "cageId" UUID NOT NULL,

    CONSTRAINT "Hospitalization_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Observation" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "observedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "notes" TEXT NOT NULL,
    "petId" UUID NOT NULL,
    "hospitalizationId" UUID NOT NULL,
    "authorId" UUID NOT NULL,

    CONSTRAINT "Observation_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "LabOrder" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "testName" TEXT NOT NULL,
    "orderedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "laboratory" TEXT,
    "petId" UUID NOT NULL,
    "recordId" UUID NOT NULL,

    CONSTRAINT "LabOrder_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "LabResult" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reportedAt" TIMESTAMPTZ(3) NOT NULL,
    "result" TEXT NOT NULL,
    "attachmentKey" TEXT,
    "petId" UUID NOT NULL,
    "orderId" UUID NOT NULL,

    CONSTRAINT "LabResult_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Surgery" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "procedure" TEXT NOT NULL,
    "consentKey" TEXT NOT NULL,
    "consentedAt" TIMESTAMPTZ(3) NOT NULL,
    "anesthesia" TEXT NOT NULL,
    "followUpNotes" TEXT,
    "petId" UUID NOT NULL,
    "recordId" UUID NOT NULL,
    "guardianId" UUID NOT NULL,

    CONSTRAINT "Surgery_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Warehouse" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "branchId" UUID NOT NULL,

    CONSTRAINT "Warehouse_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "StockLot" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "lotNumber" TEXT NOT NULL DEFAULT '',
    "expiresOn" DATE,
    "balance" DECIMAL(18,4) NOT NULL DEFAULT 0,
    "warehouseId" UUID NOT NULL,
    "productId" UUID NOT NULL,

    CONSTRAINT "StockLot_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Supplier" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" TEXT NOT NULL,
    "cuit" VARCHAR(11),
    "phoneE164" VARCHAR(16),

    CONSTRAINT "Supplier_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Purchase" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reference" TEXT NOT NULL,
    "purchasedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "supplierId" UUID NOT NULL,

    CONSTRAINT "Purchase_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "PurchaseItem" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "quantity" DECIMAL(18,4) NOT NULL,
    "unitCostCents" BIGINT NOT NULL,
    "purchaseId" UUID NOT NULL,
    "productId" UUID NOT NULL,

    CONSTRAINT "PurchaseItem_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "CashSession" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "register" TEXT NOT NULL,
    "openedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "closedAt" TIMESTAMPTZ(3),
    "openingCents" BIGINT NOT NULL,
    "countedCents" BIGINT,
    "expectedCents" BIGINT,
    "branchId" UUID NOT NULL,
    "openedById" UUID NOT NULL,
    "closedById" UUID,

    CONSTRAINT "CashSession_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Expense" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "description" TEXT NOT NULL,
    "amountCents" BIGINT NOT NULL,
    "method" "PaymentMethod" NOT NULL,
    "paidAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "idempotencyKey" TEXT NOT NULL,
    "branchId" UUID NOT NULL,
    "cashSessionId" UUID,
    "memberId" UUID NOT NULL,

    CONSTRAINT "Expense_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "Quote" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "status" "QuoteStatus" NOT NULL DEFAULT 'DRAFT',
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "validUntil" TIMESTAMPTZ(3) NOT NULL,
    "ownerId" UUID NOT NULL,

    CONSTRAINT "Quote_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "QuoteItem" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "description" TEXT NOT NULL,
    "quantity" DECIMAL(18,4) NOT NULL,
    "unitPriceCents" BIGINT NOT NULL,
    "quoteId" UUID NOT NULL,
    "productId" UUID,
    "serviceId" UUID,

    CONSTRAINT "QuoteItem_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateTable
CREATE TABLE "AuditEvent" (
    "tenantId" UUID NOT NULL,
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "actorId" UUID,
    "databaseUser" TEXT NOT NULL,
    "tableName" TEXT NOT NULL,
    "operation" TEXT NOT NULL,
    "recordKey" JSONB NOT NULL,
    "changedFields" TEXT[],
    "occurredAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditEvent_pkey" PRIMARY KEY ("tenantId","id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Tenant_kindeOrgId_key" ON "Tenant"("kindeOrgId");

-- CreateIndex
CREATE UNIQUE INDEX "Member_tenantId_kindeUserId_key" ON "Member"("tenantId", "kindeUserId");

-- CreateIndex
CREATE INDEX "Owner_tenantId_phoneE164_idx" ON "Owner"("tenantId", "phoneE164");

-- CreateIndex
CREATE INDEX "Owner_tenantId_searchName_id_idx" ON "Owner"("tenantId", "searchName", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Owner_tenantId_documentType_documentNumber_key" ON "Owner"("tenantId", "documentType", "documentNumber");

-- CreateIndex
CREATE INDEX "Pet_tenantId_ownerId_idx" ON "Pet"("tenantId", "ownerId");

-- CreateIndex
CREATE INDEX "Pet_tenantId_searchName_id_idx" ON "Pet"("tenantId", "searchName", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Pet_tenantId_microchip_key" ON "Pet"("tenantId", "microchip");

-- CreateIndex
CREATE INDEX "MedicalRecord_tenantId_petId_occurredAt_id_idx" ON "MedicalRecord"("tenantId", "petId", "occurredAt" DESC, "id");

-- CreateIndex
CREATE INDEX "MedicalRecord_tenantId_authorId_idx" ON "MedicalRecord"("tenantId", "authorId");

-- CreateIndex
CREATE UNIQUE INDEX "MedicalRecord_tenantId_petId_correctsId_key" ON "MedicalRecord"("tenantId", "petId", "correctsId");

-- CreateIndex
CREATE INDEX "Appointment_tenantId_branchId_startsAt_idx" ON "Appointment"("tenantId", "branchId", "startsAt");

-- CreateIndex
CREATE INDEX "Appointment_tenantId_startsAt_idx" ON "Appointment"("tenantId", "startsAt");

-- CreateIndex
CREATE INDEX "Appointment_tenantId_practitionerId_startsAt_idx" ON "Appointment"("tenantId", "practitionerId", "startsAt");

-- CreateIndex
CREATE INDEX "Appointment_tenantId_petId_startsAt_idx" ON "Appointment"("tenantId", "petId", "startsAt");

-- CreateIndex
CREATE INDEX "Product_tenantId_name_idx" ON "Product"("tenantId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "Product_tenantId_sku_key" ON "Product"("tenantId", "sku");

-- CreateIndex
CREATE INDEX "StockImport_tenantId_confirmedById_idx" ON "StockImport"("tenantId", "confirmedById");

-- CreateIndex
CREATE UNIQUE INDEX "StockImport_tenantId_idempotencyKey_key" ON "StockImport"("tenantId", "idempotencyKey");

-- CreateIndex
CREATE INDEX "StockMovement_tenantId_productId_lotId_idx" ON "StockMovement"("tenantId", "productId", "lotId");

-- CreateIndex
CREATE INDEX "StockMovement_tenantId_productId_purchaseItemId_idx" ON "StockMovement"("tenantId", "productId", "purchaseItemId");

-- CreateIndex
CREATE INDEX "StockMovement_tenantId_productId_createdAt_idx" ON "StockMovement"("tenantId", "productId", "createdAt" DESC);

-- CreateIndex
CREATE INDEX "StockMovement_tenantId_productId_saleItemId_idx" ON "StockMovement"("tenantId", "productId", "saleItemId");

-- CreateIndex
CREATE INDEX "StockMovement_tenantId_memberId_idx" ON "StockMovement"("tenantId", "memberId");

-- CreateIndex
CREATE UNIQUE INDEX "StockMovement_tenantId_productId_reversesId_key" ON "StockMovement"("tenantId", "productId", "reversesId");

-- CreateIndex
CREATE UNIQUE INDEX "StockMovement_tenantId_importId_importRow_key" ON "StockMovement"("tenantId", "importId", "importRow");

-- CreateIndex
CREATE INDEX "Service_tenantId_name_idx" ON "Service"("tenantId", "name");

-- CreateIndex
CREATE INDEX "Sale_tenantId_branchId_soldAt_idx" ON "Sale"("tenantId", "branchId", "soldAt");

-- CreateIndex
CREATE INDEX "Sale_tenantId_soldAt_idx" ON "Sale"("tenantId", "soldAt");

-- CreateIndex
CREATE INDEX "Sale_tenantId_ownerId_soldAt_idx" ON "Sale"("tenantId", "ownerId", "soldAt");

-- CreateIndex
CREATE INDEX "Sale_tenantId_sellerId_idx" ON "Sale"("tenantId", "sellerId");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_tenantId_branchId_id_key" ON "Sale"("tenantId", "branchId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_tenantId_quoteId_key" ON "Sale"("tenantId", "quoteId");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_tenantId_idempotencyKey_key" ON "Sale"("tenantId", "idempotencyKey");

-- CreateIndex
CREATE INDEX "SaleItem_tenantId_serviceId_idx" ON "SaleItem"("tenantId", "serviceId");

-- CreateIndex
CREATE UNIQUE INDEX "SaleItem_tenantId_saleId_lineNumber_key" ON "SaleItem"("tenantId", "saleId", "lineNumber");

-- CreateIndex
CREATE UNIQUE INDEX "SaleItem_tenantId_productId_id_key" ON "SaleItem"("tenantId", "productId", "id");

-- CreateIndex
CREATE INDEX "Payment_tenantId_branchId_cashSessionId_idx" ON "Payment"("tenantId", "branchId", "cashSessionId");

-- CreateIndex
CREATE INDEX "Payment_tenantId_saleId_idx" ON "Payment"("tenantId", "saleId");

-- CreateIndex
CREATE INDEX "Payment_tenantId_paidAt_idx" ON "Payment"("tenantId", "paidAt");

-- CreateIndex
CREATE INDEX "Payment_tenantId_memberId_idx" ON "Payment"("tenantId", "memberId");

-- CreateIndex
CREATE UNIQUE INDEX "Payment_tenantId_idempotencyKey_key" ON "Payment"("tenantId", "idempotencyKey");

-- CreateIndex
CREATE INDEX "Invoice_tenantId_environment_originalId_idx" ON "Invoice"("tenantId", "environment", "originalId");

-- CreateIndex
CREATE INDEX "Invoice_tenantId_environment_status_createdAt_idx" ON "Invoice"("tenantId", "environment", "status", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_tenantId_environment_saleId_key" ON "Invoice"("tenantId", "environment", "saleId");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_tenantId_environment_idempotencyKey_key" ON "Invoice"("tenantId", "environment", "idempotencyKey");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_fiscal_number_key" ON "Invoice"("tenantId", "environment", "issuerCuit", "pointOfSale", "type", "number");

-- CreateIndex
CREATE UNIQUE INDEX "WhatsAppNumber_providerPhoneId_key" ON "WhatsAppNumber"("providerPhoneId");

-- CreateIndex
CREATE UNIQUE INDEX "WhatsAppNumber_phoneE164_key" ON "WhatsAppNumber"("phoneE164");

-- CreateIndex
CREATE INDEX "Conversation_tenantId_needsHumanAt_idx" ON "Conversation"("tenantId", "needsHumanAt");

-- CreateIndex
CREATE UNIQUE INDEX "Conversation_tenantId_numberId_contactPhoneE164_key" ON "Conversation"("tenantId", "numberId", "contactPhoneE164");

-- CreateIndex
CREATE INDEX "Message_tenantId_conversationId_sentAt_id_idx" ON "Message"("tenantId", "conversationId", "sentAt", "id");

-- CreateIndex
CREATE INDEX "Message_tenantId_createdAt_idx" ON "Message"("tenantId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Message_tenantId_waMessageId_key" ON "Message"("tenantId", "waMessageId");

-- CreateIndex
CREATE INDEX "AppointmentRequest_tenantId_createdAt_idx" ON "AppointmentRequest"("tenantId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "AppointmentRequest_tenantId_appointmentId_key" ON "AppointmentRequest"("tenantId", "appointmentId");

-- CreateIndex
CREATE UNIQUE INDEX "KnowledgeDoc_tenantId_contentHash_key" ON "KnowledgeDoc"("tenantId", "contentHash");

-- CreateIndex
CREATE UNIQUE INDEX "Subscription_providerSubscriptionId_key" ON "Subscription"("providerSubscriptionId");

-- CreateIndex
CREATE INDEX "Subscription_tenantId_status_validUntil_idx" ON "Subscription"("tenantId", "status", "validUntil");

-- CreateIndex
CREATE INDEX "SubscriptionEvent_tenantId_subscriptionId_receivedAt_idx" ON "SubscriptionEvent"("tenantId", "subscriptionId", "receivedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Branch_tenantId_name_key" ON "Branch"("tenantId", "name");

-- CreateIndex
CREATE INDEX "StaffSchedule_tenantId_branchId_startsAt_idx" ON "StaffSchedule"("tenantId", "branchId", "startsAt");

-- CreateIndex
CREATE INDEX "PetGuardian_tenantId_ownerId_endsAt_idx" ON "PetGuardian"("tenantId", "ownerId", "endsAt");

-- CreateIndex
CREATE INDEX "PetCondition_tenantId_petId_kind_idx" ON "PetCondition"("tenantId", "petId", "kind");

-- CreateIndex
CREATE INDEX "Vaccination_tenantId_nextDoseOn_idx" ON "Vaccination"("tenantId", "nextDoseOn");

-- CreateIndex
CREATE INDEX "Vaccination_tenantId_petId_recordId_idx" ON "Vaccination"("tenantId", "petId", "recordId");

-- CreateIndex
CREATE INDEX "Prescription_tenantId_petId_recordId_idx" ON "Prescription"("tenantId", "petId", "recordId");

-- CreateIndex
CREATE UNIQUE INDEX "Cage_tenantId_branchId_code_key" ON "Cage"("tenantId", "branchId", "code");

-- CreateIndex
CREATE UNIQUE INDEX "Hospitalization_tenantId_petId_id_key" ON "Hospitalization"("tenantId", "petId", "id");

-- CreateIndex
CREATE INDEX "Observation_tenantId_petId_hospitalizationId_observedAt_idx" ON "Observation"("tenantId", "petId", "hospitalizationId", "observedAt");

-- CreateIndex
CREATE INDEX "LabOrder_tenantId_petId_recordId_idx" ON "LabOrder"("tenantId", "petId", "recordId");

-- CreateIndex
CREATE UNIQUE INDEX "LabOrder_tenantId_petId_id_key" ON "LabOrder"("tenantId", "petId", "id");

-- CreateIndex
CREATE INDEX "LabResult_tenantId_petId_orderId_idx" ON "LabResult"("tenantId", "petId", "orderId");

-- CreateIndex
CREATE INDEX "Surgery_tenantId_guardianId_idx" ON "Surgery"("tenantId", "guardianId");

-- CreateIndex
CREATE INDEX "Surgery_tenantId_petId_recordId_idx" ON "Surgery"("tenantId", "petId", "recordId");

-- CreateIndex
CREATE UNIQUE INDEX "Warehouse_tenantId_branchId_name_key" ON "Warehouse"("tenantId", "branchId", "name");

-- CreateIndex
CREATE INDEX "StockLot_tenantId_expiresOn_idx" ON "StockLot"("tenantId", "expiresOn");

-- CreateIndex
CREATE UNIQUE INDEX "StockLot_tenantId_productId_id_key" ON "StockLot"("tenantId", "productId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "StockLot_tenantId_warehouseId_productId_lotNumber_key" ON "StockLot"("tenantId", "warehouseId", "productId", "lotNumber");

-- CreateIndex
CREATE UNIQUE INDEX "Supplier_tenantId_cuit_key" ON "Supplier"("tenantId", "cuit");

-- CreateIndex
CREATE INDEX "Purchase_tenantId_purchasedAt_idx" ON "Purchase"("tenantId", "purchasedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Purchase_tenantId_supplierId_reference_key" ON "Purchase"("tenantId", "supplierId", "reference");

-- CreateIndex
CREATE INDEX "PurchaseItem_tenantId_purchaseId_idx" ON "PurchaseItem"("tenantId", "purchaseId");

-- CreateIndex
CREATE UNIQUE INDEX "PurchaseItem_tenantId_productId_id_key" ON "PurchaseItem"("tenantId", "productId", "id");

-- CreateIndex
CREATE INDEX "CashSession_tenantId_branchId_openedAt_idx" ON "CashSession"("tenantId", "branchId", "openedAt");

-- CreateIndex
CREATE UNIQUE INDEX "CashSession_tenantId_branchId_id_key" ON "CashSession"("tenantId", "branchId", "id");

-- CreateIndex
CREATE INDEX "Expense_tenantId_branchId_paidAt_idx" ON "Expense"("tenantId", "branchId", "paidAt");

-- CreateIndex
CREATE INDEX "Expense_tenantId_branchId_cashSessionId_idx" ON "Expense"("tenantId", "branchId", "cashSessionId");

-- CreateIndex
CREATE UNIQUE INDEX "Expense_tenantId_idempotencyKey_key" ON "Expense"("tenantId", "idempotencyKey");

-- CreateIndex
CREATE INDEX "Quote_tenantId_ownerId_createdAt_idx" ON "Quote"("tenantId", "ownerId", "createdAt");

-- CreateIndex
CREATE INDEX "QuoteItem_tenantId_quoteId_idx" ON "QuoteItem"("tenantId", "quoteId");

-- CreateIndex
CREATE INDEX "AuditEvent_tenantId_occurredAt_idx" ON "AuditEvent"("tenantId", "occurredAt");

-- CreateIndex
CREATE INDEX "AuditEvent_tenantId_tableName_occurredAt_idx" ON "AuditEvent"("tenantId", "tableName", "occurredAt");

-- AddForeignKey
ALTER TABLE "Member" ADD CONSTRAINT "Member_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Owner" ADD CONSTRAINT "Owner_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Pet" ADD CONSTRAINT "Pet_tenantId_ownerId_fkey" FOREIGN KEY ("tenantId", "ownerId") REFERENCES "Owner"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "MedicalRecord" ADD CONSTRAINT "MedicalRecord_tenantId_petId_fkey" FOREIGN KEY ("tenantId", "petId") REFERENCES "Pet"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "MedicalRecord" ADD CONSTRAINT "MedicalRecord_tenantId_authorId_fkey" FOREIGN KEY ("tenantId", "authorId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "MedicalRecord" ADD CONSTRAINT "MedicalRecord_tenantId_petId_correctsId_fkey" FOREIGN KEY ("tenantId", "petId", "correctsId") REFERENCES "MedicalRecord"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Appointment" ADD CONSTRAINT "Appointment_tenantId_petId_fkey" FOREIGN KEY ("tenantId", "petId") REFERENCES "Pet"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Appointment" ADD CONSTRAINT "Appointment_tenantId_practitionerId_fkey" FOREIGN KEY ("tenantId", "practitionerId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Appointment" ADD CONSTRAINT "Appointment_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Product" ADD CONSTRAINT "Product_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockImport" ADD CONSTRAINT "StockImport_tenantId_confirmedById_fkey" FOREIGN KEY ("tenantId", "confirmedById") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_productId_fkey" FOREIGN KEY ("tenantId", "productId") REFERENCES "Product"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_memberId_fkey" FOREIGN KEY ("tenantId", "memberId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_importId_fkey" FOREIGN KEY ("tenantId", "importId") REFERENCES "StockImport"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_productId_saleItemId_fkey" FOREIGN KEY ("tenantId", "productId", "saleItemId") REFERENCES "SaleItem"("tenantId", "productId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_productId_reversesId_fkey" FOREIGN KEY ("tenantId", "productId", "reversesId") REFERENCES "StockMovement"("tenantId", "productId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_productId_lotId_fkey" FOREIGN KEY ("tenantId", "productId", "lotId") REFERENCES "StockLot"("tenantId", "productId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_tenantId_productId_purchaseItemId_fkey" FOREIGN KEY ("tenantId", "productId", "purchaseItemId") REFERENCES "PurchaseItem"("tenantId", "productId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Service" ADD CONSTRAINT "Service_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_tenantId_sellerId_fkey" FOREIGN KEY ("tenantId", "sellerId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_tenantId_ownerId_fkey" FOREIGN KEY ("tenantId", "ownerId") REFERENCES "Owner"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_tenantId_quoteId_fkey" FOREIGN KEY ("tenantId", "quoteId") REFERENCES "Quote"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_tenantId_saleId_fkey" FOREIGN KEY ("tenantId", "saleId") REFERENCES "Sale"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_tenantId_productId_fkey" FOREIGN KEY ("tenantId", "productId") REFERENCES "Product"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_tenantId_serviceId_fkey" FOREIGN KEY ("tenantId", "serviceId") REFERENCES "Service"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Payment" ADD CONSTRAINT "Payment_tenantId_branchId_saleId_fkey" FOREIGN KEY ("tenantId", "branchId", "saleId") REFERENCES "Sale"("tenantId", "branchId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Payment" ADD CONSTRAINT "Payment_tenantId_memberId_fkey" FOREIGN KEY ("tenantId", "memberId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Payment" ADD CONSTRAINT "Payment_tenantId_branchId_cashSessionId_fkey" FOREIGN KEY ("tenantId", "branchId", "cashSessionId") REFERENCES "CashSession"("tenantId", "branchId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Invoice" ADD CONSTRAINT "Invoice_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Invoice" ADD CONSTRAINT "Invoice_tenantId_saleId_fkey" FOREIGN KEY ("tenantId", "saleId") REFERENCES "Sale"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Invoice" ADD CONSTRAINT "Invoice_tenantId_environment_originalId_fkey" FOREIGN KEY ("tenantId", "environment", "originalId") REFERENCES "Invoice"("tenantId", "environment", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "WhatsAppNumber" ADD CONSTRAINT "WhatsAppNumber_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Conversation" ADD CONSTRAINT "Conversation_tenantId_numberId_fkey" FOREIGN KEY ("tenantId", "numberId") REFERENCES "WhatsAppNumber"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Message" ADD CONSTRAINT "Message_tenantId_conversationId_fkey" FOREIGN KEY ("tenantId", "conversationId") REFERENCES "Conversation"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "AppointmentRequest" ADD CONSTRAINT "AppointmentRequest_tenantId_messageId_fkey" FOREIGN KEY ("tenantId", "messageId") REFERENCES "Message"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "AppointmentRequest" ADD CONSTRAINT "AppointmentRequest_tenantId_appointmentId_fkey" FOREIGN KEY ("tenantId", "appointmentId") REFERENCES "Appointment"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "KnowledgeDoc" ADD CONSTRAINT "KnowledgeDoc_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "DocChunk" ADD CONSTRAINT "DocChunk_tenantId_documentId_fkey" FOREIGN KEY ("tenantId", "documentId") REFERENCES "KnowledgeDoc"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "SubscriptionEvent" ADD CONSTRAINT "SubscriptionEvent_tenantId_subscriptionId_fkey" FOREIGN KEY ("tenantId", "subscriptionId") REFERENCES "Subscription"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Branch" ADD CONSTRAINT "Branch_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StaffSchedule" ADD CONSTRAINT "StaffSchedule_tenantId_memberId_fkey" FOREIGN KEY ("tenantId", "memberId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StaffSchedule" ADD CONSTRAINT "StaffSchedule_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "PetGuardian" ADD CONSTRAINT "PetGuardian_tenantId_petId_fkey" FOREIGN KEY ("tenantId", "petId") REFERENCES "Pet"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "PetGuardian" ADD CONSTRAINT "PetGuardian_tenantId_ownerId_fkey" FOREIGN KEY ("tenantId", "ownerId") REFERENCES "Owner"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "PetCondition" ADD CONSTRAINT "PetCondition_tenantId_petId_fkey" FOREIGN KEY ("tenantId", "petId") REFERENCES "Pet"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Vaccination" ADD CONSTRAINT "Vaccination_tenantId_petId_recordId_fkey" FOREIGN KEY ("tenantId", "petId", "recordId") REFERENCES "MedicalRecord"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Prescription" ADD CONSTRAINT "Prescription_tenantId_petId_recordId_fkey" FOREIGN KEY ("tenantId", "petId", "recordId") REFERENCES "MedicalRecord"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Cage" ADD CONSTRAINT "Cage_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Hospitalization" ADD CONSTRAINT "Hospitalization_tenantId_petId_fkey" FOREIGN KEY ("tenantId", "petId") REFERENCES "Pet"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Hospitalization" ADD CONSTRAINT "Hospitalization_tenantId_cageId_fkey" FOREIGN KEY ("tenantId", "cageId") REFERENCES "Cage"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Observation" ADD CONSTRAINT "Observation_tenantId_petId_hospitalizationId_fkey" FOREIGN KEY ("tenantId", "petId", "hospitalizationId") REFERENCES "Hospitalization"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Observation" ADD CONSTRAINT "Observation_tenantId_authorId_fkey" FOREIGN KEY ("tenantId", "authorId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "LabOrder" ADD CONSTRAINT "LabOrder_tenantId_petId_recordId_fkey" FOREIGN KEY ("tenantId", "petId", "recordId") REFERENCES "MedicalRecord"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "LabResult" ADD CONSTRAINT "LabResult_tenantId_petId_orderId_fkey" FOREIGN KEY ("tenantId", "petId", "orderId") REFERENCES "LabOrder"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Surgery" ADD CONSTRAINT "Surgery_tenantId_petId_recordId_fkey" FOREIGN KEY ("tenantId", "petId", "recordId") REFERENCES "MedicalRecord"("tenantId", "petId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Surgery" ADD CONSTRAINT "Surgery_tenantId_guardianId_fkey" FOREIGN KEY ("tenantId", "guardianId") REFERENCES "Owner"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Warehouse" ADD CONSTRAINT "Warehouse_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockLot" ADD CONSTRAINT "StockLot_tenantId_warehouseId_fkey" FOREIGN KEY ("tenantId", "warehouseId") REFERENCES "Warehouse"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "StockLot" ADD CONSTRAINT "StockLot_tenantId_productId_fkey" FOREIGN KEY ("tenantId", "productId") REFERENCES "Product"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Supplier" ADD CONSTRAINT "Supplier_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Purchase" ADD CONSTRAINT "Purchase_tenantId_supplierId_fkey" FOREIGN KEY ("tenantId", "supplierId") REFERENCES "Supplier"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "PurchaseItem" ADD CONSTRAINT "PurchaseItem_tenantId_purchaseId_fkey" FOREIGN KEY ("tenantId", "purchaseId") REFERENCES "Purchase"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "PurchaseItem" ADD CONSTRAINT "PurchaseItem_tenantId_productId_fkey" FOREIGN KEY ("tenantId", "productId") REFERENCES "Product"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "CashSession" ADD CONSTRAINT "CashSession_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "CashSession" ADD CONSTRAINT "CashSession_tenantId_openedById_fkey" FOREIGN KEY ("tenantId", "openedById") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "CashSession" ADD CONSTRAINT "CashSession_tenantId_closedById_fkey" FOREIGN KEY ("tenantId", "closedById") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_tenantId_branchId_fkey" FOREIGN KEY ("tenantId", "branchId") REFERENCES "Branch"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_tenantId_branchId_cashSessionId_fkey" FOREIGN KEY ("tenantId", "branchId", "cashSessionId") REFERENCES "CashSession"("tenantId", "branchId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_tenantId_memberId_fkey" FOREIGN KEY ("tenantId", "memberId") REFERENCES "Member"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "Quote" ADD CONSTRAINT "Quote_tenantId_ownerId_fkey" FOREIGN KEY ("tenantId", "ownerId") REFERENCES "Owner"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "QuoteItem" ADD CONSTRAINT "QuoteItem_tenantId_quoteId_fkey" FOREIGN KEY ("tenantId", "quoteId") REFERENCES "Quote"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "QuoteItem" ADD CONSTRAINT "QuoteItem_tenantId_productId_fkey" FOREIGN KEY ("tenantId", "productId") REFERENCES "Product"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "QuoteItem" ADD CONSTRAINT "QuoteItem_tenantId_serviceId_fkey" FOREIGN KEY ("tenantId", "serviceId") REFERENCES "Service"("tenantId", "id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "AuditEvent" ADD CONSTRAINT "AuditEvent_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;
