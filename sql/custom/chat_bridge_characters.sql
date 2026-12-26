-- Characters database. Tables of the bridge between General and the outside chats (Chat.Bridge.Enable).
CREATE TABLE IF NOT EXISTS `chat_bridge_in` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sender` varchar(48) NOT NULL,
  `message` varchar(255) NOT NULL,
  `src` varchar(8) NOT NULL DEFAULT '' COMMENT 'source of the line, empty for the launcher',
  `gm` tinyint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `chat_bridge_out` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sent_at` bigint unsigned NOT NULL COMMENT 'unix time',
  `guid` bigint unsigned NOT NULL,
  `account` int unsigned NOT NULL,
  `name` varchar(24) NOT NULL,
  `race` tinyint unsigned NOT NULL,
  `class` tinyint unsigned NOT NULL,
  `team` tinyint unsigned NOT NULL COMMENT '0 Alliance, 1 Horde',
  `level` tinyint unsigned NOT NULL,
  `message` varchar(511) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
