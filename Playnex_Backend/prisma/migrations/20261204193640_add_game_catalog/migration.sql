-- CreateTable
CREATE TABLE "Game" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "platform" "SeatType" NOT NULL,
    "genre" TEXT NOT NULL,
    "description" TEXT,
    "coverUrl" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Game_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Game_platform_isActive_idx" ON "Game"("platform", "isActive");

-- CreateIndex
CREATE UNIQUE INDEX "Game_title_platform_key" ON "Game"("title", "platform");
