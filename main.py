from datetime import date
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field
from pathlib import Path
import mysql.connector
from mysql.connector import Error
import secrets

BASE_DIR = Path(__file__).resolve().parent
app = FastAPI(title="Railway Reservation System API", version="1.0.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"])

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3307,
    "user": "root",
    "password": "",  # Put your MySQL password here if you have set one
    "database": "railway_project_v4",
}

def get_connection():
    try:
        return mysql.connector.connect(**DB_CONFIG)
    except Error as exc:
        raise HTTPException(status_code=503, detail=f"Cannot connect to MySQL. Check XAMPP MySQL, port 3307 and DB settings. Details: {exc}")

class BookingRequest(BaseModel):
    schedule_id: int
    seat_class: str
    passenger_name: str = Field(min_length=2, max_length=100)
    age: int = Field(ge=1, le=120)
    gender: str
    phone: str = Field(pattern=r"^[6-9][0-9]{9}$")

@app.get("/api/health")
def health():
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT DATABASE() AS database_name, VERSION() AS mysql_version")
        return {"success": True, **cur.fetchone()}
    finally:
        conn.close()

@app.get("/api/stations")
def stations():
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT Station_ID AS id, Station_Name AS name FROM Station ORDER BY Station_Name")
        return cur.fetchall()
    finally:
        conn.close()

@app.get("/api/trains")
def search_trains(
    from_station: str = Query(...),
    to_station: str = Query(...),
    journey_date: date = Query(...),
    seat_class: str = Query(...)
):
    if from_station == to_station:
        raise HTTPException(
            status_code=400,
            detail="Departure and destination cannot be the same."
        )

    if seat_class not in ("AC", "SL"):
        raise HTTPException(
            status_code=400,
            detail="Choose AC or Sleeper (SL) class."
        )

    conn = get_connection()

    try:
        cur = conn.cursor(dictionary=True)

        sql = """
        SELECT
            S.Schedule_ID AS schedule_id,
            T.Train_Name AS train_name,
            T.Train_Number AS train_number,
            FS.Station_Name AS from_station,
            TS.Station_Name AS to_station,
            S.Running_Date AS departure_date,
            S.Departure_Time AS departure_time,
            S.Arrival_Time AS arrival_time,
            COUNT(DISTINCT SE.Seat_ID) AS available_seats,
            C.Coach_Class AS seat_class
        FROM schedule S
        JOIN route R
            ON R.Route_ID = S.Route_ID
        JOIN train T
            ON T.Train_ID = R.Train_ID
        JOIN station FS
            ON FS.Station_ID = R.Source_Station
        JOIN station TS
            ON TS.Station_ID = R.Destination_Station
        JOIN coach C
            ON C.Train_ID = T.Train_ID
        JOIN seat SE
            ON SE.Coach_ID = C.Coach_ID
        WHERE
            C.Coach_Class = %s
            AND FS.Station_Name = %s
            AND TS.Station_Name = %s
            AND S.Running_Date = %s
            AND SE.Seat_Status = 'AVAILABLE'
        GROUP BY
            S.Schedule_ID,
            T.Train_Name,
            T.Train_Number,
            FS.Station_Name,
            TS.Station_Name,
            S.Running_Date,
            S.Departure_Time,
            S.Arrival_Time,
            C.Coach_Class
        ORDER BY S.Departure_Time
        """

        cur.execute(
            sql,
            (
                seat_class,
                from_station,
                to_station,
                journey_date
            )
        )

        rows = cur.fetchall()

        for row in rows:
            row["departure_date"] = str(row["departure_date"])
            row["departure_time"] = str(row["departure_time"])
            row["arrival_time"] = str(row["arrival_time"])

        return rows

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )

    finally:
        conn.close()

@app.post("/api/bookings")
def create_booking(data: BookingRequest):
    if data.gender not in ("Male", "Female", "Other"):
        raise HTTPException(status_code=400, detail="Please choose a valid gender.")
    conn = get_connection()
    try:
        conn.start_transaction()
        cur = conn.cursor(dictionary=True)
        cur.execute("""SELECT S.Schedule_ID, T.Train_Name, T.Train_Number,
                       FS.Station_Name AS from_station, TS.Station_Name AS to_station,
                       S.Departure_Date, S.Departure_Time, I.Available_Seats, F.Fare
                       FROM Train_Schedule S JOIN Train T ON T.Train_ID=S.Train_ID
                       JOIN Station FS ON FS.Station_ID=S.From_Station
                       JOIN Station TS ON TS.Station_ID=S.To_Station
                       JOIN Seat_Inventory I ON I.Schedule_ID=S.Schedule_ID AND I.Seat_Class=%s
                       JOIN Train_Fare F ON F.Schedule_ID=S.Schedule_ID AND F.Seat_Class=I.Seat_Class
                       WHERE S.Schedule_ID=%s FOR UPDATE""", (data.seat_class, data.schedule_id))
        train = cur.fetchone()
        if not train:
            raise HTTPException(status_code=404, detail="Train or selected class was not found. Search again.")
        if train["Available_Seats"] < 1:
            raise HTTPException(status_code=409, detail="No seats are currently available.")
        fare = float(train["Fare"])
        discount = round(fare * 0.10, 2)
        total = round(fare - discount, 2)
        cur2 = conn.cursor()
        cur2.execute("INSERT INTO Passenger (Passenger_Name, Age, Gender, Phone) VALUES (%s,%s,%s,%s)", (data.passenger_name, data.age, data.gender, data.phone))
        passenger_id = cur2.lastrowid
        pnr = "RC" + secrets.token_hex(4).upper()
        cur2.execute("""INSERT INTO Booking (PNR, Passenger_ID, Schedule_ID, Seat_Class, Passenger_Count,
                    Total_Fare, Discount_Percent, Discount_Amount, Final_Amount, Booking_Status)
                    VALUES (%s,%s,%s,%s,1,%s,10.00,%s,%s,'CONFIRMED')""",
                    (pnr, passenger_id, data.schedule_id, data.seat_class, fare, discount, total))
        booking_id = cur2.lastrowid
        cur2.execute("INSERT INTO Ticket (Booking_ID, Ticket_Status) VALUES (%s,'CONFIRMED')", (booking_id,))
        cur2.execute("INSERT INTO Payment (Booking_ID, Payment_Amount, Payment_Method, Payment_Status) VALUES (%s,%s,'DEMO','PAID')", (booking_id, total))
        cur2.execute("UPDATE Seat_Inventory SET Available_Seats=Available_Seats-1 WHERE Schedule_ID=%s AND Seat_Class=%s AND Available_Seats>0", (data.schedule_id, data.seat_class))
        if cur2.rowcount != 1:
            raise HTTPException(status_code=409, detail="Seat availability changed. Please search again.")
        conn.commit()
        return {"success": True, "message": "Booking saved in MySQL successfully.", "ticket": {
            "pnr": pnr, "passenger": data.passenger_name, "age": data.age, "gender": data.gender,
            "phone": data.phone, "train_name": train["Train_Name"], "train_number": train["Train_Number"],
            "from_station": train["from_station"], "to_station": train["to_station"],
            "journey_date": train["Departure_Date"].isoformat(), "departure_time": str(train["Departure_Time"]),
            "seat_class": data.seat_class, "fare": fare, "discount": discount, "total": total}}
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

app.mount("/static", StaticFiles(directory=str(BASE_DIR)), name="static")
@app.get("/")
def home():
    return FileResponse(BASE_DIR / "index.html")
