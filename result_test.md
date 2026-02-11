1. rspec test result

free@free-ThinkCentre-M900z:~/Documents/appoinment_test_api$ bundle exec rspec

Appointment
  validations
    is valid with valid attributes
    requires start_time
    requires end_time
    rejects end_time equal to start_time
    rejects end_time before start_time
    rejects invalid status_booking
  overlap prevention
    rejects a fully overlapping appointment for the same doctor
    rejects a partially overlapping appointment (starts during existing)
    rejects a partially overlapping appointment (ends during existing)
    rejects an encompassing appointment
    allows a non-overlapping appointment for the same doctor
    allows overlapping appointment for a different doctor

POST /appointments
  successful creation
    returns 201 with appointment data
    creates an appointment in the database
  validation errors
    returns 422 when doctor has overlapping appointment
    returns 422 when start_time is missing
    returns 422 when end_time is before start_time
  boundary conditions
    allows appointment starting exactly when another ends
    allows appointment ending exactly when another starts
  race condition handling
    returns 409 Conflict when database raises duplicate key error
  idempotency
    returns 201 on first request with idempotency_key
    returns 200 with same data on duplicate idempotency_key
    does not create a second appointment for duplicate key
    returns existing appointment (ignoring new params) when reusing idempotency_key
  authorization
    returns 403 Forbidden when current_user is not the patient
    allows booking when patient_id matches current_user id
  rate limiting
    returns 429 Too Many Requests after 100 requests

Finished in 1.49 seconds (files took 0.74242 seconds to load)
27 examples, 0 failures

2. manual test result
free@free-ThinkCentre-M900z:~/Documents/appoinment_test_api$ sh manual_tests.sh
Running Manual API Tests...
Target URL: http://localhost:3000

Step 1: Cleaning DB and fetching IDs...
Doctor ID: 698c12a6a69b64091321f598
Patient ID: 698c12a6a69b64091321f59b
Target Date: 2026-05-11

🔹 [Successful Booking]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:00:00+07:00","end_time":"2026-05-11T09:30:00+07:00"}
Response Code: 201
Response Body: {"data":{"id":"698c9f8c9376c5bc59b86fa0","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T02:00:00Z","end_time":"2026-05-11T02:30:00Z","status_booking":"confirmed","idempotency_key":null,"created_at":"2026-02-11T15:26:04Z","updated_at":"2026-02-11T15:26:04Z"}}
✅ PASSED

🔹 [Overlap (Same time)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:00:00+07:00","end_time":"2026-05-11T09:30:00+07:00"}
Response Code: 422
Response Body: {"errors":["Doctor already has an appointment during this time slot"]}
✅ PASSED

🔹 [Boundary (Starts at end of prev)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:30:00+07:00","end_time":"2026-05-11T10:00:00+07:00"}
Response Code: 201
Response Body: {"data":{"id":"698c9f8c9376c5bc59b86fa2","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T02:30:00Z","end_time":"2026-05-11T03:00:00Z","status_booking":"confirmed","idempotency_key":null,"created_at":"2026-02-11T15:26:04Z","updated_at":"2026-02-11T15:26:04Z"}}
✅ PASSED

🔹 [Idempotency (First Request)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T11:00:00+07:00","end_time":"2026-05-11T11:30:00+07:00","idempotency_key":"curl-test-1770823564"}
Response Code: 201
Response Body: {"data":{"id":"698c9f8c9376c5bc59b86fa3","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770823564","created_at":"2026-02-11T15:26:04Z","updated_at":"2026-02-11T15:26:04Z"}}
✅ PASSED

🔹 [Idempotency (Second Request)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T11:00:00+07:00","end_time":"2026-05-11T11:30:00+07:00","idempotency_key":"curl-test-1770823564"}
Response Code: 200
Response Body: {"data":{"id":"698c9f8c9376c5bc59b86fa3","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770823564","created_at":"2026-02-11T15:26:04Z","updated_at":"2026-02-11T15:26:04Z"},"meta":{"idempotent":true,"message":"cant create appointment with same idempotency key"}}
✅ PASSED

🔹 [Idempotency (Mismatch Params)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T12:00:00+07:00","end_time":"2026-05-11T12:30:00+07:00","idempotency_key":"curl-test-1770823564"}
Response Code: 200
Response Body: {"data":{"id":"698c9f8c9376c5bc59b86fa3","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770823564","created_at":"2026-02-11T15:26:04Z","updated_at":"2026-02-11T15:26:04Z"},"meta":{"idempotent":true,"message":"cant create appointment with same idempotency key"}}
✅ PASSED

🔹 [Forbidden Booking (Different User)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T14:00:00+07:00","end_time":"2026-05-11T14:30:00+07:00"}
Response Code: 403
Response Body: {"error":"Forbidden"}
✅ PASSED

🔹 [Rate Limiting Test]
Sending 120 rapid requests (Limit is 100 per minute)...
Sent 25 requests...
Sent 50 requests...
Sent 75 requests...
Request 94: HTTP 429 ✅ Rate Limit Hit
✅ Rate Limiting TEST PASSED

3. public api test with grok 
ngrok                                                                                              (Ctrl+C to quit)
                                                                                                                   
Session Status                online                                                                               
Account                       nandofree2@gmail.com (Plan: Free)                                                    
Update                        update available (version 3.36.0, Ctrl-U to update)                                  
Version                       3.34.1                                                                               
Region                        Asia Pacific (ap)                                                                    
Latency                       49ms                                                                                 
Web Interface                 http://127.0.0.1:4040                                                                
Forwarding                    https://concealable-reemergent-leota.ngrok-free.dev -> http://localhost:3000         
                                                                                                                   
Connections                   ttl     opn     rt1     rt5     p50     p90                                          
                              228     0       0.00    0.07    65.01   65.04   
                                                                                                                   
HTTP Requests                                                                                                      
-------------                                                                                                      
                                                                                                                   
22:37:13.651 WIB POST /appointments             422 Unprocessable Content                                          
22:37:12.388 WIB POST /appointments             422 Unprocessable Content                                          
22:37:12.564 WIB POST /appointments             422 Unprocessable Content                                          
22:37:12.958 WIB POST /appointments             422 Unprocessable Content                                          
22:37:12.755 WIB POST /appointments             422 Unprocessable Content                                          
22:37:11.061 WIB POST /appointments             422 Unprocessable Content                                          
22:37:11.559 WIB POST /appointments             422 Unprocessable Content                                          
22:37:11.890 WIB POST /appointments             422 Unprocessable Content                                          
22:37:10.361 WIB POST /appointments             422 Unprocessable Content                                          
22:37:10.838 WIB POST /appointments             422 Unprocessable Content    
                     
free@free-ThinkCentre-M900z:~/Documents/appoinment_test_api$ sh manual_tests.sh
Running Manual API Tests...
Target URL: https://concealable-reemergent-leota.ngrok-free.dev

Step 1: Cleaning DB and fetching IDs...
Doctor ID: 698c12a6a69b64091321f598
Patient ID: 698c12a6a69b64091321f59b
Target Date: 2026-05-11

🔹 [Successful Booking]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:00:00+07:00","end_time":"2026-05-11T09:30:00+07:00"}
Response Code: 201
Response Body: {"data":{"id":"698ca1f79376c5bc59b87001","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T02:00:00Z","end_time":"2026-05-11T02:30:00Z","status_booking":"confirmed","idempotency_key":null,"created_at":"2026-02-11T15:36:23Z","updated_at":"2026-02-11T15:36:23Z"}}
✅ PASSED

🔹 [Overlap (Same time)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:00:00+07:00","end_time":"2026-05-11T09:30:00+07:00"}
Response Code: 422
Response Body: {"errors":["Doctor already has an appointment during this time slot"]}
✅ PASSED

🔹 [Boundary (Starts at end of prev)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T09:30:00+07:00","end_time":"2026-05-11T10:00:00+07:00"}
Response Code: 201
Response Body: {"data":{"id":"698ca1f89376c5bc59b87003","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T02:30:00Z","end_time":"2026-05-11T03:00:00Z","status_booking":"confirmed","idempotency_key":null,"created_at":"2026-02-11T15:36:24Z","updated_at":"2026-02-11T15:36:24Z"}}
✅ PASSED

🔹 [Idempotency (First Request)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T11:00:00+07:00","end_time":"2026-05-11T11:30:00+07:00","idempotency_key":"curl-test-1770824184"}
Response Code: 201
Response Body: {"data":{"id":"698ca1f89376c5bc59b87004","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770824184","created_at":"2026-02-11T15:36:24Z","updated_at":"2026-02-11T15:36:24Z"}}
✅ PASSED

🔹 [Idempotency (Second Request)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T11:00:00+07:00","end_time":"2026-05-11T11:30:00+07:00","idempotency_key":"curl-test-1770824184"}
Response Code: 200
Response Body: {"data":{"id":"698ca1f89376c5bc59b87004","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770824184","created_at":"2026-02-11T15:36:24Z","updated_at":"2026-02-11T15:36:24Z"},"meta":{"idempotent":true,"message":"cant create appointment with same idempotency key"}}
✅ PASSED

🔹 [Idempotency (Mismatch Params)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T12:00:00+07:00","end_time":"2026-05-11T12:30:00+07:00","idempotency_key":"curl-test-1770824184"}
Response Code: 200
Response Body: {"data":{"id":"698ca1f89376c5bc59b87004","doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T04:00:00Z","end_time":"2026-05-11T04:30:00Z","status_booking":"confirmed","idempotency_key":"curl-test-1770824184","created_at":"2026-02-11T15:36:24Z","updated_at":"2026-02-11T15:36:24Z"},"meta":{"idempotent":true,"message":"cant create appointment with same idempotency key"}}
✅ PASSED

🔹 [Forbidden Booking (Different User)]
Payload: {"doctor_id":"698c12a6a69b64091321f598","patient_id":"698c12a6a69b64091321f59b","start_time":"2026-05-11T14:00:00+07:00","end_time":"2026-05-11T14:30:00+07:00"}
Response Code: 403
Response Body: {"error":"Forbidden"}
✅ PASSED

🔹 [Rate Limiting Test]
Sending 120 rapid requests (Limit is 100 per minute)...
Sent 25 requests...
Sent 50 requests...
Sent 75 requests...
Sent 100 requests...
❌ Rate Limiting TEST FAILED (Limit not hit)