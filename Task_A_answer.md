# Task A – Backend API Implementation
1. A doctor must not have overlapping appointments
   - for overlapping appointment im add handle on model appointment.rb no_overlapping_appointment method for validate
   - and also add index { doctor_id: 1, start_time: 1, end_time: 1 } to physically prevent overlapping records at the database level
2. The endpoint must be safe against race conditions / double submission
   - for race conditions / double submission im add handle on model appointments_controller.rb with idempotency_key check. i dont use activerecord base:transaction because this is just one method (create appointment). not like order have more than one method stock, payment, user, etc
3. Return meaningful success and error responses
   - for meaningful success and error responses im add handle on model appointments_controller.rb and add 
   handle_duplicate_key_error method response, default create response 