Task C – Frontend Flow (Minimal)

Demonstrate a simple booking flow:
 im use Pseudo‐code or curl test script on manual_tests.sh file for booking flow 
 "cmd sh manual_tests.sh" 
 for more details unit test on spec/requests/appointments_spec.rb
 "bundle exec rspec"

1. User submits an appointment request
The user selects a doctor, date, and time slot. When clicking "Book Appointment", the client generates a unique `idempotency_key` (e.g., UUID) to ensure that if the request is retried due to network issues, the server won't create duplicate appointments.

2. UI handles API errors properly
The client must handle various response codes:
- **201 Created**: Show success message.
- **200 OK (Idempotent)**: Show success message (already booked).
- **422 Unprocessable Entity**: Show specific validation errors (e.g., "Doctor already has an appointment").
- **409 Conflict**: Show concurrency error (e.g., "This slot was just taken").
- **429 Too Many Requests**: Show rate limit warning (e.g., "Too many attempts, please wait").
- **403 Forbidden**: Show authorization error.

3. Prevent double submission from the client side
Disable the submit button immediately after the first click and show a loading spinner. Re-enable only if a fixable error (like validation failure) occurs.

---

### Pseudo‐code / Flow Explanation

```ruby
# Example using a Ruby-based Client (like an Integration Test or a CLI)
def handle_booking(form_data)
  # 3. Prevent double submission: Basic guard for concurrent process/thread
  return if @booking_in_progress
  
  @booking_in_progress = true
  @errors = []

  # 1. User submits an appointment request with idempotency key
  idempotency_key = SecureRandom.uuid

  begin
    response = HTTParty.post(
      "#{API_URL}/appointments",
      headers: {
        'Content-Type' => 'application/json',
        'X-User-Id' => current_user_id
      },
      body: form_data.merge(idempotency_key: idempotency_key).to_json
    )

    result = JSON.parse(response.body)

    # 2. UI handles API errors properly
    case response.code
    when 201, 200
      show_notification("Appointment booked successfully!", :success)
      navigate_to("/my-appointments")
    when 422
      @errors = result["errors"] # Display validation errors to user
    when 409
      show_notification("Timing conflict! This slot was just taken. Please try another.", :error)
    when 429
      show_notification("Too many requests. Please wait a minute before trying again.", :warning)
    when 403
      show_notification("Forbidden: You cannot book for another patient.", :error)
    else
      show_notification(result["error"] || "An unexpected error occurred.", :error)
    end

  rescue StandardError => e
    show_notification("Network error: #{e.message}", :error)
  ensure
    @booking_in_progress = false # Re-enable UI/action
  end
end
```