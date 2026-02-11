class ApplicationController < ActionController::API
  # Dummy current_user for simulation
  def current_user
    @current_user ||= begin
      # In a real app, this would be authenticated via token/session
      # We'll use a header X-User-Id to simulate the logged-in user for testing
      user_id = request.headers["X-User-Id"] || params[:patient_id]
      OpenStruct.new(id: user_id)
    end
  end
end
