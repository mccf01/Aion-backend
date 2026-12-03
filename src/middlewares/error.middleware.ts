import type { Request, Response, NextFunction } from "express"
import { AppError, type AppErrorCode } from "@/shared/errors/AppError"

const statusCodeMap: Record<AppErrorCode, number> = {
    INVALID_CREDENTIALS: 401,
    USER_NOT_FOUND: 404,
    FORBIDDEN: 403,
    RESOURCE_CONFLICT: 409,
    BAD_REQUEST: 400,
};

export function errorMiddleware(
    error: unknown,
    _req: Request,
    res: Response,
    next: NextFunction,
): void {
    
    if (res.headersSent) {
        next(error);
        return;
    }

    if (error instanceof AppError) {
        res.status(statusCodeMap[error.code]).json({
            error: {
                code: error.code,
                message: error.message,
            },
        });

        return;
    }

    res.status(500).json({
        error: {
            code: "INTERNAL_SERVER_ERROR",
            message: "Ocorreu um erro interno no servidor."
        },
    });
    
}