# Architecture

## Network
- NAT adapter for internet access.
- Host-only network `192.168.56.0/24` for traffic between the VMs.
- SSH from Windows PowerShell.

## Original topology
```
mf-db-primary  192.168.56.10  server-id 1  (primary)
        |  GTID source -> replica replication
mf-db-replica  192.168.56.11  server-id 2  (replica)
```

## Topology after manual failover
```
mf-db-replica  192.168.56.11  server-id 2  (active primary, read_only=OFF, super_read_only=OFF)
        |  reverse GTID replication (auto-position)
mf-db-primary  192.168.56.10  server-id 1  (replica, read_only=ON, super_read_only=ON)
```

## Notes
- MySQL version: 8.4.13.
- This was a manual failover exercise, not automatic high availability.
