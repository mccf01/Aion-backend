/*
  Warnings:

  - You are about to drop the column `createdAt` on the `Local` table. All the data in the column will be lost.
  - You are about to drop the column `criadoPor` on the `Local` table. All the data in the column will be lost.
  - You are about to drop the column `descricao` on the `Local` table. All the data in the column will be lost.
  - You are about to drop the column `updatedAt` on the `Local` table. All the data in the column will be lost.
  - You are about to drop the column `createdAt` on the `Ponto` table. All the data in the column will be lost.
  - You are about to drop the column `criadoPor` on the `Ponto` table. All the data in the column will be lost.
  - You are about to drop the column `descricao` on the `Ponto` table. All the data in the column will be lost.
  - You are about to drop the column `updatedAt` on the `Ponto` table. All the data in the column will be lost.
  - You are about to drop the column `criadoPor` on the `Usuario` table. All the data in the column will be lost.
  - The `status` column on the `Usuario` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - You are about to drop the `AcompanhanteAgendamento` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `Agendamentos` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `HorariosDisponiveis` table. If the table is not empty, all the data it contains will be lost.

*/
-- CreateEnum
CREATE TYPE "StatusUsuario" AS ENUM ('INATIVO', 'PENDENTE', 'ATIVO');

-- CreateEnum
CREATE TYPE "DisponibilidadeStatus" AS ENUM ('DISPONIVEL', 'OCUPADO');

-- CreateEnum
CREATE TYPE "ConviteStatus" AS ENUM ('PENDENTE', 'ACEITO', 'REJEITADO');

-- DropForeignKey
ALTER TABLE "AcompanhanteAgendamento" DROP CONSTRAINT "AcompanhanteAgendamento_agendamentoId_fkey";

-- DropForeignKey
ALTER TABLE "AcompanhanteAgendamento" DROP CONSTRAINT "AcompanhanteAgendamento_usuarioId_fkey";

-- DropForeignKey
ALTER TABLE "Agendamentos" DROP CONSTRAINT "Agendamentos_horarioId_fkey";

-- DropForeignKey
ALTER TABLE "Agendamentos" DROP CONSTRAINT "Agendamentos_publicadorId_fkey";

-- DropForeignKey
ALTER TABLE "HorariosDisponiveis" DROP CONSTRAINT "HorariosDisponiveis_criadoPor_fkey";

-- DropForeignKey
ALTER TABLE "HorariosDisponiveis" DROP CONSTRAINT "HorariosDisponiveis_pontoId_fkey";

-- DropForeignKey
ALTER TABLE "Local" DROP CONSTRAINT "Local_criadoPor_fkey";

-- DropForeignKey
ALTER TABLE "Ponto" DROP CONSTRAINT "Ponto_criadoPor_fkey";

-- DropForeignKey
ALTER TABLE "Usuario" DROP CONSTRAINT "Usuario_criadoPor_fkey";

-- AlterTable
ALTER TABLE "Local" DROP COLUMN "createdAt",
DROP COLUMN "criadoPor",
DROP COLUMN "descricao",
DROP COLUMN "updatedAt";

-- AlterTable
ALTER TABLE "Ponto" DROP COLUMN "createdAt",
DROP COLUMN "criadoPor",
DROP COLUMN "descricao",
DROP COLUMN "updatedAt";

-- AlterTable
ALTER TABLE "Usuario" DROP COLUMN "criadoPor",
ADD COLUMN     "createdById" TEXT,
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "deletedById" TEXT,
DROP COLUMN "status",
ADD COLUMN     "status" "StatusUsuario" NOT NULL DEFAULT 'PENDENTE';

-- DropTable
DROP TABLE "AcompanhanteAgendamento";

-- DropTable
DROP TABLE "Agendamentos";

-- DropTable
DROP TABLE "HorariosDisponiveis";

-- DropEnum
DROP TYPE "AcompanhanteStatus";

-- DropEnum
DROP TYPE "AgendamentoStatus";

-- DropEnum
DROP TYPE "DiaSemana";

-- DropEnum
DROP TYPE "StatusUsuarioCriado";

-- CreateTable
CREATE TABLE "Escala" (
    "id" TEXT NOT NULL,
    "pontoId" TEXT NOT NULL,

    CONSTRAINT "Escala_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Disponibilidade" (
    "id" TEXT NOT NULL,
    "inicio" TIMESTAMP(3) NOT NULL,
    "fim" TIMESTAMP(3) NOT NULL,
    "status" "DisponibilidadeStatus" NOT NULL DEFAULT 'DISPONIVEL',
    "escalaId" TEXT NOT NULL,

    CONSTRAINT "Disponibilidade_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Agendamento" (
    "id" TEXT NOT NULL,
    "disponibilidadeId" TEXT NOT NULL,
    "responsavelId" TEXT NOT NULL,

    CONSTRAINT "Agendamento_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Convite" (
    "id" TEXT NOT NULL,
    "status" "ConviteStatus" NOT NULL DEFAULT 'PENDENTE',
    "usuarioId" TEXT NOT NULL,
    "agendamentoId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Convite_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "_AgendamentoParticipantes" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_AgendamentoParticipantes_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateIndex
CREATE UNIQUE INDEX "Escala_pontoId_key" ON "Escala"("pontoId");

-- CreateIndex
CREATE UNIQUE INDEX "Agendamento_disponibilidadeId_key" ON "Agendamento"("disponibilidadeId");

-- CreateIndex
CREATE UNIQUE INDEX "Convite_usuarioId_agendamentoId_key" ON "Convite"("usuarioId", "agendamentoId");

-- CreateIndex
CREATE INDEX "_AgendamentoParticipantes_B_index" ON "_AgendamentoParticipantes"("B");

-- AddForeignKey
ALTER TABLE "Usuario" ADD CONSTRAINT "Usuario_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Usuario" ADD CONSTRAINT "Usuario_deletedById_fkey" FOREIGN KEY ("deletedById") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Escala" ADD CONSTRAINT "Escala_pontoId_fkey" FOREIGN KEY ("pontoId") REFERENCES "Ponto"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Disponibilidade" ADD CONSTRAINT "Disponibilidade_escalaId_fkey" FOREIGN KEY ("escalaId") REFERENCES "Escala"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Agendamento" ADD CONSTRAINT "Agendamento_disponibilidadeId_fkey" FOREIGN KEY ("disponibilidadeId") REFERENCES "Disponibilidade"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Agendamento" ADD CONSTRAINT "Agendamento_responsavelId_fkey" FOREIGN KEY ("responsavelId") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Convite" ADD CONSTRAINT "Convite_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES "Usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Convite" ADD CONSTRAINT "Convite_agendamentoId_fkey" FOREIGN KEY ("agendamentoId") REFERENCES "Agendamento"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_AgendamentoParticipantes" ADD CONSTRAINT "_AgendamentoParticipantes_A_fkey" FOREIGN KEY ("A") REFERENCES "Agendamento"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_AgendamentoParticipantes" ADD CONSTRAINT "_AgendamentoParticipantes_B_fkey" FOREIGN KEY ("B") REFERENCES "Usuario"("id") ON DELETE CASCADE ON UPDATE CASCADE;
