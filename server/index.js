import express from 'express';
import dotenv from 'dotenv';
import authRouter from './routes/auth.js';
import userRouter from './routes/follow.js';
import tweetRouter from './routes/tweet.js';


dotenv.config();

const app = express();

// Middleware
app.use(express.json());

// Routes
app.use('/api/auth', authRouter);
app.use('/api/users', userRouter);
app.use('/api/tweets', tweetRouter);

// Health check
app.get('/', (req, res) => {
    res.status(200).json({
        message: 'Twitter Clone API is running 🚀'
    });
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});