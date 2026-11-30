import type { Usuario, NivelPermissao, StatusUsuario } from '@prisma/client';

export interface ICreateUsuarioDTO {
    nome: string;
    email: string;
    senha?: string;
    perfil?: NivelPermissao;
    createdById?: string;
};

export interface IUpdateUsuarioDTO {
    nome?: string;
    perfil?: NivelPermissao;
    status?: StatusUsuario;
};

export interface IFindAllUsuarioDTO {
    nome?: string;
    perfil?: NivelPermissao;
    status?: StatusUsuario;
    take?: number,
    skip?: number,
};

export interface IUsuarioRepository {
    create(data: ICreateUsuarioDTO): Promise<Usuario>;
    update(id: string, data: IUpdateUsuarioDTO): Promise<Usuario>;
    delete(id: string): Promise<Usuario>;
    findByEmail(email: string): Promise<Usuario | null>;
    findById(id: string): Promise<Usuario | null>;
    findAll(filters?: IFindAllUsuarioDTO): Promise<Usuario[]>;
};