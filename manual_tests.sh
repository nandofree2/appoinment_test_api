
# cmd sh manual_tests.sh

API_URL="http://localhost:3000"
# API_URL="https://concealable-reemergent-leota.ngrok-free.dev"

echo "Running Manual API Tests..."
echo "Target URL: $API_URL"

echo "\nStep 1: Cleaning DB and fetching IDs..."
IDS=$(bundle exec rails runner "
  begin
    Appointment.delete_all
    d = Doctor.first || Doctor.create(name: 'Test Doc', specialization: 'GP')
    p = Patient.first || Patient.create(name: 'Test Patient', phone: '123')
    puts \"#{d.id},#{p.id}\"
  rescue => e
    warn \"Error in setup: #{e.message}\"
    exit 1
  end
") || { echo "Failed to fetch IDs. Is MongoDB running?"; exit 1; }
DOCTOR_ID=$(echo "$IDS" | cut -d',' -f1)
PATIENT_ID=$(echo "$IDS" | cut -d',' -f2)

DATE_STR="2026-05-$(date +%d)"

echo "Doctor ID: $DOCTOR_ID"
echo "Patient ID: $PATIENT_ID"
echo "Target Date: $DATE_STR"

run_test() {
  local name=$1
  local payload=$2
  local expected=$3
  local headers=$4
  
  echo "\n🔹 [$name]"
  echo "Payload: $payload"
  
  local curl_cmd="curl -s -w \"\nHTTP_CODE:%{http_code}\" -X POST \"$API_URL/appointments\" -H \"Content-Type: application/json\""
  
  if [ -n "$headers" ]; then
    curl_cmd="$curl_cmd $headers"
  fi
  
  response=$(eval "$curl_cmd -d '$payload'")
    
  body=$(echo "$response" | sed '$d')
  code=$(echo "$response" | tail -n1 | cut -d: -f2)
  
  echo "Response Code: $code"
  echo "Response Body: $body"
  
  if [ "$code" -eq "$expected" ]; then
    echo "✅ PASSED"
  else
    echo "❌ FAILED (Expected $expected)"
  fi
}


run_test "Successful Booking" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T09:00:00+07:00\",\"end_time\":\"${DATE_STR}T09:30:00+07:00\"}" \
  201

run_test "Overlap (Same time)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T09:00:00+07:00\",\"end_time\":\"${DATE_STR}T09:30:00+07:00\"}" \
  422

run_test "Boundary (Starts at end of prev)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T09:30:00+07:00\",\"end_time\":\"${DATE_STR}T10:00:00+07:00\"}" \
  201

IDEM_KEY="curl-test-$(date +%s)"
run_test "Idempotency (First Request)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T11:00:00+07:00\",\"end_time\":\"${DATE_STR}T11:30:00+07:00\",\"idempotency_key\":\"$IDEM_KEY\"}" \
  201

run_test "Idempotency (Second Request)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T11:00:00+07:00\",\"end_time\":\"${DATE_STR}T11:30:00+07:00\",\"idempotency_key\":\"$IDEM_KEY\"}" \
  200

run_test "Idempotency (Mismatch Params)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T12:00:00+07:00\",\"end_time\":\"${DATE_STR}T12:30:00+07:00\",\"idempotency_key\":\"$IDEM_KEY\"}" \
  200

run_test "Forbidden Booking (Different User)" \
  "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T14:00:00+07:00\",\"end_time\":\"${DATE_STR}T14:30:00+07:00\"}" \
  403 \
  "-H 'X-User-Id: wrong_user_id'"

echo "\n🔹 [Rate Limiting Test]"
echo "Sending 120 rapid requests (Limit is 100 per minute)..."
status_429=0
i=1
while [ $i -le 120 ]; do
  # Use a separate idempotency key to avoid 200/conflict interference
  response=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST "$API_URL/appointments" \
    -H "Content-Type: application/json" \
    -d "{\"doctor_id\":\"$DOCTOR_ID\",\"patient_id\":\"$PATIENT_ID\",\"start_time\":\"${DATE_STR}T16:00:00+07:00\",\"end_time\":\"${DATE_STR}T16:30:00+07:00\",\"idempotency_key\":\"rate-limit-$i\"}")
  code=$(echo "$response" | tail -n1 | cut -d: -f2)
  if [ "$code" -eq 429 ]; then
    echo "Request $i: HTTP $code ✅ Rate Limit Hit"
    status_429=1
    break
  fi
  if [ $((i % 25)) -eq 0 ]; then echo "Sent $i requests..."; fi
  i=$((i + 1))
done

if [ "$status_429" -eq 1 ]; then
  echo "✅ Rate Limiting TEST PASSED"
else
  echo "❌ Rate Limiting TEST FAILED (Limit not hit)"
fi
