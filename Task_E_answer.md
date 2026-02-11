Task E – Security Awareness

1. How do you ensure a patient cannot book an appointment on behalf of another patient?
   - Implement authorization at the controller level.
   - Compare the authenticated user's ID (`current_user.id`) with the `patient_id` passed in the request, custom current_ability if use gem cancancan or can use scoope on model.
   - Example implementation AppointmentsController.rb
     return render json: { error: "Forbidden" }, status: :forbidden if current_user.id.to_s != params[:patient_id].to_s

2. How should secrets (API keys, database credentials) be handled?
   - dont harcode or commit to version control.
   - Use enviroment variables with .env(git ignore) files locally, add directly .env file on vps server staging/production.
   - Use config/credentials.yml.enc for sensitive data.
   - 3rd party services: AWS Secrets Manager, Google Secret Manager etc add on .env example for smtp password (email).

3. Is rate limiting necessary for this endpoint? Explain your reasoning.
   - handle api abuse and prevent DoS attacks.
   - make server more stable and prevent database from being overwhelmed.
   - Prevents automated attempts or harvest data.
   - Protects MongoDB from sudden traffic spikes that could lead to performance down.
   - for example im use Rack::Attack throttle("appointments/create/ip", limit: 100, period: 1.minute) 
