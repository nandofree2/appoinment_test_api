require "rails_helper"

RSpec.describe "POST /appointments", type: :request do
  let(:doctor)  { create(:doctor) }
  let(:patient) { create(:patient) }

  let(:valid_params) do
    {
      doctor_id:  doctor.id.to_s,
      patient_id: patient.id.to_s,
      start_time: "2026-02-10T10:00:00+07:00",
      end_time:   "2026-02-10T10:30:00+07:00"
    }
  end

  describe "successful creation" do
    it "returns 201 with appointment data" do
      post "/appointments", params: valid_params, as: :json

      expect(response).to have_http_status(:created)

      body = JSON.parse(response.body)
      expect(body["data"]["doctor_id"]).to eq(doctor.id.to_s)
      expect(body["data"]["patient_id"]).to eq(patient.id.to_s)
      expect(body["data"]["status_booking"]).to eq("confirmed")
    end

    it "creates an appointment in the database" do
      expect {
        post "/appointments", params: valid_params, as: :json
      }.to change(Appointment, :count).by(1)
    end
  end

  describe "validation errors" do
    it "returns 422 when doctor has overlapping appointment" do
      create(:appointment, doctor: doctor, patient: patient,
             start_time: Time.parse("2026-02-10T10:00:00+07:00"),
             end_time:   Time.parse("2026-02-10T10:30:00+07:00"))

      post "/appointments", params: valid_params.merge(
        start_time: "2026-02-10T10:15:00+07:00",
        end_time:   "2026-02-10T10:45:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:unprocessable_content)

      body = JSON.parse(response.body)
      expect(body["errors"]).to include("Doctor already has an appointment during this time slot")
    end

    it "returns 422 when start_time is missing" do
      post "/appointments", params: valid_params.except(:start_time), as: :json

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns 422 when end_time is before start_time" do
      post "/appointments", params: valid_params.merge(
        start_time: "2026-02-10T11:00:00+07:00",
        end_time:   "2026-02-10T10:00:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "boundary conditions" do
    before do
      create(:appointment, doctor: doctor, patient: patient,
             start_time: Time.parse("2026-02-10T10:00:00+07:00"),
             end_time:   Time.parse("2026-02-10T10:30:00+07:00"))
    end

    it "allows appointment starting exactly when another ends" do
      post "/appointments", params: valid_params.merge(
        start_time: "2026-02-10T10:30:00+07:00",
        end_time:   "2026-02-10T11:00:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:created)
    end

    it "allows appointment ending exactly when another starts" do
      post "/appointments", params: valid_params.merge(
        start_time: "2026-02-10T09:30:00+07:00",
        end_time:   "2026-02-10T10:00:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:created)
    end
  end

  describe "race condition handling" do
    it "returns 409 Conflict when database raises duplicate key error" do
      # Mock save to simulate race condition hitting the unique index
      error = Mongo::Error::OperationFailure.allocate
      allow(error).to receive(:message).and_return("E11000 duplicate key error collection")
      allow_any_instance_of(Appointment).to receive(:save).and_raise(error)

      post "/appointments", params: valid_params, as: :json

      expect(response).to have_http_status(:conflict)
      expect(JSON.parse(response.body)["errors"]).to include(include("Conflict"))
    end
  end

  describe "idempotency" do
    it "returns 201 on first request with idempotency_key" do
      post "/appointments", params: valid_params.merge(idempotency_key: "unique-key-123"), as: :json

      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)["data"]["idempotency_key"]).to eq("unique-key-123")
    end

    it "returns 200 with same data on duplicate idempotency_key" do
      post "/appointments", params: valid_params.merge(idempotency_key: "unique-key-456"), as: :json
      expect(response).to have_http_status(:created)
      first_id = JSON.parse(response.body)["data"]["id"]

      # Second request with same key
      post "/appointments", params: valid_params.merge(
        idempotency_key: "unique-key-456",
        start_time: "2026-02-10T14:00:00+07:00",  # different time, same key
        end_time:   "2026-02-10T14:30:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["id"]).to eq(first_id)
      expect(body["meta"]["idempotent"]).to be true
    end

    it "does not create a second appointment for duplicate key" do
      post "/appointments", params: valid_params.merge(idempotency_key: "dup-key"), as: :json
      expect(response).to have_http_status(:created)

      expect {
        post "/appointments", params: valid_params.merge(
          idempotency_key: "dup-key",
          start_time: "2026-02-10T15:00:00+07:00",
          end_time:   "2026-02-10T15:30:00+07:00"
        ), as: :json
      }.not_to change(Appointment, :count)
    end
    it "returns existing appointment (ignoring new params) when reusing idempotency_key" do
      # First request
      post "/appointments", params: valid_params.merge(idempotency_key: "reuse-key"), as: :json
      first_appt = JSON.parse(response.body)["data"]

      # Second request with DIFFERENT time
      post "/appointments", params: valid_params.merge(
        idempotency_key: "reuse-key",
        start_time: "2026-03-01T10:00:00+07:00",
        end_time:   "2026-03-01T10:30:00+07:00"
      ), as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)

      # Should return the ORIGINAL appointment data, not the new time
      expect(body["data"]["id"]).to eq(first_appt["id"])
      expect(body["data"]["start_time"]).to eq(first_appt["start_time"])
      expect(body["meta"]["idempotent"]).to be true
    end
  end
  describe "authorization" do
    it "returns 403 Forbidden when current_user is not the patient" do
      headers = { "X-User-Id" => "not-the-patient-id" }
      post "/appointments", params: valid_params, headers: headers, as: :json

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to eq("Forbidden")
    end

    it "allows booking when patient_id matches current_user id" do
      headers = { "X-User-Id" => patient.id.to_s }
      post "/appointments", params: valid_params, headers: headers, as: :json

      expect(response).to have_http_status(:created)
    end
  end

  describe "rate limiting" do
    before do
      Rack::Attack.cache.store.clear
    end

    it "returns 429 Too Many Requests after 100 requests" do
      101.times do
        post "/appointments", params: valid_params, as: :json
      end

      expect(response).to have_http_status(:too_many_requests)
      expect(JSON.parse(response.body)["error"]).to include("Too Many Requests")
    end
  end
end
