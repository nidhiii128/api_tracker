# API Usage & Rate Limiting Tracking System
### Flask + MySQL Web UI

---

## Project Structure

```
api_tracker_ui/
├── app.py                  ← Flask backend (all routes)
├── requirements.txt        ← Python dependencies
├── setup.sql               ← Database + trigger + sample data
├── templates/
│   ├── base.html           ← Shared layout + navbar
│   ├── index.html          ← Overview / home page
│   ├── register.html       ← Client registration form
│   ├── simulate.html       ← API request simulation form
│   ├── admin.html          ← Admin dashboard (tabbed)
│   └── monitoring.html     ← JOIN-based monitoring view
└── static/
    ├── css/style.css       ← Full dark theme styles
    └── js/main.js          ← Tab switching + key lookup
```

---

## Setup Instructions

### 1. Set up the Database

Open MySQL and run the setup script:

```bash
mysql -u root -p < setup.sql
```

Or paste the contents of `setup.sql` directly into MySQL Workbench / phpMyAdmin.

This will:
- Create the `api_tracker` database
- Create all 5 tables
- Install the `after_client_insert` trigger
- Insert sample APIs and clients

---

### 2. Configure Your Database Password

Open `app.py` and update line ~12:

```python
DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "yourpassword",   ← change this
    "database": "api_tracker"
}
```

---

### 3. Install Python Dependencies

```bash
cd api_tracker_ui
pip install -r requirements.txt
```

---

### 4. Run the App

```bash
python app.py
```

Open your browser at: **http://127.0.0.1:5000**

---

## Pages

| URL | Description |
|-----|-------------|
| `/` | Overview with live stats |
| `/register` | Register a new client (trigger fires) |
| `/simulate` | Simulate an API call → inserts into `request_log` |
| `/admin` | Tabbed dashboard: Clients / Keys / Logs / Violations |
| `/monitoring` | Live JOIN view across all 4 tables |

---

## The Trigger

The trigger automatically runs whenever a client is registered:

```sql
CREATE TRIGGER after_client_insert
AFTER INSERT ON client
FOR EACH ROW
BEGIN
    INSERT INTO api_key (client_id, issued_date, limit_per_minute, status)
    VALUES (NEW.client_id, CURDATE(), 60, 'active');
END;
```

You can verify it in MySQL:
```sql
SHOW TRIGGERS FROM api_tracker;
```

---

## Demo Flow (for professor)

1. Open `/register` → fill the form → submit
2. Open `/admin` → Clients tab shows new client, Keys tab shows auto-generated key
3. Open `/simulate` → enter the Key ID, choose an API, submit
4. Open `/monitoring` → the JOIN query shows the full activity
5. Open `/admin` → Request Logs tab shows the new entry
