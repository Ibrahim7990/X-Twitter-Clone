
export const publicUserSelect = {
  id: true,
  username: true,
  bio: true,
  avatar: true,
  isVerified: true,
  createdAt: true,
  _count: {
    select: {
      followers: true,
      following: true,
      tweets: true,
    },
  },
};

export const privateUserSelect = {
  ...publicUserSelect,
  email: true,
};