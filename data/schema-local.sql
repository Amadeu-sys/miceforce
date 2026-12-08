CREATE DATABASE IF NOT EXISTS game CHARACTER SET utf8mb4;
CREATE DATABASE IF NOT EXISTS ranking CHARACTER SET utf8mb4;
CREATE DATABASE IF NOT EXISTS log CHARACTER SET utf8mb4;
CREATE DATABASE IF NOT EXISTS forum CHARACTER SET utf8mb4;

CREATE TABLE IF NOT EXISTS game.maps (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(64) NOT NULL,
    xml MEDIUMTEXT NOT NULL,
    perm INT NOT NULL DEFAULT 0,
    yes INT NOT NULL DEFAULT 0,
    no INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.minigames (
    minioyun VARCHAR(255) NOT NULL,
    isim VARCHAR(64) NOT NULL,
    veri TEXT NOT NULL,
    PRIMARY KEY (minioyun, isim)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.lua_files (
    owner VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    file_number TINYINT UNSIGNED NOT NULL,
    data MEDIUMTEXT NOT NULL,
    PRIMARY KEY (owner, file_number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.tribe_history (
    tribe_code INT, js TEXT, time_stamp INT, typ INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.cafe_thread (
    id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT NOT NULL,
    title TEXT NOT NULL,
    post_count INT NOT NULL DEFAULT 0,
    last_player VARCHAR(64) NOT NULL DEFAULT '',
    time INT NOT NULL,
    language INT NOT NULL,
    moderated BOOLEAN NOT NULL DEFAULT FALSE,
    moderated_by VARCHAR(64) NOT NULL DEFAULT '',
    INDEX cafe_thread_language_time (language, time),
    INDEX cafe_thread_player (player_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.cafe_post (
    id INT PRIMARY KEY AUTO_INCREMENT,
    thread_id INT NOT NULL,
    player_id INT NOT NULL,
    message TEXT NOT NULL,
    time INT NOT NULL,
    vote INT NOT NULL DEFAULT 0,
    INDEX cafe_post_thread_time (thread_id, time),
    INDEX cafe_post_player (player_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS game.cafe_vote (
    id INT PRIMARY KEY AUTO_INCREMENT,
    voted_pid INT NOT NULL,
    post_id INT NOT NULL,
    pid INT NOT NULL,
    puan INT NOT NULL,
    UNIQUE KEY cafe_vote_post_voter (post_id, pid),
    INDEX cafe_vote_recipient (voted_pid, post_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ranking.bot (
    id INT PRIMARY KEY, title INT, name VARCHAR(64), look VARCHAR(255), x INT, y INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ranking.bot_shop (
    id INT PRIMARY KEY, bot_id INT, type_item INT, code INT, coin_type INT, howmuch INT, piece INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.chat (
    name VARCHAR(64), room VARCHAR(255), message TEXT, time_stamp INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.login (
    name VARCHAR(64), ip VARCHAR(45), time_stamp INT, dil VARCHAR(12),
    city VARCHAR(128), country VARCHAR(128), tz VARCHAR(128),
    INDEX name_time (name, time_stamp), INDEX ip_time (ip, time_stamp)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.pm (
    name VARCHAR(64), message TEXT, sent_to VARCHAR(64), time_stamp INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.ip (
    ip VARCHAR(45) PRIMARY KEY, isp VARCHAR(255), dil VARCHAR(12),
    city VARCHAR(128), country VARCHAR(128), tz VARCHAR(128)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.mod_chat (
    name VARCHAR(64), message TEXT, type INT, time_stamp INT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.hole (
    data MEDIUMTEXT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.mayor (
    playerCode INT PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    look VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    vote_count INT NOT NULL DEFAULT 0,
    dil VARCHAR(12) NOT NULL,
    time_stamp INT NOT NULL,
    message2 TEXT NOT NULL,
    renk INT NOT NULL,
    INDEX mayor_name (name),
    INDEX mayor_language_votes (dil, vote_count, time_stamp)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log.mayor_vote (
    playerCode INT PRIMARY KEY,
    votedPlayer VARCHAR(64) NOT NULL
) ENGINE=InnoDB;

-- Local tables for the forum fields read by MiceForce.
CREATE TABLE IF NOT EXISTS forum.xf_user (
    user_id INT PRIMARY KEY,
    username VARCHAR(64) NOT NULL,
    trophy_points INT NOT NULL DEFAULT 0,
    UNIQUE KEY forum_username (username)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS forum.xf_user_profile (
    user_id INT PRIMARY KEY,
    dob_day INT NOT NULL DEFAULT 0,
    dob_month INT NOT NULL DEFAULT 0,
    dob_year INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS forum.xf_kl_ui_username_changes (
    user_id INT NOT NULL,
    old_username VARCHAR(64) NOT NULL,
    change_date INT NOT NULL,
    INDEX forum_changes_user (user_id)
) ENGINE=InnoDB;
