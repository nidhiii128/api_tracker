-- ============================================================
--  api_tracker  ·  Full Setup Script
--  Run this in MySQL before starting the Flask app
-- ============================================================

CREATE DATABASE IF NOT EXISTS api_tracker;
USE api_tracker;

-- ── Tables ──────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS client (
    client_id    INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(150) NOT NULL,
    organization VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS api (
    api_id   INT AUTO_INCREMENT PRIMARY KEY,
    api_name VARCHAR(100) NOT NULL,
    version  VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS api_key (
    key_id           INT AUTO_INCREMENT PRIMARY KEY,
    client_id        INT NOT NULL,
    issued_date      DATE NOT NULL,
    limit_per_minute INT NOT NULL DEFAULT 60,
    status           VARCHAR(20) NOT NULL DEFAULT 'active',
    FOREIGN KEY (client_id) REFERENCES client(client_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS request_log (
    request_id      INT AUTO_INCREMENT PRIMARY KEY,
    key_id          INT NOT NULL,
    api_id          INT NOT NULL,
    request_time    DATETIME NOT NULL,
    response_status VARCHAR(50) NOT NULL,
    FOREIGN KEY (key_id) REFERENCES api_key(key_id) ON DELETE CASCADE,
    FOREIGN KEY (api_id) REFERENCES api(api_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS violation (
    violation_id   INT AUTO_INCREMENT PRIMARY KEY,
    key_id         INT NOT NULL,
    violation_time DATETIME NOT NULL,
    reason         VARCHAR(255) NOT NULL,
    FOREIGN KEY (key_id) REFERENCES api_key(key_id) ON DELETE CASCADE
);

-- ── Trigger: Auto-generate API key on client insert ──────────

DELIMITER $$

DROP TRIGGER IF EXISTS after_client_insert$$

CREATE TRIGGER after_client_insert
AFTER INSERT ON client
FOR EACH ROW
BEGIN
    INSERT INTO api_key (client_id, issued_date, limit_per_minute, status)
    VALUES (NEW.client_id, CURDATE(), 60, 'active');
END$$

DELIMITER ;

-- ── Sample Data ───────────────────────────────────────────────

-- APIs
INSERT INTO api (api_name, version) VALUES
    ('Weather API', '1.0'),
    ('Payment Gateway', '2.3'),
    ('User Auth Service', '3.1'),
    ('Analytics Engine', '1.5')
ON DUPLICATE KEY UPDATE api_name = api_name;

-- Sample clients (trigger will auto-create their API keys)
INSERT INTO client (name, email, organization) VALUES
    ('Alice Johnson', 'alice@acme.com', 'Acme Corp'),
    ('Bob Smith',     'bob@techco.io',  'TechCo'),
    ('Carol White',   'carol@startup.ai','StartupAI');

-- Sample request logs (after keys exist)
INSERT INTO request_log (key_id, api_id, request_time, response_status) VALUES
    (1, 1, NOW() - INTERVAL 5 MINUTE,  '200 OK'),
    (1, 2, NOW() - INTERVAL 4 MINUTE,  '200 OK'),
    (2, 3, NOW() - INTERVAL 3 MINUTE,  '401 Unauthorized'),
    (3, 1, NOW() - INTERVAL 2 MINUTE,  '200 OK'),
    (1, 4, NOW() - INTERVAL 1 MINUTE,  '429 Too Many Requests');

-- Sample violation
INSERT INTO violation (key_id, violation_time, reason) VALUES
    (1, NOW() - INTERVAL 1 MINUTE, 'Rate limit exceeded: 60 requests/min threshold breached');

-- ── Done ──────────────────────────────────────────────────────
SELECT 'Setup complete! api_tracker database is ready.' AS status;
