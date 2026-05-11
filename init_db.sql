-- ── Face Recognition System – MySQL Setup ─────────────────────────────────────
-- Run this once to prepare the database.
-- SQLAlchemy will also auto-create tables on first startup, but this script
-- lets you customise collation / charset and add extra indexes if needed.

CREATE DATABASE IF NOT EXISTS face_recognition_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE face_recognition_db;

-- ── users ─────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id         INT          NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── face_encodings ────────────────────────────────────────────────────────────
-- `encoding` stores a JSON array of 128 float values (face_recognition 128-d vector)
CREATE TABLE IF NOT EXISTS face_encodings (
    id         INT      NOT NULL AUTO_INCREMENT,
    user_id    INT      NOT NULL,
    encoding   LONGTEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_face_encodings_user_id (user_id),
    CONSTRAINT fk_face_encodings_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── optional: dedicated API user (run as MySQL root) ─────────────────────────
-- CREATE USER IF NOT EXISTS 'faceapi'@'%' IDENTIFIED BY 'StrongPassword!';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON face_recognition_db.* TO 'faceapi'@'%';
-- FLUSH PRIVILEGES;
