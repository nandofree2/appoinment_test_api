# Task A – Backend API Implementation

## Overview
We have implemented a **concurrency-safe Appointment Booking API** using **Rails 7.2** and **MongoDB (Mongoid 9.0)**.

### Key Features
1. **Models**: `Doctor`, `Patient`, `Appointment`
2. **Concurrency Safety**:
   - Uses a **MongoDB unique compound index** on `{ doctor_id: 1, start_time: 1, end_time: 1 }` to physically prevent overlapping records at the database level.
   - Handles `Mongo::Error::OperationFailure` (duplicate key) in the controller to return a clean `409 Conflict` error.
3. **Validation**:
   - Custom model validation adds user-friendly error messages (`422 Unprocessable Content`) for overlapping times.
   - Ensures `end_time` is strictly after `start_time`.
4. **Idempotency**:
   - Accepts an optional `idempotency_key` parameter.
   - Uses a **unique sparse index** on `idempotency_key`.
   - If a request is retried with the same key, it returns the *original* appointment data with `200 OK` (instead of creating a duplicate or erroring).

---

## API Documentation

### POST `/appointments`

Creates a new appointment.

**Request Body:**
```json
{
  "doctor_id": "60d5ec49f1a2b3c4d5e6f7a8",
  "patient_id": "60d5ec49f1a2b3c4d5e6f7b9",
  "start_time": "2026-02-15T10:00:00+07:00",
  "end_time": "2026-02-15T10:30:00+07:00",
  "idempotency_key": "unique-req-123" 
}
```

**Responses:**

| Status | Description |
| :--- | :--- |
| **201 Created** | Appointment successfully booked. |
| **200 OK** | Idempotent duplicate: Returned existing appointment for this key. |
| **409 Conflict** | Time slot already taken (Race condition detected). |
| **422 Unprocessable** | Validation failed (e.g., overlapping time, missing fields). |

---

## Code Structure

### `app/models/appointment.rb`
- **Fields**: `start_time`, `end_time`, `status_booking`
- **Indexes**: 
  - `index({ doctor_id: 1, start_time: 1, end_time: 1 }, unique: true)` (Concurrency control)
  - `index({ idempotency_key: 1 }, unique: true, sparse: true)` (Idempotency)
- **Scopes**: `scope :confirmed, -> { where(status_booking: "confirmed") }`

### `app/controllers/appointments_controller.rb`
- Checks `idempotency_key` first using `Appointment.where(...).first`.
- Rescues `Mongo::Error::OperationFailure` to handle race conditions gracefully.

---

## Verification
- **Automated Tests**: RSpec suite covers models, requests, and idempotency logic.
- **Manual Verification**: Verified via curl (see manual test script/report).
