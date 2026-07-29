import express, { response } from 'express';
import prisma from '../config/prisma.js';
import auth_middleware from '../middleware/auth_middleware.js';
import { publicUserSelect } from '../prisma_selects.js';
import { privateUserSelect } from '../prisma_selects.js';

const userRouter = express.Router();


userRouter.post('/:id/follow', auth_middleware, async (req, res) => {
    try {
        const followingId = Number(req.params.id);
        const followerId = req.user.id;

        if (followingId === followerId) {
            return res.status(400).json({
                message: 'You cannot follow yourself.'
            });
        }

        const user = await prisma.user.findUnique({
            where: {
                id: followingId
            }
        });

        if (!user) {
            return res.status(404).json({
                message: 'User not found.'
            });
        }

        const existingFollow = await prisma.follow.findUnique({
            where: {
                followerId_followingId: {
                    followerId,
                    followingId
                }
            }
        });

        if (existingFollow) {
            return res.status(400).json({
                message: 'Already following.'
            });
        }

        await prisma.follow.create({
            data: {
                followerId,
                followingId
            }
        });

        res.status(200).json({
            message: 'User followed.'
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

userRouter.delete('/:id/follow', auth_middleware, async (req, res) => {
    try {
        const followingId = Number(req.params.id);
        const followerId = req.user.id;

        await prisma.follow.delete({
            where: {
                followerId_followingId: {
                    followerId,
                    followingId
                }
            }
        });

        res.status(200).json({
            message: 'User unfollowed.'
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

userRouter.get('/:id/followers', auth_middleware, async (req, res) => {
    try {
        const followers = await prisma.follow.findMany({
            where: {
                followingId: Number(req.params.id)
            },
            include: {
                follower: {
                    select: {
                        id: true,
                        username: true,
                        avatar: true,
                        isVerified: true
                    }
                }
            }
        });

        res.status(200).json(
            followers.map(f => f.follower)
        );

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});


userRouter.get('/:id/following', auth_middleware, async (req, res) => {
    try {
        const following = await prisma.follow.findMany({
            where: {
                followerId: Number(req.params.id)
            },
            include: {
                following: {
                    select: {
                        id: true,
                        username: true,
                        avatar: true,
                        isVerified: true
                    }
                }
            }
        });

        res.status(200).json(
            following.map(f => f.following)
        );

    } catch (error) {
        console.error(error);
        res.status(500).json({
            message: 'Server error.'
        });
    }
});

userRouter.get("/search/:query", auth_middleware, async (req, res) => {
    try {
        const query = req.params.query?.trim();

        if (!query) {
            return res.status(200).json([]);
        }

        const users = await prisma.user.findMany({
            where: {
                AND: [
                    {
                        username: {
                            contains: query,
                            mode: "insensitive",
                        },
                    },
                    {
                        id: {
                            not: req.user.id,
                        },
                    },
                ],
            },

            select: {
                id: true,
                username: true,
                avatar: true,
                bio: true,

                followers: {
                    where: {
                        followerId: req.user.id,
                    },
                    select: {
                        followerId: true,
                    },
                },
            },

            orderBy: {
                username: "asc",
            },

            take: 20,
        });

        res.json(
            users.map((user) => ({
                id: user.id,
                username: user.username,
                avatar: user.avatar,
                bio: user.bio,
                isFollowing: user.followers.length > 0,
            })),
        );
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Internal server error.",
        });
    }
});

userRouter.get("/:id", auth_middleware, async (req, res) => {
    try {
        const profileId = Number(req.params.id);

        if (isNaN(profileId)) {
            return res.status(400).json({
                message: "Invalid user id.",
            });
        }

        const user = await prisma.user.findUnique({
            where: {
                id: profileId,
            },
            select: publicUserSelect,
        });

        if (!user) {
            return res.status(404).json({
                message: "User not found.",
            });
        }

        const existingFollow = await prisma.follow.findUnique({
            where: {
                followerId_followingId: {
                    followerId: req.user.id,
                    followingId: profileId,
                },
            },
        });

        const rawTweets = await prisma.tweet.findMany({
            where: {
                authorId: profileId,
                parentId: null,
            },
            orderBy: {
                createdAt: "desc",
            },
            include: {
                author: {
                    select: publicUserSelect,
                },
                likes: {
                    where: {
                        userId: req.user.id,
                    },
                    select: {
                        id: true,
                    },
                },
                _count: {
                    select: {
                        likes: true,
                        replies: true,
                    },
                },
            },
        });

        const tweets = rawTweets.map((tweet) => ({
            ...tweet,
            likesCount: tweet._count.likes,
            repliesCount: tweet._count.replies,
            isLiked: tweet.likes.length > 0,
            likes: undefined,
            _count: undefined,
        }));

        res.status(200).json({
            user,
            tweets,
            isFollowing: existingFollow != null,
            isOwnProfile: req.user.id === profileId,
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Server error.",
        });
    }
});
export default userRouter;