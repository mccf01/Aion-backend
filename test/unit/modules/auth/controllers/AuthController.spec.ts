import { AuthController } from "@/modules/auth/controllers/AuthController";
import { AuthenticateUserService } from "@/modules/auth/services/AuthenticateUserService";
import type { Request, Response } from "express";
import { jest } from "@jest/globals";
import { NivelPermissao } from "@prisma/enums"

describe('AuthController', () => {

    const executeMock = jest.fn<AuthenticateUserService['execute']>();

    const authenticateUserServiceMock = {
        execute: executeMock,
    } as unknown as AuthenticateUserService;

    let authController: AuthController;
    let req: Request;
    let res: Response;

    beforeEach(() => {
        jest.clearAllMocks();

        req = {
            body: {
                email: "teste@email.com",
                senha: "senha123",
            }
        } as Request;

        res = {
            cookie: jest.fn(),
            status: jest.fn().mockReturnThis(),
            json: jest.fn().mockReturnThis(),
        } as unknown as Response;

        authController = new AuthController(
            authenticateUserServiceMock,
        );
    });

    //CENÁRIO VÁLIDO
    
    it('Deve retornar o status code e o json correto', async () => {

        const usuario = {
            id: "1",
            nome: "Usuário Teste",
            email: "teste@email.com",
            perfil: NivelPermissao.PUBLICADOR,
        };

        const token = "fake-jwt-token";

        executeMock.mockResolvedValue({
            usuario,
            token,
        });

        await authController.login(req, res);

        expect(executeMock).toHaveBeenCalledWith({
            email: "teste@email.com",
            senha: "senha123",
        });
        expect(res.cookie).toHaveBeenCalledWith("aion_token", token, {
            httpOnly: true,
            secure: process.env.NODE_ENV === "production",
            path: "/",
            maxAge: 1000 * 60 * 60 * 24 * 14,
            sameSite: "none"
        });
        expect(res.status).toHaveBeenCalledWith(200);
        expect(res.json).toHaveBeenCalledWith({
            usuario,
        });

    });
    
    //CENÁRIOS INVÁLIDOS

    it('Não deve retornar uma resposta quando o falhar', async() => {

        const erro = new Error('e-mail ou senha inválidos.');

        executeMock.mockRejectedValue(erro);

        await expect(
            authController.login(req, res)
        ).rejects.toBe(erro);

        expect(res.cookie).not.toHaveBeenCalled();
        expect(res.status).not.toHaveBeenCalled();
        expect(res.json).not.toHaveBeenCalled();
        
    });
    
});