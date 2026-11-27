Railway Reservation Management System

1. Project Overview

The Railway Reservation Management System is a backend application developed using FastAPI and MySQL.

This project provides REST API endpoints to manage railway reservation-related data such as trains, stations, passengers, bookings, tickets, cancellations, and refunds.

The project uses FastAPI for API development and MySQL for database management.

2. Technologies Used

- Python
- FastAPI
- MySQL
- Uvicorn
- MySQL Connector
- Swagger UI

3. Project Structure

Railway_Reservation_FastAPI/
│
├── main.py
├── railway.sql
├── requirements.txt
├── README_SETUP.txt
├── index.html
├── train_error.txt
│
└── .venv/

4. Database Setup

The project uses MySQL as its database.

Database Name

railway_project_v4

Steps to Setup Database

1. Open MySQL Workbench.
2. Connect to your MySQL server.
3. Open the "railway.sql" file.
4. Execute the SQL file to create the required database and tables.

The database contains railway reservation-related tables such as:

- train
- station
- route
- schedule
- coach
- seat
- passenger
- booking
- ticket
- cancellation
- refund

5. Python Environment Setup

Open the project folder in Visual Studio Code.

Open the terminal and execute the following commands.

Create Virtual Environment

python -m venv .venv

Activate Virtual Environment

For Windows PowerShell:

.\.venv\Scripts\Activate.ps1

If the virtual environment is already created, activate it directly.

6. Install Required Dependencies

Install the required Python packages using:

pip install -r requirements.txt

7. MySQL Configuration

Configure the MySQL database connection in "main.py".

The database configuration includes:

- Host
- Port
- Username
- Password
- Database name

Make sure the database name is:

railway_project_v4

Ensure that the MySQL server is running before starting the FastAPI application.

8. Run the FastAPI Application

Start the FastAPI server using the following command:

uvicorn main:app --reload

If the application starts successfully, the server will be available at:

http://127.0.0.1:8000

9. Swagger UI Documentation

FastAPI provides interactive API documentation through Swagger UI.

Open the following URL in your browser:

http://127.0.0.1:8000/docs

Swagger UI allows users to:

- View available API endpoints
- Understand API parameters
- Send API requests
- Check API responses
- Test the railway reservation APIs

10. API Testing

The APIs can be tested using Swagger UI.

Example train search API:

GET /api/trains

Example query parameters:

from_station = New Delhi
to_station = Agra Cantt

The API returns the train information according to the provided station details.

11. Health Check

The health endpoint can be used to check whether the application is running.

Open the health endpoint provided by the application in Swagger UI and execute the request.

A successful response indicates that the API is responding.

12. Important Notes

- MySQL must be running before starting the application.
- The database must be created before testing the APIs.
- Required Python packages must be installed.
- The virtual environment should be activated before running the application.
- Database configuration must match the local MySQL setup.

13. Conclusion

The Railway Reservation Management System demonstrates the use of FastAPI and MySQL to develop a railway reservation backend application.

The project provides API-based access to railway reservation data and can be tested through Swagger UI.

This project was developed as an academic project to understand backend development, REST APIs, database connectivity, and API testing.