# Address-list maintenance automation

## Existing behavior

The `/system script` entry `Update-Iran-IP` is retained in the sanitized export. Its source fetches a newline-delimited IPv4 CIDR file using `/tool fetch` from an anonymized tunnel-side HTTP endpoint. It updates the `direct-ip` list used by policy routing.

| Step | Observed operation |
|---|---|
| 1 | Fetch content into a local variable and append a newline |
| 2 | Split by newline and remove a trailing carriage return |
| 3 | Select strings matching a CIDR-shaped regular expression |
| 4 | Abort before list changes if fewer than 1,000 candidate rows are found |
| 5 | Mark previously managed `IR-AUTO` entries as `IR-STALE` |
| 6 | Normalize `/32` entries and search for existing addresses |
| 7 | Add missing addresses and restore matched stale entries to `IR-AUTO` |
| 8 | Remove remaining stale entries and log the candidate count |

The script distinguishes managed entries from manually maintained entries by comment. Repeated rows are looked up before insertion, but the minimum threshold counts candidates, not unique valid prefixes. The regex verifies shape only, not octet bounds, prefix length or canonical network addresses. The final logged count is not a count of successful unique additions.

## Risk and improvement opportunities (not implemented)

- Prefer authenticated, certificate-validated HTTPS or an independently verified signed dataset. An encrypted tunnel can protect the transport leg but does not itself establish dataset integrity.
- Validate IPv4 octets, prefix lengths, uniqueness and expected dataset scope before modifying live policy.
- Stage and validate a replacement list, retain a last-known-good copy and define rollback on partial updates. The current stale-marking sequence is not transactional.
- Check fetch status and handle failures explicitly; prevent overlapping executions and excessive resource use.
- Review script permissions and document execution cadence. No `/system scheduler` entry was present in the supplied export; automatic periodic execution cannot be confirmed.

The published historical address list retains all 1,747 original managed entries verbatim. Dataset freshness and redistribution rights have not been independently verified. The historical 1,000-row threshold remains unchanged. This is a code review and documentation case study, not a live updater distribution.
