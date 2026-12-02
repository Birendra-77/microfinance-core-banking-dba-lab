# Limitations and future work

## Limitations
- Lab environment, not production.
- Manual failover only; no automatic failover or HA tooling.
- Asynchronous replication; no zero-data-loss guarantee, no synchronous replication, no split-brain protection.
- No external alerting or automated report delivery.

## Possible future work
- Automated failover tooling.
- Off-host backup copies and scheduled restore verification.
- External monitoring and alerting.
