export type AppErrorCode =
    | "INVALID_CREDENTIALS"
    | "USER_NOT_FOUND"
    | "FORBIDDEN"
    | "RESOURCE_CONFLICT"
    | "BAD_REQUEST";


export class AppError extends Error {
    constructor(
        public readonly code: AppErrorCode,
        message: string,
    ) {
        super(message);

        this.name = "AppError";
    }
}
