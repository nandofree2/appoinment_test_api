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
    - dont use .all and select only required fields example Appointment.includes(:doctor, :patient).pluck(:id, :start_time, :end_time)
    - example if use ransack 
    @appointments = @q.result.includes(:doctor, :patient)
                .order(created_at: :desc)
                .page(params[:page])
                .per(20)