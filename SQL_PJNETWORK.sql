-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server version:               12.0.2-MariaDB-ubu2404 - mariadb.org binary distribution
-- Server OS:                    debian-linux-gnu
-- HeidiSQL Version:             12.12.0.7122
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Dumping database structure for pj_network
CREATE DATABASE IF NOT EXISTS `pj_network` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;
USE `pj_network`;

-- Dumping structure for table pj_network.friendships
CREATE TABLE IF NOT EXISTS `friendships` (
  `user_one_id` int(10) unsigned NOT NULL,
  `user_two_id` int(10) unsigned NOT NULL,
  `status` enum('pending','accepted','rejected','blocked') NOT NULL,
  `action_user_id` int(10) unsigned NOT NULL,
  `user_one_nickname` varchar(100) DEFAULT NULL,
  `user_two_nickname` varchar(100) DEFAULT NULL,
  `chat_theme` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_one_id`,`user_two_id`),
  KEY `fk_friendships_user_two_id_idx` (`user_two_id`),
  KEY `fk_friendships_action_user_id_idx` (`action_user_id`),
  CONSTRAINT `fk_friendships_action_user_id` FOREIGN KEY (`action_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_friendships_user_one_id` FOREIGN KEY (`user_one_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_friendships_user_two_id` FOREIGN KEY (`user_two_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.friendships: ~5 rows (approximately)
INSERT INTO `friendships` (`user_one_id`, `user_two_id`, `status`, `action_user_id`, `user_one_nickname`, `user_two_nickname`, `chat_theme`, `created_at`, `updated_at`) VALUES
	(5, 6, 'accepted', 6, NULL, NULL, NULL, '2025-10-15 04:23:43', '2025-10-15 04:23:46'),
	(5, 7, 'accepted', 7, NULL, NULL, NULL, '2025-10-15 04:32:05', '2025-10-15 04:32:12'),
	(5, 8, 'blocked', 5, NULL, NULL, NULL, '2025-10-15 04:16:53', '2025-10-15 04:29:08'),
	(6, 13, 'accepted', 6, NULL, NULL, NULL, '2025-10-15 06:06:44', '2025-10-15 06:06:47'),
	(13, 16, 'accepted', 16, NULL, NULL, NULL, '2025-10-15 08:00:38', '2025-10-15 08:00:43');

-- Dumping structure for table pj_network.groups
CREATE TABLE IF NOT EXISTS `groups` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `creator_id` int(10) unsigned NOT NULL,
  `chat_theme` varchar(50) DEFAULT 'default',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_groups_creator_id_idx` (`creator_id`),
  CONSTRAINT `fk_groups_creator_id` FOREIGN KEY (`creator_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.groups: ~2 rows (approximately)
INSERT INTO `groups` (`id`, `name`, `creator_id`, `chat_theme`, `created_at`) VALUES
	(3, 'tttttt', 5, 'default', '2025-10-15 05:03:28'),
	(4, 'tttt', 13, 'default', '2025-10-15 06:06:56'),
	(5, '[poiuytr', 13, 'default', '2025-10-15 08:00:06');

-- Dumping structure for table pj_network.group_keys
CREATE TABLE IF NOT EXISTS `group_keys` (
  `group_id` int(10) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `encrypted_key` text NOT NULL,
  `encrypting_user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`group_id`,`user_id`),
  KEY `fk_group_keys_user_id_idx` (`user_id`),
  KEY `fk_group_keys_encrypting_user_id_idx` (`encrypting_user_id`),
  CONSTRAINT `fk_group_keys_encrypting_user_id` FOREIGN KEY (`encrypting_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_group_keys_group_id` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_group_keys_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.group_keys: ~7 rows (approximately)
INSERT INTO `group_keys` (`group_id`, `user_id`, `encrypted_key`, `encrypting_user_id`) VALUES
	(3, 5, 'NQqrY/e43M7R+Ckmxn48qzozMJxF8Om+LwdlkJYdPwfY9yTAfG5NDkHY/xreVL3M4lKsNz53uhmMTnXxMIEiEMCnZqIx7Pt2', 5),
	(3, 6, '3SwtyOZTRLN9mgY+jonejHj3EC+8jdsqcvfwuvdZbCyIAbrY4vZ2mHVr7cj0DfvY1M8XoCtSG+UM7RSQL53HWKsxXUtoo39v', 5),
	(3, 7, 'qwpI1QaGE0h0yUrD+Yj9QMf1Kzhv7ZguIoEcczxyyAG/Mh7mTr6R2M0mFR51+dvflnrgXaV+QMBMTY9qV4fpREUwc4+r109i', 5),
	(4, 6, 'VUNxTMtFtP6n9z5FlTlfWOq6i7zYyyWf40mDO+vfroaI6Zzp3ocO+0L7apevQeRReUAguwBu04MRO3mPOVABqmmIWGosx1O0', 13),
	(4, 13, 'wImBnerx2jbN3y/WQhq9aq0eLDigFacgYVb8mmStFYs5Ljb70kn9veT0D0dh+m4UCHUkjqziRV6J10Ciww1PymMOsKm5ksD3', 13),
	(5, 6, 'SaBE1YKUZ59uLugnBr6IbLJRe3NmE8/LaboWgWgzzy6+78xwl5CJbWKdtsyeQJ+JDh0UO1s/M9kPGALLmPupytLuUoHZvf4e', 13),
	(5, 13, '4jHYTTEFXGWMmxCdIsGKFXigVNJCZV5XbPmjkEPvpD83jrS/v3VJcwYZ39ouYXpYWZbIMCCPTjYkM/59KII+w4m2mBUz7wXk', 13),
	(5, 16, 'mh1fHC2DfHRqYFdvImDLbd194TL8QQnBtjZHHvyxaM77yfvJLDv+p0U//smEzBRNEJTo3eOxG1cFEzFu2syf6GkRAzOpOTnC', 13);

-- Dumping structure for table pj_network.group_members
CREATE TABLE IF NOT EXISTS `group_members` (
  `group_id` int(10) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `status` enum('pending','accepted') NOT NULL DEFAULT 'pending',
  PRIMARY KEY (`group_id`,`user_id`),
  KEY `fk_group_members_user_id_idx` (`user_id`),
  CONSTRAINT `fk_group_members_group_id` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_group_members_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.group_members: ~8 rows (approximately)
INSERT INTO `group_members` (`group_id`, `user_id`, `status`) VALUES
	(3, 5, 'accepted'),
	(3, 6, 'accepted'),
	(3, 7, 'pending'),
	(4, 6, 'accepted'),
	(4, 13, 'accepted'),
	(5, 6, 'accepted'),
	(5, 13, 'accepted'),
	(5, 16, 'accepted');

-- Dumping structure for table pj_network.group_messages
CREATE TABLE IF NOT EXISTS `group_messages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` int(10) unsigned NOT NULL,
  `sender_id` int(10) unsigned NOT NULL,
  `message_text` text NOT NULL,
  `message_type` varchar(50) DEFAULT 'encrypted_text',
  `reply_to_message_id` int(10) unsigned DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_group_messages_group_id_idx` (`group_id`),
  KEY `fk_group_messages_sender_id_idx` (`sender_id`),
  KEY `fk_group_messages_reply_to_idx` (`reply_to_message_id`),
  CONSTRAINT `fk_group_messages_group_id` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_group_messages_reply_to` FOREIGN KEY (`reply_to_message_id`) REFERENCES `group_messages` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_group_messages_sender_id` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.group_messages: ~8 rows (approximately)
INSERT INTO `group_messages` (`id`, `group_id`, `sender_id`, `message_text`, `message_type`, `reply_to_message_id`, `timestamp`) VALUES
	(9, 3, 5, 'K0xshm/ZfEJjtr1vi9nVWsUL/IGVrKsVzu0/BBl8JCY=', 'encrypted_text', NULL, '2025-10-15 05:03:29'),
	(10, 3, 5, '0ZQTARdrLCr+hnv68O1JXuUkqyM3u5/pnX7QBpzQhVEMmmG8IiDAmI/TCtkiczpSSEbG9HChqvcvCDC8vKwdiGP7jyfo45ZPM1OJkF2vDb0IOOhbNNhHJqTuPYTY89DdsyRk+pirH61h+cfPgor+hbiztobQ5ODhtPrpUuyfmmE6z6iJmSd8gZRIZdicekhMIo+QoBhL70yXYYlCcw1zLfAMQWiqO77kvJuCuMxwCylP/qHPDQ24TuuEI38PbN5XqDJVs0UtGw14uQ==', 'encrypted_file', NULL, '2025-10-15 05:45:26'),
	(11, 3, 5, 'nRzSKBvzGSJMjhBgHkLWP+S0ksXJI8FIRXDOT4yFRSD/VUrHXEHG9TxN5QaOzEYSKMTqG1lnOGFwINOwBQTaquk13hbO3cobNjM1+0l2F2LGrq2ce16x0CkWR/ybUcHLs3c/NJ12AqvWU1cfE3O+mmQ1fWVidUiPGnhpFECgZsgus6AWd29qnDlYDSJZTpXlvqlOgUfFVU3I3SHZDzNBB5uPKHyHcLNGMpHGY41jJfSUiwkByU/TTbYGzDPY4w==', 'encrypted_video', NULL, '2025-10-15 05:49:52'),
	(12, 3, 6, 'TuQy+ZDTPZBeFIUUf9iO67uDsTX+JrtDV1ylB7m0KtQuL4F4P5BV/XLHTKWTaaHPbH1f+ylaYfSVqngyvalVqjMP6B4ZyZECbkyJj6Qj7xbvi6V52j40XA5Z1exFkM6KM3/3KReRHd0tEvPwiPcv1QBaCbra6BCTO0cF8b/b5NcZZBiCyTajGQkNUgDHnPlsbCNwQQWHH0+tVNYYxxtWbmezZ04JNVyafk5+f0x384WOGAO4efCTmLaRIE++FN0czbG5dEFm9d0h2JU=', 'encrypted_video', NULL, '2025-10-15 05:51:33'),
	(13, 4, 13, 'eXWBcjT/DonREcEOs3IXM1EPyhUVAO/4VSuwWQhZy1LbohbwKtgg2H3wGA==', 'encrypted_text', NULL, '2025-10-15 07:36:49'),
	(14, 5, 6, 'OoxDo5EfWTAuJqW7t7JIHyVyt9aKqvBA2eEwX6zWll5HUct3qiY21oNd24hjpYYv60rYez3NustSDWKG96DfjvqEbfUhUCsFPEq3f1AGm41ZVclW49eBea6tVvoV4QNH/XxT4VOa+Md38NlrlXd2BuPPws5R/kj3LL9vU9as/KICDm1bUamqGmS9eoQBfjROxyP7rttr6TR/jiC0SIxS', 'encrypted_image', NULL, '2025-10-15 08:02:06'),
	(15, 5, 13, 'uk2Ms7xrVRhTKpIJ9ZZ3oyfD7Y2lMB/KewYJ+I+V4+3ungI=', 'encrypted_text', NULL, '2025-10-15 08:02:14'),
	(16, 5, 16, 'gOTw4SdPS2MfIk14mFn46OblJzZBgax4uhrcY84jCd2/jgSuKoFXp2exOSdzJ0Xg8q2E1lTzMPfL5tv6bi8zuUDnQspTo5QLcNLFt2A6sdnuCHs5Y+iLJJLBv/Fs4l7n+vSSaunvISnsah4Fim4ma9ios4Rw/M/JjlZvWkngPreiCrWjsHOR4lTQgYsQ8AC0o/wM8+tr/cDU8dko3JRoUdgUq+F8a9atDb1AIQ==', 'encrypted_image', NULL, '2025-10-15 08:02:43');

-- Dumping structure for table pj_network.hidden_conversations
CREATE TABLE IF NOT EXISTS `hidden_conversations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `conversation_type` enum('private','group') NOT NULL,
  `target_id` int(10) unsigned NOT NULL COMMENT 'user_id for private, group_id for group',
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_conversation_unique` (`user_id`,`conversation_type`,`target_id`),
  CONSTRAINT `fk_hidden_conversations_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.hidden_conversations: ~0 rows (approximately)

-- Dumping structure for table pj_network.permissions
CREATE TABLE IF NOT EXISTS `permissions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_UNIQUE` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.permissions: ~2 rows (approximately)
INSERT INTO `permissions` (`id`, `name`) VALUES
	(1, 'create-group'),
	(2, 'disband-any-group');

-- Dumping structure for table pj_network.posts
CREATE TABLE IF NOT EXISTS `posts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_posts_user_id_idx` (`user_id`),
  CONSTRAINT `fk_posts_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.posts: ~6 rows (approximately)
INSERT INTO `posts` (`id`, `user_id`, `content`, `created_at`) VALUES
	(2, 6, 'สวัสดีค้าบพี่นีโม่', '2025-10-15 04:27:23'),
	(3, 5, 'Test Fps', '2025-10-15 04:27:26'),
	(4, 7, 'ขอเต้ยหน่อย', '2025-10-15 04:27:28'),
	(5, 13, 'kjhgf', '2025-10-15 07:59:07'),
	(6, 13, 'kjhg', '2025-10-15 07:59:11'),
	(7, 16, 'Hiii kupp', '2025-10-15 07:59:32');

-- Dumping structure for table pj_network.post_comments
CREATE TABLE IF NOT EXISTS `post_comments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `post_id` int(10) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_post_comments_post_id_idx` (`post_id`),
  KEY `fk_post_comments_user_id_idx` (`user_id`),
  CONSTRAINT `fk_post_comments_post_id` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_post_comments_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.post_comments: ~0 rows (approximately)
INSERT INTO `post_comments` (`id`, `post_id`, `user_id`, `content`, `created_at`) VALUES
	(3, 4, 5, 'ได้', '2025-10-15 04:27:57');

-- Dumping structure for table pj_network.post_likes
CREATE TABLE IF NOT EXISTS `post_likes` (
  `post_id` int(10) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`post_id`,`user_id`),
  KEY `fk_post_likes_user_id_idx` (`user_id`),
  CONSTRAINT `fk_post_likes_post_id` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_post_likes_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.post_likes: ~12 rows (approximately)
INSERT INTO `post_likes` (`post_id`, `user_id`) VALUES
	(2, 6),
	(2, 7),
	(2, 10),
	(3, 6),
	(3, 7),
	(3, 10),
	(4, 5),
	(4, 6),
	(4, 7),
	(4, 10),
	(6, 13),
	(7, 13),
	(7, 16);

-- Dumping structure for table pj_network.private_messages
CREATE TABLE IF NOT EXISTS `private_messages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `sender_id` int(10) unsigned NOT NULL,
  `receiver_id` int(10) unsigned NOT NULL,
  `message_text` text NOT NULL,
  `message_type` varchar(50) DEFAULT 'encrypted_text',
  `receiver_key_version` bigint(20) DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `is_unsent` tinyint(1) DEFAULT 0,
  `reply_to_message_id` int(10) unsigned DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_private_messages_sender_id_idx` (`sender_id`),
  KEY `fk_private_messages_receiver_id_idx` (`receiver_id`),
  KEY `fk_private_messages_reply_to_idx` (`reply_to_message_id`),
  CONSTRAINT `fk_private_messages_receiver_id` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_private_messages_reply_to` FOREIGN KEY (`reply_to_message_id`) REFERENCES `private_messages` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_private_messages_sender_id` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.private_messages: ~31 rows (approximately)
INSERT INTO `private_messages` (`id`, `sender_id`, `receiver_id`, `message_text`, `message_type`, `receiver_key_version`, `is_read`, `is_unsent`, `reply_to_message_id`, `timestamp`) VALUES
	(3, 7, 8, 'zlJUVZufAg3+6+lUA0g2h9FObZHqFlUPHHez+q/a', 'encrypted_text', 1760501723280, 1, 0, NULL, '2025-10-15 04:16:03'),
	(4, 5, 8, 'qJM1hLLycReqp/AqgB6uveQvhsv3O+JQFbD1EH7P', 'encrypted_text', 1760501723280, 1, 0, NULL, '2025-10-15 04:17:08'),
	(5, 8, 5, 'Rgy/lHyxZQO3Z2tSv3n9JeegbhN9xuXZz4e2cdC1', 'encrypted_text', 1760501703812, 1, 0, NULL, '2025-10-15 04:17:15'),
	(6, 8, 5, 'fJDIhkHON4+UmaOmOveiDsvpVd+c7PKXjlk21u8m6AlU', 'encrypted_text', 1760501703812, 1, 0, NULL, '2025-10-15 04:17:36'),
	(7, 8, 5, 'tSjVyhIGWQF5gURI7HCNYsFG/5F51I2Vb+a/IpT/UoM=', 'encrypted_text', 1760501703812, 1, 0, NULL, '2025-10-15 04:17:54'),
	(8, 8, 5, 'a9LDeUVHeoQBb3YRtVc8AJuhEYobQ8sqMnrbpg+61i7Y', 'encrypted_text', 1760501703812, 1, 0, NULL, '2025-10-15 04:17:57'),
	(9, 5, 8, 'wKCvBwH4zaXyVH4JrguWn8G07cZUQkJWDiKP9ZxOJvw=', 'encrypted_text', 1760501723280, 1, 0, NULL, '2025-10-15 04:18:53'),
	(10, 5, 8, 'pbSzlRTz3BQdQ/TkN+nOmRY8tpnvHsuCAlzItjnK2oyRktyc36xDLcgqPA5+ZcYsA0IvfsFCYyQxjlqf6BdhSNNTG+ndJASr5jZ6ChyQYiiSUYKKPXN/4/hic4lFYou7pgfrwgcrdpjXPO0bidQhKFfgBgAYaIMSvUUcDYdLoPSd36AgDfFzRESQfGzln1a3k8SLZP+9Bc7IPGFRSWM6aqMUnB04IgT20v/jOvKmeFOHYgrT3IY=', 'encrypted_image', 1760501723280, 1, 0, NULL, '2025-10-15 04:19:07'),
	(11, 5, 8, 'fcCj92R0yadBj6vw1/I3rFdvXgPkIqbrUnGA3TzGAIm4m+g8Paf6/ZeTsiRlpU7WIseFJRd7D4pKU+BH+lN7dFsnWzEEqU5/b/1gqEU870ALLuANpEiWbxp9/PjWMM7CIoL9+R1X3kBanKy+7jRluFs/CbqrZQ86gKHVfwdI9Lw5foS0ZsPyQHf7h2E3RmX+4upebAayL4joaLFug0ad5f1ROM+ofDje0bJtL8Fm', 'encrypted_file', 1760501723280, 1, 0, NULL, '2025-10-15 04:19:58'),
	(12, 5, 7, 'awadH6+MoYC29rVjl9M5/ehnkkdvwzLNn2SkYGt7A9hxBA==', 'encrypted_text', 1760501711717, 1, 0, NULL, '2025-10-15 04:29:35'),
	(13, 7, 5, 'N9b2GAo+Zq1cXhypRD/eKxVoRYygHgpYxoik5PE6Xw==', 'encrypted_text', 1760501703812, 1, 0, NULL, '2025-10-15 04:32:28'),
	(14, 6, 5, 'H6rmPlY7sI1ug3t/IaHAZqlwzmZYI1c+8yrbE3dPitxRDl7rmJgjEu1VuKXHsIQ8SczXyPa9H80IOehT14ARl9gygGCw4aGhPv3S2b/PC5DNj0OzMfqHleh5wujQmgREmRo7yE9JGaRZQibUW6jYbhMBx3SBBZGUgwjMFx+hU/HQYGTuSL3eUnBBb413bZQS3lNvMH1wK7pGt7kpEmFXzZq+qgn7YgkpuADUUa1X13xgxBZxKBqdZ7I9J1tiaeYQgsjRVNxsSIVW9Rg=', 'encrypted_file', 1760501703812, 1, 0, NULL, '2025-10-15 04:43:30'),
	(15, 5, 6, 'wipesdTh8APtL+XCRpQ3ioIrV4gzaN6iWzUs8gI=', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:03:19'),
	(16, 5, 6, 'yM5veqQ2FzkSOfu1QIoE4TxjX/1sCCOsvDzfrngXOl0=', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:17:19'),
	(17, 5, 6, '94wIck0rgEWPIuWV54dfdUCiyO37OvLancdfVNwdh9A=', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:17:20'),
	(18, 5, 6, '6iwUdtqBHhyrkQvCMUaCT9H406jQ+dgUkin59r+gQQ0=', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:17:20'),
	(19, 6, 5, 'kaHsz9yEFcX/HFYUHg5fAQL101o2vWKahV160b0GZE8qRAsJFAjSlux83Kc2QPwVXhqqsffAyLBeBPUJpIUTYBFQVx7cXxBTzyA6GVSkwc0/wUkHaFxpf9bQy5DLMojObO12X0sa3Q5mFhAbZzqJU5A4tx4BDIrAVFGJRodqRo/jrUNP4I2erg7v9GDwE+TC+6LtdwBZmg/D+aGYyIISPJMRlb4ibwtkjsta+3BgLgWoDFVrUponii5aH63XFwmkEqxQjynOlqjk+WA=', 'encrypted_video', 1760501703812, 1, 0, NULL, '2025-10-15 05:25:11'),
	(20, 5, 6, 'qR2HO9FBUBF8fwRwLYXfst1YCcNTcY1Y5V/dUsmNZA==', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:26:27'),
	(21, 5, 6, 'kHmLJbUH7WDpy0cbA/crR6PR8PCqVheAAh4ftENDYQ==', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:26:28'),
	(22, 5, 6, 'ue+Z1SQyGOVegBaTx93O5oPkZpznbFAthL7bQEh5sQ==', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:26:28'),
	(23, 5, 6, 'JDg/lE7+GPVaOMhRUMJz2FKsfCK8k4PORXz6v1QaN6ds7GAf', 'encrypted_text', 1760501704222, 1, 0, NULL, '2025-10-15 05:26:32'),
	(24, 6, 5, 'X/7xgDQE/pzGTP4UTefN0ek5xsKKPxisaOm8EqicTGyF+lYeiD6/DCIWBjVJ0sWJ6i+Jj8C4tWvJzCBK09GToLCUScfOfCUni0fe2ZsCwWfrVvsjIyTzvDPfUbyhoDyAk31MGl9OK19nlCzYnxywcebUVX8yqMuftjmA5hBCZ1ANVAg/iG9WYmOUmUMjarsNPzGpYjZr/weCMPgoRYkMs0asw9Vqg+bVsqLiHUr58ALDAk0lytH8gOecCurKURjwvlPwn0t7MkOY92s=', 'encrypted_video', 1760501703812, 1, 0, NULL, '2025-10-15 05:36:07'),
	(25, 5, 6, 'pyZ4GUqCu9RE8aLvJuaD/15+Bta27cy64m5zWXsD83dd3l4FgdBiUJXz8I8pFWQymoFyFzlfOQN2ERIYAAM5g025vy4luRh06X44orWpf3M/J+OSh8cGN+ff88ZMzT/wS5j77MUG9fx5PgjWzoybDFbmIJje8oDP1Jm6T+ZI2ex8HmvEx1qq0yrHKuhIWjXtTV05GN5muH9zFL5475/9cNynM36N4W/TIl88RTLtR8Sh4w==', 'encrypted_file', 1760501704222, 1, 0, NULL, '2025-10-15 05:43:08'),
	(26, 5, 6, 'YG4WyoAHfGnxQqYDfs4W3c+hrbbqzcgcqE+1O7NTvO3UlASB/5xAcaEXOi4VaSozZ5koz3OWecoPc0eT2IJoXbvisJD1VUIsWwu4S4cbVUwdoG3ZnY06nUJ+j4SjPBybKI4AxAfgR18BszppsR0jVmcd5x1bWu3WEll5BnQl9ybhgrbSU8pI1yjh0vLFQC+M1iLH4+3msgkGjwHnP0v9w1dJchRzdZp+ImkdQ8zLGayizZ107NUE6JNcMzjl4MSc2X+gaCbwMw==', 'encrypted_image', 1760501704222, 1, 0, NULL, '2025-10-15 05:43:17'),
	(27, 6, 5, 'OIk9hagKHMn3+mL4bHYrI9oLSDdGOL4olFYRt+qHToWWR5cwmdduMWrEyNh1OdOt0urBYHydSKtlXWTlsCRYa0b0K5ICaNxQWhg4t06EvMgLbvD3Fhq40bJ2EvpfBMKTZFJajEnWP02vrQ/8mHSQPs6P3Bq1IRw8G88AF6kqDILXv1M65higG8tLsrNI+oQgD6xcyZj2u9ztsXVIDghLQQDsDzljBTC+9pQTrjqifdRR5OBO/LZXjH34tAGNXy3m6mRVBFR3gVfuF48=', 'encrypted_video', 1760501703812, 1, 0, NULL, '2025-10-15 05:43:22'),
	(28, 6, 5, '7RpTovQ4/rndOaDcggErkXicui/agctGhboh3gMiy7eJWpHhGdMe3z8+NjCOrZLb6MgAchmdmf2M4+Ai1OBZedqimyWlKxh+ZwLIgIH88sIvsZPjWLcDLHpYN0DwiHdirLfLJSZorBurxk7PKIp5FBCS5jM3shZ+4tInb2SSdWdpKHjkpjDttpzLSGPs9etqsv+3TPceTbfNQQFouxkFrt9lEe84nmyN3xI2W7n6Ekq4KbHtd5bNH+2RIgH0k5B7d+tKJ9prJ7+z6w==', 'encrypted_video', 1760501703812, 1, 0, NULL, '2025-10-15 05:45:26'),
	(29, 6, 5, 'c+xsMUA7yrN7YNWz9iZMd80rWlz6IKiKvQ+GpbASiY7Im2KL8pO32SWOPsnlsZxkQ6KkgDo/wh1dy/Jkr1r5HHNb4MMKJNbFYGXXZQyMmvFR7GrIbKFchSFVFbdIbfr8mkoqvXVLkRew8hqFf3vx0YH47wWb1KcoqcUJll+qIa93kK0X3tKMUtSk5sF66YXnTU0A46OanCbcqfXjCKrKbAt2XRSZj4/h5TN3Dn4BECpnE2Ip80Fv8njzWR6KcBlF8zaEtjzHVDz5yMw=', 'encrypted_video', 1760501703812, 1, 0, NULL, '2025-10-15 05:49:16'),
	(30, 16, 13, 'PS1sw514is0A3lDQsHcquPlCYTatvrYMKjz7PP1xCQ==', 'encrypted_text', 1760507886000, 1, 0, NULL, '2025-10-15 07:57:00'),
	(31, 13, 16, 'iD/vlVK2reIhaPQuPTN+L71ibvmY7IONagXywCO13nFgNziyzlAfN7ZIsvc0pw5b1Ajriet3E6Jor/iWrb7/OpI0WEsqlkCdQQucy49mE0ZKGOI6J3SpaCDUnE96FWk71iQbChySqZKdVl8y20i2CZp+qxqImcEpYxzCy3yURB7+olqj9ZEmHrTtiIR5/r83UmXC6MKbwZvncunUc10a0GJXNqQSCjpn4/+HNNVmsREO1cGBSmA=', 'encrypted_file', 1760514916959, 1, 0, NULL, '2025-10-15 07:57:41'),
	(32, 16, 13, '0L0kuvhRgPpqMSOfHNk+6/7voYKDz5BDW9fVc4AB9WH14Fdqg6KvxaGzZpPiATFyAMxt6otRa8vOrWP0j+Y2f9HtG/c/4M1/j3pS8RjRH2RV5/zSZPB8rsKBebkt7oQ/s8JhjkNIqHJAZKWc0uXcjN9OD4HYpc58SUTrTFxuFv7VzCqeGB3Q2f7pquHPzuwpil+U2ola0WxBiV7PMbQKHQ3/xRQCTkK8hDft+A==', 'encrypted_image', 1760507886000, 1, 0, NULL, '2025-10-15 07:58:23'),
	(33, 13, 16, 'hcBTZ8Nf0zWPi9uL5zBeaf3X66uFi/+yKhXsECpCU3A=', 'encrypted_text', 1760514916959, 1, 0, NULL, '2025-10-15 08:00:57');

-- Dumping structure for table pj_network.roles
CREATE TABLE IF NOT EXISTS `roles` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_UNIQUE` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.roles: ~3 rows (approximately)
INSERT INTO `roles` (`id`, `name`) VALUES
	(1, 'user'),
	(2, 'group-admin'),
	(3, 'super-admin');

-- Dumping structure for table pj_network.role_permissions
CREATE TABLE IF NOT EXISTS `role_permissions` (
  `role_id` int(10) unsigned NOT NULL,
  `permission_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `fk_role_permissions_permission_id_idx` (`permission_id`),
  CONSTRAINT `fk_role_permissions_permission_id` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_role_permissions_role_id` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.role_permissions: ~2 rows (approximately)
INSERT INTO `role_permissions` (`role_id`, `permission_id`) VALUES
	(2, 1),
	(3, 1),
	(3, 2);

-- Dumping structure for table pj_network.users
CREATE TABLE IF NOT EXISTS `users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `display_name` varchar(100) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `avatar_url` varchar(255) DEFAULT NULL,
  `public_key` text DEFAULT NULL,
  `public_key_version` bigint(20) DEFAULT NULL,
  `encrypted_private_key` text DEFAULT NULL,
  `last_seen` datetime DEFAULT NULL,
  `active_socket_id` varchar(255) DEFAULT NULL,
  `show_online_status` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_approved` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username_UNIQUE` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.users: ~11 rows (approximately)
INSERT INTO `users` (`id`, `username`, `display_name`, `password`, `avatar_url`, `public_key`, `public_key_version`, `encrypted_private_key`, `last_seen`, `active_socket_id`, `show_online_status`, `created_at`, `is_approved`) VALUES
	(5, 'Test1', 'Display', '$2b$10$A.cKvwy4vbqFyoOpRz.ER.rNsZYEOV6aJaUmOJo9bSJIj.bjNtVw2', '/uploads/avatars/avatar-u5-1760510530037-110146980.jpg', '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEEk2rRqTQDEwAkIQ6eB9aI0kGBwmz\nfo54V9fYugoaF6jkUkTJu37oBlavvNODXLoH6Tn5hehzZ/0BR4g7Cqyu4Q==\n-----END PUBLIC KEY-----\n', 1760501703812, '9uc4BXGmdbWOGL0tgkkffQ==:6tr6RGk39cfap71q:FiI/w7T+Vd3Sn3gTE1371g==:feenylJFLPAyd6OFzSorgCqGSrnKyUamf57neWciFo+Z/TZG8uwj91gTe/Nz3mzYjojXRWeRjzCx0JEra/RLxsXOuInvHQew/iy3yKaY7qN/UW+h7dCP6uGkUF7EvFJygDX5fdd8YTHB6o8w/jiiXG0G0vm89gEtUTbqOt7IORaSN5UsVU4OyKYfB9bAHJWxqQKwD7TXtG7Yoje1B/Gk49EvwZpxl/ow87VWGPFz97Kza3kqy7c/MmRK5bEhIl2X1eRSrA5vhLideerw9RMfjjrJZ56PCFAAxZbNnHXWfvLnQLkwRiLjdZTREEP8BJQ+4w==', '2025-10-18 21:26:01', NULL, 1, '2025-10-15 04:15:03', 1),
	(6, 'Test3', 'Test3', '$2b$10$3uIpSsLHpO8nByQ7bEA51u8VHqb38Rb03iSRmPrzTG1A/xKoyxxC2', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE4I3ovxb0+u94XXemE6jY/ZsFzQwE\nTHNemVBMOcR6w4fADHyn/PHGfVJUrU7VpZ7h/Yc/CyENo+/rq/idUJ3MMQ==\n-----END PUBLIC KEY-----\n', 1760501704222, 'kKMjjCtolnkK7ku3hQkpUQ==:gtJou57p9LWk8pH9:xvcHxk056oaRvuOQ702TYw==:lmiUVSjLgIcsItFzcQW9BosjcpoCr0cLQwvF+/sWKSK634WJ5UpVK6EldVRQyJ1b1e8Q3BUmJClGVkwU1HOHdP3C6csHnDSe4rxxFQ11pbwfT0hHXYDEFsfpjEmbTZ7UtanPl/NAqr68uggcCxkL9pM/7jltalef+vcWtQGRpHe9ec+nua+f591NWaiZEcCeq6SoZfp+3hSeTRwgDKibpOKowrI2eXfupiQIlbChX1pcCj8bwcmoM9nOE7WdwCWsFl0YN3KyhV4bzY9Dm/1djlhU4up/OC7+me8QTE0eXQxpTXf2OY+CXlR4retVIhjCtQ==', '2025-10-15 15:03:19', NULL, 1, '2025-10-15 04:15:04', 1),
	(7, 'Test99', 'Test99', '$2b$10$syKAbX1uPzblyYk7dy9ZeOZUFQYw3Ksfhgbz9m8c1B9eV6nai.9Q.', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE1mAkcHW6FhSGA3ytUJKB3u4eBavF\nO08qfBhGrLu0QZUpjrjbthMWgbMnM3MSp3M3VBUkgWkonoEuEVr3HwUrtw==\n-----END PUBLIC KEY-----\n', 1760501711717, 'eeWGYRFaDrORKtwU0aHR9w==:jd1FLS1K44eqckf+:xqkzPe6vWPCzMKkToNUJng==:1FFDa6Xlm8qC5GffBxBgwg+ZmlT48tUwgdHwSz1r5U4LofqOuteMOBd/LkvF6xb1MYojTHwIMYjc+ePbtT5gKMAhA6qPmloMGEdErOsalpsa1nYI6Eg3Cuc+26TfoIog5tTnHHZRaAFEcZUBrzr05Dyalz/f3JlrLWXKS8Z2U4K7hLN/R+VJgjoQ6y3NGdn/1hJbVUrR+grccWWp6nP7/qVi6d31QO46fXdn6GAWmqzYE4lLrCu0U5YWpNMTUGl2benY83QNAxf2Tx4u6EbshTKfpswM3cKN64HwGmo/OjC/H9BfngTj4KLYXAKNySwuyQ==', '2025-10-15 11:40:32', NULL, 1, '2025-10-15 04:15:11', 1),
	(8, 'Test12', 'Test12', '$2b$10$cnyb/mEFi0PnIBDBVJgen.NoNHamdxuUzU17y/OwMnNjIFKJnqIaW', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE7KiukLpJqIjuSbFdsqUmVy1bdAVN\nBXFuEb13Gm14kX9Sedvtd0vZQM10O3E1qXTOAjGxVojo+HkKybTzZdd7Qw==\n-----END PUBLIC KEY-----\n', 1760501723280, 'ro6V/qZKvk59KhBQlehlig==:MpYJqv1d3VHMNR+i:nPBH9anYdwJOtxYq9heM+Q==:wF+JJ9E29ldD3XtXxv7w8REdORoNPnMdov6p9/7MLtwFGsWvwgFMiKwbqLB3OcR1yP0LtYrES4OUnVFvClPKzM0yB+m9/myfPBWO41t+PiHGH7VHR00cbfn+a0+TbjUNmLC7Su5f0wTRLeIGGLn/sonHWrIFUruis+u03y7wSLWuckPyOu4zgrW5irCUBYVaqk02ykqgyn6RU754aGWRuVcW9RK8losI0L8C370fnArZnJcRl/+OHmm4OQXQ1GIcegOqNhwydGdiuRy8GRSQt1NGhJNdog6aZCOSA1BhYk1pLVkaEVeCGijkRhjGOA6Otw==', '2025-10-15 11:43:46', NULL, 1, '2025-10-15 04:15:23', 1),
	(9, 'TestKKP', 'TestKKP', '$2b$10$NFoON1.OhNd8oXbTQSMkMe8bB16YNKWcbzUWLwHiNW8Ds3iOVkrZe', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAETSvFEBxpQns3fTRnhCfRV1kt/uPQ\nHA4h1QFyD4DEux5TeQA/SlObzv181ThLRdRQzrwTkhRBtNvSNuyHPA4kJg==\n-----END PUBLIC KEY-----\n', 1760503068793, 'XAM1PLA0OlOEb8dveBDVKg==:H2ENnVB6KZSFXl5S:g9PVi5OGG/OkV8EGrsaDgA==:icP4NdXW4wVkRCXwdixtmkRiRG/uPbgf/9uUp/asKqCWYwpukYEI4R4IJhyhzTfWwf2QCHwQ9bpaYh9GqMauGp7yYHGab+QaZEfpDLNz5QQkUp1P+aXeIr6HB/Hr4aoGT34WVFufx/qzVPwwolAoBr/vJpUVF8+9PcSVqQqrNy2I4G5KUlP2E4WMK4bZxuQXHiTzgU2Erscra5KsVKSnFogW78KKA9NPUG2REhsI+ebMWzg2iaQphAXddZL19cUc01iNhYlTs2LDwf0jEyOmHRApd7Vnc1+49UFV8VtKMsllUQFwhkNR2a8KstXfdi2RyQ==', NULL, 'dmOVmKCbCxtzlW8iAAAp', 1, '2025-10-15 04:37:48', 1),
	(10, 'Test55', 'Test55', '$2b$10$MiEQI6N/leTa7IeiSRbCBOQUq7siuP.0zDMxOTmh9FE/JPRqnZcl.', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEyna/cnfPB8fMHKTOVJNJngRdFdQy\n2oUh5ZaNGiNFY2vGkmEojhAZoemHDcTyRRmViJCxtED8YWBDTyrvvBI72g==\n-----END PUBLIC KEY-----\n', 1760503075704, 'lJyoBp0yF7eJb77UWJemNQ==:EhmauJ329t/Exq5n:VPOIkWNQ8uEZEUQWe5TbqQ==:gwAxby+ZEpri2UnfcgAvYU8YkTf6DVaQNxr3cOfekKSvuVI9fvRcw+ha22CgDpT4dm21HCX7l95s0S21P6+VEU6v9SoA9OeVboue3GJE7MwF+DF2sXM0K4Pr4t8nXSedS7vwFxYRxvxBoruIR4gw086D3GzyHvZ8bPj+U2e39qg4fYxgmp0the+YkApOxOSdjiqIFVBk8ENTuFyjpGVZ63uMO2XrAwm6O+RuUp7ligsFpL1reIzAAe50tq4odusQnkrzfZa30k9ACnChqqsrOTSVXyYqoQjMNYnEN6D/YedwjJ3hko7Gqk0naytdhhsIiQ==', '2025-10-15 14:55:05', NULL, 1, '2025-10-15 04:37:55', 1),
	(11, 'test9', 'test9', '$2b$10$THm..VjoJ3KxyBSV5nLuDOaist8R0MfKfwuQKfLWZlvA6.oWTUCDe', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEnBeYi+VS7PsXHCe+u1mPOd4gkafp\nARCAVFbsZy+zXE9a07VyI4vn3+vY60FoYGdY2X/xuAc2MMPrRKJSa808LA==\n-----END PUBLIC KEY-----\n', 1760504382321, '4ybYiBFoQiEdOzf1UedL2A==:pozTAXpOwdA+UJyd:xjpJIjNNa2NdWZSvlsA08w==:vMYmdm01sbBiLArxA3uHQXG2++cWcOFa9ke8KhgzFjfj3U8DFUM8mB7Hx7ZK/tydqxGXXDP8r5VulfhYEVdVLA5HEQpPEauFdx+KsGlMv/Ic6I7jbbTKMFCv1DeX3pFZFbCIBsvkzpO1vW4XKbewk/bj4l10vvIuQUbjLu50EsfYxH4KltA88EMe0/LjjwQfNZzEPwtwrcHkPnKrkrVU8OGxZ9jXLSn/ETS4MfPxAD48X1qa6clW5UB59Dbv+MQP8H6koqbI31Oh00usfUh4AHfYtGb0GWm2zO/HDGSiHJX9HCOxzHh5Vx9BhmGGtArs/Q==', '2025-10-15 12:02:17', NULL, 1, '2025-10-15 04:59:42', 1),
	(13, 'test78', 'test78', '$2b$10$m2Oy2w73jCjnqvAeDnpnVO.isFqWZc8UxiASKW7M9UhDybPL4nJ3e', '/uploads/avatars/avatar-u13-1760513788720-725759135.jpg', '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAErfmhXMNOtB6f//ghhBDcRvFsNsdQ\nP21sr/1Wi7pFZPEdZRNTxnYYjflh2WgyfFy5gXBTMln4KbxhDh3XZzoDQg==\n-----END PUBLIC KEY-----\n', 1760507886000, 'UZFr02IvbV3h646OYUt+uw==:XRPm3X0RldNaAbyT:GeJOKz56UtgSki1N/5N+fQ==:/8RlqUHhqOuu/Z3KKKYt84wScJSURAQHPK5Y7lEpjG8rdsoOLGNDMFT+uO9C7MK55yx2f4Bz3tJQiEas6nmq6VoLDNbqAOuABp1/1PEjbbz8OV13wHT0/5knzTBb3R/pzGVu50RLJ5TJ6i40FhK3tcrEea55uMCj0tjxOJKXewYHIfT5SOw5Z/Zm+tc/1E5EqiVtHSDHnlK/XphXDZswaR9u4k7ExgA/t4EKG3Z84jxRiTAXS2LkqTpuDQhOXN9lAxujeBPeprxbgFttpj5vBKYzrn5rQziB7Mdx3zs2GSJIHVNdUcl1CKZtO84Mo8ZQgA==', '2025-10-15 15:05:41', NULL, 1, '2025-10-15 05:58:06', 1),
	(14, 'ttt', 'ttt', '$2b$10$PfEbBo5.U.xgjIP4gMctE.OL.qYiNIocAvW09zyrlUwdUXNj.mdlC', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEvWFkK2TfojToyChCPf1gQXBIJxFX\n0YFaiXSfZiTofYoMbHl1gjA0LDkjS0DV/W1aBdaOQbN7sFtJ881z2OPO6Q==\n-----END PUBLIC KEY-----\n', 1760511296957, 'nu6Tog6+JlL0kUbm0H5BqQ==:8cJsIX2pSIJikscx:KSS9gJDyj9bEnegsVJrMOg==:3u10PNRwZbOPu2VmSzasTHQy0hJpV28vLA0EutAyamn2HPQdxp8ccPOdWAzxksW0CgU7azzWTCrQ7DDy2DF28cOd/vkQ/mPhwxuKUQqJu1BFUSMUofmdLdlvgW1a8C4Ek2vUg6LZdA6gCKR27BxP/xSYWgCKKcnWmyynN0+0vRC+k7hoVHS6GxbjvkhHVdI8F5kt6DIsEV7cEb8Y+cG7MTmrvXcgo4pv14yOr4WDpMjMIaONJvKOLMXIBn1bG+hvHbv7rrf6HidKes0PQ3TKrBvMdlR1nc8vCy8DoQG0NAhxaJORYKDxUZ1dEpBDDA7MPg==', NULL, NULL, 1, '2025-10-15 06:54:56', 1),
	(15, 'test22', 'test22', '$2b$10$Upk2.82a6kir4Z/zHIq.PusKwYm8iMR/K3e23tykKEXSDkPTPdIZC', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEq0aqXYRBfq/nerVVI//SkF4Mo4mU\nn926UAGIN4U1m0+vHrNEtYHDRBlxSBi8oD3+8a2y9MxicOO6HjIb34fk2A==\n-----END PUBLIC KEY-----\n', 1760513466411, 'jlgmpgq4+qDBbU6ZZDM40A==:2qe2VwVOYzO6P+kz:U4kWdPTyWh2Ct8V3qMmTAw==:g6YIXvV9sokh3tZS3BTCDAQ8NkXODD+wz7mIsDCaQ+HG+YKuTmSmCT67PSjeVVr6W2oP2NyCx1nUBMV0sBWnneApmstqv5KWFrFKhH1gYsSJKySubRykRsoaQnk52gN2eKoXGJkAZly/WFvOLi0n46aqSqnkFSzB0fPUv4dYLKS+Ywc3SO9UOH5FzsryQH5O2a6GseYTTPvGKvv7xDxoALj3rh9iLt35EN8ncye1nKVQmY53I7CfdjyTIvRarViBAr0gZqy56MGwMH/27MkcRjHp3XhPL07o7r6crf1HvNIhgR66qPtnyBH4votQVjGn2w==', NULL, NULL, 1, '2025-10-15 07:31:06', 1),
	(16, 'Sho11', 'Sho11', '$2b$10$rgPB1ROOs5Qfj2M/2z5/furh8AB1sku2xmR/7cIASbIwLJ7H7.44u', NULL, '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEPPEdIiQaYknacJdEZOpdO+TO7btt\nLVdEGe7/cnTlksFGz4MxBWWn/Rbhh0uoom1ZSWPCp5LY9fbGO6wRX4p0iQ==\n-----END PUBLIC KEY-----\n', 1760514916959, '0mD1Hl05trNf4CqH1jjzeQ==:NMwZTfWLFrun/Yh9:LYP7ln6HDzR+fhuQmGxmXQ==:Ea6hCmZt658CfkF0JbYwqWMXWABYLCNLfiB+iuHsILQUqCl7KyLrLUUS6+7kAbT4xPogQ9xBtXRHKI00HwUAHtg0VtWDoLgtIO4poQiQAAnL5Fvzpg3fvPlgPZrcdQDxQU7V6B7nLCQ4W4LH9cUBy6knIMPjcEh8p+JYn48L7VuR3JdzqxGOrUCVMGug9cc95Ie1t4pcCyyLryac6ImKHt+twj888yEPdKvcQ7v3RItw5hQ9foxIEVugD/YBjx1xolEqD6lYrszvYfSc9DdUr6BvIrjXoEc+jIibBVBXX4d2ioopvzdLHR2JbVnhSDupEg==', '2025-10-15 15:05:42', NULL, 1, '2025-10-15 07:55:16', 1);

-- Dumping structure for table pj_network.user_roles
CREATE TABLE IF NOT EXISTS `user_roles` (
  `user_id` int(10) unsigned NOT NULL,
  `role_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `fk_user_roles_role_id_idx` (`role_id`),
  CONSTRAINT `fk_user_roles_role_id` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_roles_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table pj_network.user_roles: ~9 rows (approximately)
INSERT INTO `user_roles` (`user_id`, `role_id`) VALUES
	(5, 2),
	(6, 1),
	(7, 1),
	(8, 1),
	(9, 1),
	(10, 1),
	(11, 1),
	(13, 3),
	(14, 1),
	(15, 1),
	(16, 1);

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
