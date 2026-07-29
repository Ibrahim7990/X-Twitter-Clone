import express from 'express';
import prisma from '../config/prisma.js';
import auth_middleware from '../middleware/auth_middleware.js';

const tweetRouter = express.Router();
const authorSelect = {
    id: true,
    username: true,
    avatar: true,
    isVerified: true
};

tweetRouter.post('/', auth_middleware, async (req, res) => {
    try {
        const { content, image } = req.body;
        if (!content?.trim()) {
            return res.status(400).json({
                message: 'Content is required.'
            });
        }
        const tweet = await prisma.tweet.create({
            data: {
                content,
                image,
                authorId: req.user.id
            },
            include: {
                author: {
                    select: authorSelect
                }

            }
        });
        res.status(201).json(tweet);
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Internal server error.'
        });
    }
});

tweetRouter.get('/feed', auth_middleware, async (req, res) => {
    try {

        const following = await prisma.follow.findMany({
            where: {
                followerId: req.user.id
            },
            select: {
                followingId: true
            }
        });


        const followingIds = following.map(
            (f) => f.followingId
        );

        followingIds.push(req.user.id);

        const tweets = await prisma.tweet.findMany({
            where: {
                parentId: null,
                authorId: {
                    in: followingIds
                }
            },
            include: {
                author: {
                    select: {
                        id: true,
                        username: true,
                        avatar: true,
                        isVerified: true
                    }
                },
                likes: {
                    where: {
                        userId: req.user.id
                    },
                    select: {
                        id: true
                    }
                },
                _count: {
                    select: {
                        likes: true,
                        replies: true
                    }
                }
            },
            orderBy: {
                createdAt: 'desc'
            }
        });
        //for easising the front end work, we will add a new property to each tweet called isLiked which will be true if the user has liked the tweet and false otherwise
        const formattedTweets = tweets.map((tweet) => ({
            ...tweet,
            isLiked: tweet.likes.length > 0
        }));

        res.status(200).json(formattedTweets);

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

tweetRouter.get('/:id', auth_middleware, async (req, res) => {
    try {
        const tweet = await prisma.tweet.findUnique({
            where: {
                id: Number(req.params.id)
            },
            include: {
                author: {
                    select: authorSelect
                },
                likes: {
                    where: {
                        userId: req.user.id
                    },
                    select: {
                        id: true
                    }
                },
                _count: {
                    select: {
                        likes: true,
                        replies: true
                    }
                },
                replies: {
                    include: {
                        author: {
                            select: authorSelect
                        },
                        likes: {
                            where: {
                                userId: req.user.id
                            },
                            select: {
                                id: true
                            }
                        },
                        _count: {
                            select: {
                                likes: true,
                                replies: true
                            }
                        }
                    },
                    orderBy: {
                        createdAt: 'asc'
                    }
                }
            }
        });

        if (!tweet) {
            return res.status(404).json({
                message: 'Tweet not found.'
            });
        }

        const formattedTweet = {
            ...tweet,
            isLiked: tweet.likes.length > 0,
            replies: tweet.replies.map((reply) => ({
                ...reply,
                isLiked: reply.likes.length > 0
            }))
        };

        res.status(200).json(formattedTweet);
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

tweetRouter.post('/:id/reply', auth_middleware, async (req, res) => {
    try {
        const { content, image } = req.body;
        const parentId = Number(req.params.id);
        const parentTweet = await prisma.tweet.findUnique({
            where: {
                id: parentId
            }
        });
        if (!parentTweet) {
            return res.status(404).json({
                message: 'Parent tweet not found.'
            });
        }
        const reply = await prisma.tweet.create({
            data: {
                content,
                image,
                authorId: req.user.id,
                parentId
            },
            include: {
                author: {
                    select: authorSelect
                }
            }
        });
        res.status(201).json(reply);
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

tweetRouter.post('/:id/like', auth_middleware, async (req, res) => {
    try {
        const tweetId = Number(req.params.id);

        const tweet = await prisma.tweet.findUnique({
            where: {
                id: tweetId
            }
        });

        if (!tweet) {
            return res.status(404).json({
                message: 'Tweet not found.'
            });
        }

        const existingLike = await prisma.like.findUnique({
            where: {
                userId_tweetId: {
                    userId: req.user.id,
                    tweetId
                }
            }
        });

        if (existingLike) {
            return res.status(400).json({
                message: 'Already liked.'
            });
        }

        await prisma.like.create({
            data: {
                userId: req.user.id,
                tweetId
            }
        });

        res.status(200).json({
            message: 'Tweet liked.'
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});
tweetRouter.delete('/:id/like', auth_middleware, async (req, res) => {
    try {
        const tweetId = Number(req.params.id);

        await prisma.like.delete({
            where: {
                userId_tweetId: {
                    userId: req.user.id,
                    tweetId
                }
            }
        });

        res.status(200).json({
            message: 'Tweet unliked.'
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});
tweetRouter.delete('/:id', auth_middleware, async (req, res) => {
    try {
        const id = Number(req.params.id);

        const tweet = await prisma.tweet.findUnique({
            where: {
                id
            }
        });

        if (!tweet) {
            return res.status(404).json({
                message: 'Tweet not found.'
            });
        }

        if (tweet.authorId !== req.user.id) {
            return res.status(403).json({
                message: 'Not authorized.'
            });
        }

        await prisma.tweet.delete({
            where: {
                id
            }
        });

        res.status(200).json({
            message: 'Tweet deleted.'
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

export default tweetRouter;
