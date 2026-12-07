--------------------------------------------GOLD--------------------------------------------------
-----------------------------------------------district--------------------------------------------

select * 
into Gold.district
from silver.district

alter table gold.district
alter column district_id int not null

alter table gold.district
add constraint  PK_district primary key ([district_id])



-------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS gold.dim_account_customer;
CREATE TABLE gold.dim_account_customer (
    account_id          INT PRIMARY KEY,
    account_open_date   DATE,
    statement_frequency VARCHAR(50),
    account_district_id INT,
    owner_client_id     INT,
    owner_district_id   INT,
    total_disp_users    INT,
    has_disponent       BIT,
    card_type           VARCHAR(30),
    card_issued_date    DATE
);

WITH disp_summary AS (
    SELECT
        account_id,
        COUNT(*) AS total_disp_users,
        MAX(CASE WHEN UPPER([type]) = 'DISPONENT' THEN 1 ELSE 0 END) AS has_disponent
    FROM silver.disp
    GROUP BY account_id
)
INSERT INTO gold.dim_account_customer
SELECT
    a.account_id,
    a.[date] AS account_open_date,
    a.frequency AS statement_frequency,
    a.district_id AS account_district_id,
    c.client_id AS owner_client_id,
    c.district_id AS owner_district_id,
    ISNULL(ds.total_disp_users, 1) AS total_disp_users,
    CAST(ISNULL(ds.has_disponent, 0) AS BIT) AS has_disponent,
    ISNULL(cd.[type], 'No Card') AS card_type,
    cd.issued AS card_issued_date
FROM silver.account a
LEFT JOIN silver.disp d
    ON a.account_id = d.account_id
   AND UPPER(d.[type]) = 'OWNER'
LEFT JOIN silver.client c
    ON d.client_id = c.client_id
LEFT JOIN disp_summary ds
    ON a.account_id = ds.account_id
LEFT JOIN silver.card cd
    ON d.disp_id = cd.disp_id;
GO

--------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS gold.fact_loans;
CREATE TABLE gold.fact_loans (
    loan_id         INT PRIMARY KEY,
    account_id      INT,
    district_id     INT,
    loan_date       DATE,
    loan_amount     DECIMAL(18,2),
    duration_months INT,
    monthly_payment DECIMAL(18,2),
    loan_status     CHAR(1),
    status_label    VARCHAR(50),
    contract_state  VARCHAR(20),
    is_problem_loan BIT
);

INSERT INTO gold.fact_loans
SELECT
    l.loan_id,
    l.account_id,
    a.account_district_id AS district_id,
    l.[date] AS loan_date,
    l.amount AS loan_amount,
    l.duration AS duration_months,
    l.payments AS monthly_payment,
    l.[status] AS loan_status,
    CASE l.[status]
        WHEN 'A' THEN 'Finished - Paid'
        WHEN 'B' THEN 'Finished - Unpaid (Default)'
        WHEN 'C' THEN 'Running - OK'
        WHEN 'D' THEN 'Running - In Debt'
        ELSE 'Unknown'
    END AS status_label,
    CASE
        WHEN l.[status] IN ('A', 'B') THEN 'Finished'
        WHEN l.[status] IN ('C', 'D') THEN 'Running'
        ELSE 'Unknown'
    END AS contract_state,
    CAST(CASE WHEN l.[status] IN ('B', 'D') THEN 1 ELSE 0 END AS BIT) AS is_problem_loan
FROM silver.loan l
LEFT JOIN gold.dim_account_customer a
    ON l.account_id = a.account_id;
GO

--------------------------------------------------------------------------------------------------


DROP TABLE IF EXISTS gold.fact_transactions;
CREATE TABLE gold.fact_transactions (
    trans_id      INT PRIMARY KEY,
    account_id    INT,
    district_id   INT,
    trans_date    DATE,
    trans_type    VARCHAR(30),
    operation     VARCHAR(50),
    k_symbol      VARCHAR(50),
    amount        DECIMAL(18,2),
    signed_amount DECIMAL(18,2),
    balance_after DECIMAL(18,2)
);

INSERT INTO gold.fact_transactions
SELECT
    t.trans_id,
    t.account_id,
    a.account_district_id AS district_id,
    t.[date] AS trans_date,
    t.[type] AS trans_type,
    t.operation,
    t.k_symbol,
    t.amount,
    CASE
        WHEN UPPER(t.[type]) LIKE '%CREDIT%' OR UPPER(t.[type]) = 'PRIJEM' THEN t.amount
        ELSE -t.amount
    END AS signed_amount,
    t.balance AS balance_after
FROM silver.trans t
LEFT JOIN gold.dim_account_customer a
    ON t.account_id = a.account_id;
GO

--------------------------------------------------------------------------------------------------


CREATE TABLE gold.dim_date (
    date_key         INT PRIMARY KEY,          -- صيغة YYYYMMDD مثال: 19950324
    full_date        DATE NOT NULL UNIQUE,
    [year]           INT NOT NULL,
    quarter_num      INT NOT NULL,
    quarter_name     VARCHAR(10) NOT NULL,     -- مثال: Q1, Q2
    month_num        INT NOT NULL,
    month_name       VARCHAR(20) NOT NULL,     -- مثال: January
    year_month       CHAR(7) NOT NULL,         -- مثال: 1995-03
    day_of_month     INT NOT NULL,
    day_of_week_num  INT NOT NULL,
    day_of_week_name VARCHAR(20) NOT NULL,
    is_weekend       BIT NOT NULL
);
GO

DECLARE @start_date DATE, @end_date DATE;

-- تحديد أصغر وأكبر تاريخ فعلي موجود في جداول الوقائع والحسابات
SELECT 
    @start_date = MIN(min_dt),
    @end_date   = MAX(max_dt)
FROM (
    SELECT MIN(account_open_date) AS min_dt, MAX(account_open_date) AS max_dt FROM gold.dim_account_customer
    UNION ALL
    SELECT MIN(loan_date), MAX(loan_date) FROM gold.fact_loans
    UNION ALL
    SELECT MIN(trans_date), MAX(trans_date) FROM gold.fact_transactions
) bounds;

-- لو الجداول فاضية لأي سبب، نضع نطاق افتراضي لفترة بيانات Berka
SET @start_date = ISNULL(@start_date, '1993-01-01');
SET @end_date   = ISNULL(@end_date, '1998-12-31');

;WITH DateSeries AS (
    SELECT @start_date AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt)
    FROM DateSeries
    WHERE dt < @end_date
)
INSERT INTO gold.dim_date (
    date_key,
    full_date,
    [year],
    quarter_num,
    quarter_name,
    month_num,
    month_name,
    year_month,
    day_of_month,
    day_of_week_num,
    day_of_week_name,
    is_weekend
)
SELECT
    CAST(CONVERT(CHAR(8), dt, 112) AS INT) AS date_key,
    dt AS full_date,
    YEAR(dt) AS [year],
    DATEPART(QUARTER, dt) AS quarter_num,
    'Q' + CAST(DATEPART(QUARTER, dt) AS VARCHAR(1)) AS quarter_name,
    MONTH(dt) AS month_num,
    DATENAME(MONTH, dt) AS month_name,
    CONVERT(CHAR(7), dt, 120) AS year_month,
    DAY(dt) AS day_of_month,
    DATEPART(WEEKDAY, dt) AS day_of_week_num,
    DATENAME(WEEKDAY, dt) AS day_of_week_name,
    CAST(CASE WHEN DATENAME(WEEKDAY, dt) IN ('Saturday', 'Sunday') THEN 1 ELSE 0 END AS BIT) AS is_weekend
FROM DateSeries
OPTION (MAXRECURSION 0);
GO

-- تحقق سريع من نطاق التواريخ وعدد الأيام
SELECT 
    COUNT(*) AS total_days,
    MIN(full_date) AS min_date,
    MAX(full_date) AS max_date
FROM gold.dim_date;
GO


USE BerkaBankDB;
GO

-- =========================================================
-- 1. ربط gold.dim_account_customer مع gold.dim_district
-- =========================================================
ALTER TABLE gold.dim_account_customer
ADD CONSTRAINT FK_dim_account_customer_acc_district
FOREIGN KEY (account_district_id) REFERENCES gold.dim_district(district_id);

ALTER TABLE gold.dim_account_customer
ADD CONSTRAINT FK_dim_account_customer_owner_district
FOREIGN KEY (owner_district_id) REFERENCES gold.dim_district(district_id);
GO

-- =========================================================
-- 2. ربط gold.fact_loans مع الأبعاد التلاتة
-- =========================================================
ALTER TABLE gold.fact_loans
ADD CONSTRAINT FK_fact_loans_account
FOREIGN KEY (account_id) REFERENCES gold.dim_account_customer(account_id);

ALTER TABLE gold.fact_loans
ADD CONSTRAINT FK_fact_loans_district
FOREIGN KEY (district_id) REFERENCES gold.dim_district(district_id);

ALTER TABLE gold.fact_loans
ADD CONSTRAINT FK_fact_loans_date
FOREIGN KEY (loan_date) REFERENCES gold.dim_date(full_date);
GO

-- =========================================================
-- 3. ربط gold.fact_transactions مع الأبعاد التلاتة
-- =========================================================
ALTER TABLE gold.fact_transactions
ADD CONSTRAINT FK_fact_transactions_account
FOREIGN KEY (account_id) REFERENCES gold.dim_account_customer(account_id);

ALTER TABLE gold.fact_transactions
ADD CONSTRAINT FK_fact_transactions_district
FOREIGN KEY (district_id) REFERENCES gold.dim_district(district_id);

ALTER TABLE gold.fact_transactions
ADD CONSTRAINT FK_fact_transactions_date
FOREIGN KEY (trans_date) REFERENCES gold.dim_date(full_date);
GO

-- =========================================================
-- 4. إضافة Non-Clustered Indexes على أعمدة الـ Foreign Keys
-- (SQL Server لا ينشئ Index تلقائياً للـ FK، وده بيسرّع الـ Joins جداً)
-- =========================================================
CREATE INDEX IX_dim_account_customer_acc_district   ON gold.dim_account_customer(account_district_id);
CREATE INDEX IX_dim_account_customer_owner_district ON gold.dim_account_customer(owner_district_id);

CREATE INDEX IX_fact_loans_account_id  ON gold.fact_loans(account_id);
CREATE INDEX IX_fact_loans_district_id ON gold.fact_loans(district_id);
CREATE INDEX IX_fact_loans_loan_date   ON gold.fact_loans(loan_date);

CREATE INDEX IX_fact_transactions_account_id  ON gold.fact_transactions(account_id);
CREATE INDEX IX_fact_transactions_district_id ON gold.fact_transactions(district_id);
CREATE INDEX IX_fact_transactions_trans_date  ON gold.fact_transactions(trans_date);
GO

-- =========================================================
-- 5. التحقق من تسجيل كل الـ Foreign Keys في الداتابيز
-- =========================================================
SELECT 
    fk.name AS foreign_key_name,
    OBJECT_SCHEMA_NAME(fk.parent_object_id) + '.' + OBJECT_NAME(fk.parent_object_id) AS child_table,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS child_column,
    OBJECT_SCHEMA_NAME(fk.referenced_object_id) + '.' + OBJECT_NAME(fk.referenced_object_id) AS parent_table,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS parent_column
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc 
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'gold'
ORDER BY child_table, foreign_key_name;
GO