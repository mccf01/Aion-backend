import { AppError } from "@/shared/errors/AppError"
import type { IUsuarioRepository } from "@/modules/user/repository/IUserRepository";
import { StatusUsuario } from "@prisma/enums";
import bcrypt from "bcryptjs";
import jwt, { type SignOptions } from "jsonwebtoken";
import "dotenv/config";

interface IRequestDTO {
    email: string;
    senha: string;
};

export class AuthenticateUserService {
    constructor(private usuarioRepository: IUsuarioRepository) {}

    async execute({ email, senha }: IRequestDTO) {
        const usuario = await this.usuarioRepository.findByEmail(email);
        
        if (!usuario || !usuario.senha) {
            throw new AppError(
                "INVALID_CREDENTIALS",
                "E-mail ou senha incorretos."
            );
        }

        const senhaValida = await bcrypt.compare(senha, usuario.senha);

        if (!senhaValida) {
            throw new AppError(
                "INVALID_CREDENTIALS",
                "E-mail ou senha incorretos."
            );
        }

        if (usuario.status !== StatusUsuario.ATIVO) {
            throw new AppError(
                "INVALID_CREDENTIALS",
                "E-mail ou senha incorretos."
            );
        }

        const secret = process.env.JWT_SECRET;

        const expiresIn = process.env.JWT_EXPIRES_IN || "14d";

        if (!secret) {
            throw new Error("JWT_SECRET não definido.");
        }
        
        const token = jwt.sign(
            { perfil: usuario.perfil },
            secret,
            {
                subject: usuario.id,
                expiresIn: expiresIn as NonNullable<SignOptions["expiresIn"]>,
            }
        );

        return {
            usuario: {
                id: usuario.id,
                nome: usuario.nome,
                email: usuario.email,
                perfil: usuario.perfil,
            },
            token,
        }
    }

}