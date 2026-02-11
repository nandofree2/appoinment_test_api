class AppointmentsController < ApplicationController
  def create
    if params[:idempotency_key].present?
      existing = Appointment.where(idempotency_key: params[:idempotency_key]).first
      if existing
        return render json: {
          data: appointment_json(existing),
          meta: { idempotent: true, message: "cant create appointment with same idempotency key" }
        }, status: :ok
      end
    end

    return render json: { error: "Forbidden" }, status: :forbidden if current_user.id.to_s != params[:patient_id].to_s

    appointment = Appointment.new(appointment_params)

    if appointment.save
      render json: { data: appointment_json(appointment) }, status: :created
    else
      Rails.logger.error "[AppointmentError] Failed to save appointment: #{appointment.errors.full_messages.join(', ')} | Params: #{appointment_params.to_h}"
      render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
    end

  rescue Mongo::Error::OperationFailure => e
    if e.message.include?("duplicate key")
      handle_duplicate_key_error(e)
    else
      raise
    end
  end

  private

  def appointment_params
    params.permit(:doctor_id, :patient_id, :start_time, :end_time, :idempotency_key)
  end

  def appointment_json(data)
    {
      id:              data.id.to_s,
      doctor_id:       data.doctor_id.to_s,
      patient_id:      data.patient_id.to_s,
      start_time:      data.start_time.iso8601,
      end_time:        data.end_time.iso8601,
      status_booking:  data.status_booking,
      idempotency_key: data.idempotency_key,
      created_at:      data.created_at&.iso8601,
      updated_at:      data.updated_at&.iso8601
    }
  end

  def handle_duplicate_key_error(error)
    if params[:idempotency_key].present?
      data_existing = Appointment.where(idempotency_key: params[:idempotency_key]).first
      if data_existing
        return render json: {
          data: appointment_json(data_existing),
          meta: { idempotent: true, message: "Appointment already created with this idempotency key" }
        }, status: :ok
      end
    end

    Rails.logger.warn "[AppointmentConflict] Duplicate key error (race condition or overlap): #{error.message} | Params: #{appointment_params.to_h}"
    render json: {
      errors: [ "Conflict: this time slot was just booked by another request. Please try a different time." ]
    }, status: :conflict
  end
end
