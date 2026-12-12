import { Router } from "express";
import { AuthController } from "@/modules/auth/controllers/AuthController";

export function createAuthRouter(
    authController: AuthController,
) {
    const router = Router();

    router.post(
        "/auth/login",
        authController.login.bind(authController),
    );

    return router;
}