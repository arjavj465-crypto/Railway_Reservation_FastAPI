RAILWAY RESERVATION SYSTEM - FASTAPI EDITION
============================================
Architecture requested:
- MySQL Workbench 8.0: open and execute railway.sql (SQL stays in Workbench)
- XAMPP MySQL: database server on port 3307
- VS Code: index.html + Python FastAPI backend files
- FastAPI serves the webpage and exposes APIs; no PHP is used.

FILES
-----
index.html             Original webpage design, updated to call FastAPI
main.py                FastAPI backend and API routes
railway.sql            MySQL schema/sample data for Workbench
requirements.txt       Python dependencies
original_files/        Unmodified copies of the uploaded HTML and SQL

1. DATABASE SETUP IN MYSQL WORKBENCH
------------------------------------
1) Start XAMPP Control Panel and start MySQL. Apache is NOT required for this FastAPI setup.
2) Open your existing MySQL Workbench connection (same host/port as XAMPP MySQL).
   Host: 127.0.0.1
   Port: 3307
   User: root
   Password: blank by default unless you set one.
3) In Workbench choose File > Open SQL Script.
4) Open this project's railway.sql.
5) Execute using the lightning bolt.
6) Refresh Schemas. A separate schema named Railway_Reservation_FastAPI should appear.
7) Verify with:
   USE Railway_Reservation_FastAPI;
   SHOW TABLES;

IMPORTANT: Run railway.sql only once for this new schema. It inserts sample rows and a demo booking. Re-running can cause duplicate-key or table-already-exists errors. This package uses a separate database name to avoid overwriting your earlier Railway_Reservation database.

Sample test dates/routes:
- New Delhi -> Mumbai Central: 2026-12-01
- New Delhi -> Lucknow Junction: 2026-12-02
- Lucknow Junction -> Moradabad: 2026-12-03
Class values: SL (Sleeper) and AC.

2. OPEN PROJECT IN VS CODE
--------------------------
1) Extract the ZIP.
2) Move the Railway_Reservation_FastAPI folder to a convenient location, e.g. Desktop or Documents.
   Do NOT put it inside htdocs; FastAPI will serve the website itself.
3) In VS Code choose File > Open Folder and select Railway_Reservation_FastAPI.
4) Open main.py and check DB_CONFIG near the top:
      host = 127.0.0.1
      port = 3307
      user = root
      password = ''
      database = Railway_Reservation_FastAPI
   If your MySQL root account has a password, enter it in password.

3. INSTALL PYTHON PACKAGES
--------------------------
Install Python 3.10 or newer on Windows and enable "Add Python to PATH" during installation.
In VS Code choose Terminal > New Terminal. Run these commands one by one:

   py -m venv .venv
   .venv\Scripts\activate
   py -m pip install -r requirements.txt

If PowerShell blocks activation, run this alternative in the same terminal:
   .venv\Scripts\python.exe -m pip install -r requirements.txt

4. RUN FASTAPI
--------------
In the VS Code terminal (inside the project folder) run:

   py -m uvicorn main:app --reload

If the py command is unavailable, use:
   python -m uvicorn main:app --reload

Keep this terminal open. The server should report that it is running on http://127.0.0.1:8000

5. OPEN WEBSITE AND TEST CONNECTION
-----------------------------------
Website:
   http://127.0.0.1:8000/
API health test:
   http://127.0.0.1:8000/api/health
Interactive API documentation:
   http://127.0.0.1:8000/docs

Health response should contain success=true and database_name=Railway_Reservation_FastAPI.

6. TEST A BOOKING
-----------------
Use New Delhi -> Mumbai Central, date 2026-12-01, class Sleeper (SL) or AC.
Search trains, select Book Now, enter passenger details and confirm.
Verify in Workbench:
   USE Railway_Reservation_FastAPI;
   SELECT * FROM Passenger ORDER BY Passenger_ID DESC;
   SELECT * FROM Booking ORDER BY Booking_ID DESC;
   SELECT * FROM Ticket ORDER BY Ticket_ID DESC;
   SELECT * FROM Payment ORDER BY Payment_ID DESC;
   SELECT * FROM Seat_Inventory;
A successful booking creates a passenger, booking, ticket and demo payment record, and reduces available seats by one.

TROUBLESHOOTING
---------------
- Can't connect to MySQL: confirm XAMPP MySQL is running on port 3307 and DB_CONFIG matches Workbench.
- Access denied: put your actual MySQL password in main.py.
- ModuleNotFoundError: activate .venv and run py -m pip install -r requirements.txt.
- Address already in use: close the other app using port 8000 or run:
  py -m uvicorn main:app --reload --port 8001
  Then use http://127.0.0.1:8001/
- No trains found: use the exact sample routes and dates above.

PAYMENT NOTE
------------
Payment is academic DEMO data only. No real money is charged.

SUBMISSION
----------
Submit this complete project folder/ZIP. Keep railway.sql as the SQL source file and execute it from MySQL Workbench, not VS Code. Keep main.py and index.html in VS Code. For the demo, XAMPP MySQL and the FastAPI terminal must both remain running.
