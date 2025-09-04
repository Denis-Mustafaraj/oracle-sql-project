# Oracle SQL Parking Management System

This project implements a **Parking Management System** in Oracle SQL.  
It defines the database schema, relationships, business rules, a stored procedure, and a trigger to manage clients, vehicles, parking spots, subscriptions, invoices, and staff activities.

---

## 📂 Contents
- `project.sql` – Main SQL script containing:
  - **Tables**:  
    - `Klienti` – Client information  
    - `Karta_Anetaresie` – Membership cards  
    - `Grupet_Zbritje` – Discount groups  
    - `Pika_Parkimi` – Parking spots  
    - `Mjetet` – Vehicles  
    - `Cmimet_Parkimi` – Parking price list  
    - `Abonimet` – Subscriptions  
    - `Aktiviteti_Parkimit` – Parking activity log  
    - `Punonjes` – Employees  
    - `Mbyllje_Activity` – Closing activities  
    - `Faturat` – Invoices  

  - **Stored Procedure**:  
    - `Anulo_Fature` – Cancels an invoice by inserting a negative entry  

  - **Trigger**:  
    - `Kontrollo_Mjet` – Prevents a vehicle from being parked twice simultaneously  

---

## 🚀 How to Run
1. Open **SQL*Plus** or **Oracle SQL Developer**.
2. Connect to your Oracle database (e.g., `system@localhost`).
3. Execute the script:
   ```sql
   @project.sql