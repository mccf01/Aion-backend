import type { Request, Response } from "express";
import { AuthenticateUserService } from "@/modules/auth/services/AuthenticateUserService";

interface ILoginRequestDTO {
    email: string,
    senha: string,
};

export class AuthController {
    constructor(
        private readonly authenticateUserService: AuthenticateUserService,
    ) {}

    async login(req: Request, res: Response): Promise<void> {
        const { email, senha } = req.body as ILoginRequestDTO;

        const { usuario, token } =
            await this.authenticateUserService.execute({
                email,
                senha,
            });

        res.cookie("aion_token", token, {
            httpOnly: true,
            secure: process.env.NODE_ENV === "production",
            path: "/",
            maxAge: 1000 * 60 * 60 * 24 * 14,
            sameSite: "none"
        });

        res.status(200).json({
            usuario,
        });
    }
}