# Appointment Booking API

A robust, production-ready Rails API for managing doctor appointments, backed by MongoDB.

## Features

- **Doctor & Patient Management**: Basic CRUD resources (seeded via console/runner).
- **Appointment Creation**: RESTful endpoint with business logic validations.
- **Overlap Prevention**: Strict validation to prevent double-booking for doctors.
- **Idempotency**: Supports `idempotency_key` to prevent duplicate bookings from network retries.
- **Race Condition Handling**: Leveraging MongoDB unique indexes to handle concurrent requests.
- **Security & Authorization**: Ensures patients can only book for themselves.
- **Rate Limiting**: Integrated `Rack::Attack` to prevent API abuse (100 req/min).
- **Environment Driven**: Configuration managed via `.env`.
- **Comprehensive Logging**: Detailed error and conflict logging for monitoring.

## Tech Stack

- **Framework**: Rails 7.2.3 (API Mode)
- **Database**: MongoDB (via Mongoid 9.0)
- **Rate Limiting**: Rack::Attack
- **Testing**: RSpec, FactoryBot, DatabaseCleaner

## Prerequisites

- **Ruby**: 3.1.2+
- **MongoDB**: 6.0+ (Running locally or accessible via URI)

## Setup

1. **Clone the repository**
2. **Install dependencies**
   bundle install
3. **Configure Environment Variables**
   cp .env.example .env
4. **Seed the database**
   Initialize doctors and patients:
   cmd: rails db:seed

## Running the Application

cmd: rails s

## Testing

### Automated RSpec Tests
Run the full suite of 27 examples covering models, requests, and security:

cmd: bundle exec rspec

### Manual Integration Tests
Execute the comprehensive test script (covers successful bookings, overlaps, idempotency, authorization, and rate limiting):
cmd: sh manual_tests.sh
restart server if all test failed or wait for 1 minute to try again (trhotle limit)
### public api test 
on manual_tests.sh change local url with ngrok url

result on result_test.md 

## Task Answers

The follow-up tasks and design decisions are documented in the following files:

- [Task A: Design & Development](Task_A_answer.md)
- [Task B: Performance & Scalability](Task_B_answer.md)
- [Task C: Idempotency & Concurrency](Task_C_answer.md)
- [Task D: Reliability & Production Readiness](Task_D_answer.md)
- [Task E: Security Awareness](Task_E_answer.md)
- [Task F: AI-Assisted Development](Task_F_answer.md)

## 🔒 Security Implementation

- **Authorization**: The API uses a dummy `current_user` (based on `X-User-Id` header) to verify that `current_user.id == params[:patient_id]`.
- **Rate Limiting**: Configured in `config/initializers/rack_attack.rb` and manageable via `.env`.
