import { prisma } from "@/database/prisma";
import { PrismaUserRepository } from "@/modules/user/repository/PrismaUserRepository";
import { AuthenticateUserService } from "@/modules/auth/services/AuthenticateUserService"
import { AuthController } from "@/modules/auth/controllers/AuthController";
import { createAuthRouter } from "@/modules/auth/routes/auth.router";

const usuarioRepository = new PrismaUserRepository(prisma);

const authenticateUserService = new AuthenticateUserService(
    usuarioRepository,
);

const authController = new AuthController(
    authenticateUserService,
);

export const authRouter = createAuthRouter(authController)