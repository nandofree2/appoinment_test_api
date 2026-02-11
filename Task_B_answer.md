# Task B – Data & Performance

1. If the appointment data grows to millions of records, how would you handle:
  a. indexing
    - im use index({ doctor_id: 1, start_time: 1, end_time: 1 }, unique: true) because this common query pattern: "Find appointments for this doctor in this time range".
    - This index also effectively optimizes queries just on `doctor_id` or `doctor_id + start_time`.
    - `unique: true` constraint at the database level handles race conditions (double bookings) efficiently without application-level locking. index({ doctor_id: 1, start_time: 1 }, partial_filter_expression: { status_booking: "confirmed" })
  b. pagination
    - use cursor-based pagination instead of offset-based pagination.
    - use index({ doctor_id: 1, start_time: 1 }) to query for appointments.
  c. query optimization
    - N+1 problem: Appointment.includes(:doctor, :patient)
    - dont use .all and select only required fields example Appointment.includes(:doctor, :patient).pluck(:doctor_id, :patient_id, :start_time, :end_time, :status_booking, :idempotency_key)
    - example if use ransack 
    @appointments = @q.result.includes(:doctor, :patient)
                .select(:doctor_id, :patient_id, :start_time, :end_time, :status_booking, :idempotency_key)
                .order(created_at: :desc)
                .page(params[:page])
                .per(20)
2. In your opinion, is MongoDB suitable for this use case? Why or why not?
   I dont know im never user mongodb, im always use postgresql. for now im tryng to understand mongodb.
    - difference between postgresql and mongodb
    - i cant compare on base expreince because this is my first time use mongodb but i can analaysis and read from other source
    - different so contrast between postgresql and mongodb, postgresql is relational database, mongodb is NoSQL database
    this the result from antoher source and my conclusion after use mongodb for this project.
    - no need migrations its for good for 24/7 busy server.
    - High throughput for high-volume booking systems.
    - Sharding allows easier horizontal growth.