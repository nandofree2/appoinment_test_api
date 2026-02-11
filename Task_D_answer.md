Task D – Reliability & Production Readiness

1. An error occurs only in production but cannot be reproduced locally. What are your steps?
   - check logs first on production_log.rb on current sever or local find the problem base on time error.
   - environment comparison sometime the problem cant be found on log so need to compare environment variables, database versions, and library versions between local and production. for example we create seed data for test or check backup data but error because of data or primary key is brokeen and can reset with console for cleaning.
   - data check for example on local dont have problem with null data but on production some case if we have null data will be error. patient.address is null. on production we need to add patient.try(:address) or patient.address || "" to prevent null data.
   - direct check dummy data on local and consult bug found/error with relatif person or report

2. How would you log and monitor appointment failures?
   - i use rails.logger on the commont case first like condition after save or update or create, or on callback method or rescue.
   - check on development_log.rb/production_log.rb on current sever or local find the problem base on time error.
   - check via 3rd party like sidekiq web datadog or newrelic

3. If this API suddenly becomes slow, how would you investigate and mitigate the issue?
   - investigation:
     - Monitor system resources check for CPU spikes, memory leaks, or connection pool exhaustion.
     - Analyze APM traces to find the specific bottleneck (e.g., the exact DB query or service call).
     - Check database for slow queries in MongoDB and verify index usage.
   - mitigation:
     - Indexing add missing indexes identified by slow query analysis.
     - Traffic management implement rate limiting or circuit breakers if the slowness is caused by a traffic surge or failing downstream service.
     - Scaling temporarily increase server capacity or create swapon (temp ram).
