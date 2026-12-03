import express from "express";
import { errorMiddleware } from "@/middlewares/error.middleware"

const app = express();

app.use(express.json());

app.get("/", (req, res) => {
    res.send("Server is running")
});

app.use(errorMiddleware)

export default app;