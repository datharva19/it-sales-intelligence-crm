-- IT Sales Intelligence CRM | MySQL 8.0 starter schema
-- All names and seed values are synthetic. This is a proposed data model, not a deployed database.
CREATE DATABASE IF NOT EXISTS it_sales_intelligence;
USE it_sales_intelligence;

CREATE TABLE IF NOT EXISTS organizations (
  organization_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  organization_name VARCHAR(180) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS app_users (
  user_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  organization_id BIGINT UNSIGNED NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL,
  role_name VARCHAR(60) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_org_email (organization_id, email),
  CONSTRAINT fk_user_org FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS accounts (
  account_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  organization_id BIGINT UNSIGNED NOT NULL,
  company_name VARCHAR(180) NOT NULL,
  domain VARCHAR(190) NULL,
  industry VARCHAR(100) NULL,
  hq_city VARCHAR(100) NULL,
  company_size_band VARCHAR(40) NULL,
  fit_status ENUM('EARLY_REVIEW','LOW','MEDIUM','HIGH') NOT NULL DEFAULT 'EARLY_REVIEW',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY ix_account_org_name (organization_id, company_name),
  CONSTRAINT fk_account_org FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_catalog (
  service_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  organization_id BIGINT UNSIGNED NOT NULL,
  service_name VARCHAR(140) NOT NULL,
  service_category VARCHAR(80) NOT NULL,
  discovery_prompts TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_service_org FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS source_records (
  source_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  source_type ENUM('COMPANY_WEBSITE','CAREERS_PAGE','PUBLIC_ANNOUNCEMENT','NEWS','CUSTOMER_NOTE','OTHER') NOT NULL,
  source_title VARCHAR(240) NOT NULL,
  source_url TEXT NULL,
  excerpt TEXT NULL,
  published_at DATETIME NULL,
  observed_at DATETIME NOT NULL,
  permission_status ENUM('PUBLIC_OR_APPROVED','CONSENTED','RESTRICTED','UNKNOWN') NOT NULL DEFAULT 'UNKNOWN',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_source_account_observed (account_id, observed_at),
  CONSTRAINT fk_source_account FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS account_signals (
  signal_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  source_id BIGINT UNSIGNED NULL,
  signal_type VARCHAR(80) NOT NULL,
  signal_title VARCHAR(180) NOT NULL,
  signal_summary TEXT NOT NULL,
  confidence ENUM('LOW','MEDIUM','HIGH') NOT NULL DEFAULT 'LOW',
  verification_status ENUM('UNREVIEWED','VERIFIED','DISMISSED','NEEDS_RESEARCH','STALE') NOT NULL DEFAULT 'UNREVIEWED',
  observed_at DATETIME NOT NULL,
  reviewed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_signal_account_status (account_id, verification_status),
  CONSTRAINT fk_signal_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_signal_source FOREIGN KEY (source_id) REFERENCES source_records(source_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS need_hypotheses (
  hypothesis_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  signal_id BIGINT UNSIGNED NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  hypothesis_text TEXT NOT NULL,
  confidence ENUM('LOW','MEDIUM','HIGH') NOT NULL DEFAULT 'LOW',
  status ENUM('PROPOSED','VALIDATED_WITH_CUSTOMER','DISMISSED','NEEDS_RESEARCH') NOT NULL DEFAULT 'PROPOSED',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_hyp_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_hyp_signal FOREIGN KEY (signal_id) REFERENCES account_signals(signal_id),
  CONSTRAINT fk_hyp_service FOREIGN KEY (service_id) REFERENCES service_catalog(service_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stakeholder_roles (
  stakeholder_role_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  role_title VARCHAR(140) NOT NULL,
  contact_name VARCHAR(140) NULL,
  identity_status ENUM('TO_IDENTIFY','UNVERIFIED','VERIFIED') NOT NULL DEFAULT 'TO_IDENTIFY',
  source_id BIGINT UNSIGNED NULL,
  verified_by BIGINT UNSIGNED NULL,
  verified_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_role_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_role_source FOREIGN KEY (source_id) REFERENCES source_records(source_id),
  CONSTRAINT fk_role_verifier FOREIGN KEY (verified_by) REFERENCES app_users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS opportunities (
  opportunity_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  owner_user_id BIGINT UNSIGNED NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  opportunity_name VARCHAR(180) NOT NULL,
  stage ENUM('DISCOVERY','QUALIFICATION','PROPOSAL','NEGOTIATION','WON','LOST') NOT NULL DEFAULT 'DISCOVERY',
  estimated_value DECIMAL(15,2) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  closed_at DATETIME NULL,
  CONSTRAINT fk_opp_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_opp_owner FOREIGN KEY (owner_user_id) REFERENCES app_users(user_id),
  CONSTRAINT fk_opp_service FOREIGN KEY (service_id) REFERENCES service_catalog(service_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS next_actions (
  next_action_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  opportunity_id BIGINT UNSIGNED NULL,
  owner_user_id BIGINT UNSIGNED NOT NULL,
  action_text VARCHAR(500) NOT NULL,
  due_at DATETIME NOT NULL,
  status ENUM('OPEN','COMPLETED','CANCELLED') NOT NULL DEFAULT 'OPEN',
  completed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_next_action_due (due_at, status),
  CONSTRAINT fk_action_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_action_opportunity FOREIGN KEY (opportunity_id) REFERENCES opportunities(opportunity_id),
  CONSTRAINT fk_action_owner FOREIGN KEY (owner_user_id) REFERENCES app_users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS account_brief_sessions (
  session_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  search_started_at DATETIME NOT NULL,
  opened_at DATETIME NOT NULL,
  decision ENUM('PURSUE','HOLD','RESEARCH_FURTHER') NULL,
  decision_at DATETIME NULL,
  KEY ix_brief_opened (opened_at),
  CONSTRAINT fk_brief_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_brief_user FOREIGN KEY (user_id) REFERENCES app_users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS signal_reviews (
  signal_review_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  signal_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  review_status ENUM('VERIFIED','DISMISSED','NEEDS_RESEARCH','STALE') NOT NULL,
  reviewed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY ix_signal_review_latest (signal_id, reviewed_at),
  CONSTRAINT fk_review_signal FOREIGN KEY (signal_id) REFERENCES account_signals(signal_id),
  CONSTRAINT fk_review_user FOREIGN KEY (user_id) REFERENCES app_users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS case_studies (
  case_study_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  organization_id BIGINT UNSIGNED NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  industry VARCHAR(100) NOT NULL,
  customer_size_band VARCHAR(40) NULL,
  approved BOOLEAN NOT NULL DEFAULT FALSE,
  permission_valid_until DATE NULL,
  summary TEXT NOT NULL,
  CONSTRAINT fk_case_org FOREIGN KEY (organization_id) REFERENCES organizations(organization_id),
  CONSTRAINT fk_case_service FOREIGN KEY (service_id) REFERENCES service_catalog(service_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ai_discovery_drafts (
  ai_draft_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  requested_by BIGINT UNSIGNED NOT NULL,
  model_name VARCHAR(120) NOT NULL,
  prompt_version VARCHAR(40) NOT NULL,
  source_ids JSON NOT NULL,
  response_payload JSON NOT NULL,
  review_status ENUM('PENDING','ACCEPTED','EDITED','DISCARDED') NOT NULL DEFAULT 'PENDING',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ai_account FOREIGN KEY (account_id) REFERENCES accounts(account_id),
  CONSTRAINT fk_ai_user FOREIGN KEY (requested_by) REFERENCES app_users(user_id)
) ENGINE=InnoDB;

-- Optional synthetic starter rows (illustrative only)
INSERT INTO organizations (organization_id, organization_name) VALUES (1,'Demo IT Integrator')
  ON DUPLICATE KEY UPDATE organization_name=VALUES(organization_name);
INSERT INTO app_users (user_id, organization_id, full_name, email, role_name) VALUES
  (1,1,'Demo Sales User','sales.demo@example.test','SALES')
  ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);
INSERT INTO service_catalog (service_id, organization_id, service_name, service_category, discovery_prompts) VALUES
  (1,1,'Cloud Security Assessment','Cybersecurity','Cloud footprint, identity controls, workload exposure and security ownership.'),
  (2,1,'IAM / PAM','Identity Security','Privileged account inventory, MFA coverage and access reviews.'),
  (3,1,'SOC Services','Managed Services','Monitoring coverage, incident response ownership and reporting needs.')
  ON DUPLICATE KEY UPDATE service_name=VALUES(service_name);
INSERT INTO accounts (account_id, organization_id, company_name, domain, industry, hq_city, company_size_band, fit_status) VALUES
  (1,1,'Meridian Capital Services','meridian.example.test','Financial Services','Mumbai','Illustrative Mid-market','MEDIUM'),
  (2,1,'Northstar Lending Group','northstar.example.test','NBFC','Pune','Illustrative Mid-market','EARLY_REVIEW'),
  (3,1,'Cedarline Payments','cedarline.example.test','FinTech','Bengaluru','Illustrative Mid-market','EARLY_REVIEW')
  ON DUPLICATE KEY UPDATE company_name=VALUES(company_name);

-- Synthetic workflow events for KPI exploration (not real account activity).
INSERT INTO source_records (source_id, account_id, source_type, source_title, source_url, excerpt, published_at, observed_at, permission_status) VALUES
  (1,1,'CAREERS_PAGE','Demo cloud-security hiring signal','https://example.test/demo-careers','Illustrative synthetic signal only.', '2026-11-30 00:00:00','2026-12-01 09:00:00','PUBLIC_OR_APPROVED')
  ON DUPLICATE KEY UPDATE source_title=VALUES(source_title);
INSERT INTO account_signals (signal_id, account_id, source_id, signal_type, signal_title, signal_summary, confidence, verification_status, observed_at, reviewed_at) VALUES
  (1,1,1,'TECH_HIRING','Cloud security hiring activity','Illustrative hiring signal; does not establish a purchase requirement.','MEDIUM','VERIFIED','2026-12-01 09:00:00','2026-12-02 11:00:00')
  ON DUPLICATE KEY UPDATE signal_title=VALUES(signal_title);
INSERT INTO signal_reviews (signal_review_id, signal_id, user_id, review_status, reviewed_at) VALUES
  (1,1,1,'VERIFIED','2026-12-02 11:00:00')
  ON DUPLICATE KEY UPDATE review_status=VALUES(review_status);
INSERT INTO account_brief_sessions (session_id, account_id, user_id, search_started_at, opened_at, decision, decision_at) VALUES
  (1,1,1,'2026-12-03 10:00:00','2026-12-03 10:03:00','PURSUE','2026-12-03 10:42:00'),
  (2,2,1,'2026-12-06 10:00:00','2026-12-06 10:03:00','HOLD','2026-12-06 10:55:00'),
  (3,3,1,'2026-12-10 10:00:00','2026-12-10 10:02:00','RESEARCH_FURTHER','2026-12-10 10:36:00'),
  (4,1,1,'2026-11-01 09:00:00','2026-11-01 09:05:00','PURSUE','2026-11-01 09:42:00'),
  (5,2,1,'2026-11-03 09:00:00','2026-11-03 09:04:00','PURSUE','2026-11-03 09:55:00')
  ON DUPLICATE KEY UPDATE decision=VALUES(decision);
INSERT INTO opportunities (opportunity_id, account_id, owner_user_id, service_id, opportunity_name, stage, created_at) VALUES
  (1,1,1,1,'Demo cloud-security discovery','DISCOVERY','2026-11-10 10:00:00')
  ON DUPLICATE KEY UPDATE opportunity_name=VALUES(opportunity_name);
INSERT INTO next_actions (next_action_id, account_id, opportunity_id, owner_user_id, action_text, due_at, status, completed_at) VALUES
  (1,1,1,1,'Demo: validate stakeholder role','2026-12-10 12:00:00','COMPLETED','2026-12-09 16:00:00'),
  (2,2,NULL,1,'Demo: prepare discovery questions','2026-12-12 12:00:00','COMPLETED','2026-12-14 10:00:00')
  ON DUPLICATE KEY UPDATE action_text=VALUES(action_text);

-- Query 1: Account qualification completion rate.
SELECT
  COUNT(DISTINCT CASE WHEN decision IS NOT NULL THEN session_id END) / NULLIF(COUNT(DISTINCT session_id),0) AS qualification_completion_rate
FROM account_brief_sessions
WHERE opened_at >= CURRENT_DATE - INTERVAL 30 DAY;

-- Query 2: Median minutes from search start to saved account decision (MySQL 8 window functions).
WITH durations AS (
  SELECT TIMESTAMPDIFF(SECOND, search_started_at, decision_at) / 60.0 AS minutes_to_decision
  FROM account_brief_sessions
  WHERE decision_at IS NOT NULL
    AND decision_at >= CURRENT_DATE - INTERVAL 90 DAY
), ranked AS (
  SELECT minutes_to_decision,
         ROW_NUMBER() OVER (ORDER BY minutes_to_decision) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM durations
)
SELECT AVG(minutes_to_decision) AS median_minutes_to_qualification
FROM ranked
WHERE rn IN (FLOOR((total_rows + 1) / 2), FLOOR((total_rows + 2) / 2));

-- Query 3: Latest signal-review status, then verified / reviewed rate.
WITH latest_review AS (
  SELECT signal_id, review_status,
         ROW_NUMBER() OVER (PARTITION BY signal_id ORDER BY reviewed_at DESC, signal_review_id DESC) AS rn
  FROM signal_reviews
  WHERE reviewed_at >= CURRENT_DATE - INTERVAL 90 DAY
)
SELECT
  SUM(review_status='VERIFIED') / NULLIF(COUNT(*),0) AS signal_verification_rate,
  SUM(review_status='DISMISSED') AS dismissed_signal_count,
  COUNT(*) AS reviewed_signal_count
FROM latest_review
WHERE rn=1;

-- Query 4: Pursued accounts that created an opportunity within 30 days.
-- Only include pursued accounts whose 30-day observation window has elapsed.
WITH pursued AS (
  SELECT account_id, MAX(decision_at) AS pursued_at
  FROM account_brief_sessions
  WHERE decision='PURSUE'
    AND decision_at >= CURRENT_DATE - INTERVAL 120 DAY
    AND decision_at <= CURRENT_DATE - INTERVAL 30 DAY
  GROUP BY account_id
), converted AS (
  SELECT DISTINCT p.account_id
  FROM pursued p
  JOIN opportunities o
    ON o.account_id=p.account_id
   AND o.created_at >= p.pursued_at
   AND o.created_at < p.pursued_at + INTERVAL 30 DAY
)
SELECT
  (SELECT COUNT(*) FROM converted) / NULLIF((SELECT COUNT(*) FROM pursued),0) AS qualified_account_to_opportunity_rate;

-- Query 5: On-time next-step completion rate for tasks due in the last 30 days.
SELECT
  SUM(status='COMPLETED' AND completed_at <= due_at) / NULLIF(COUNT(*),0) AS on_time_next_step_completion_rate,
  SUM(status='COMPLETED' AND completed_at > due_at) AS late_completed_tasks,
  COUNT(*) AS tasks_due
FROM next_actions
WHERE due_at >= CURRENT_DATE - INTERVAL 30 DAY
  AND due_at < CURRENT_DATE + INTERVAL 1 DAY;
