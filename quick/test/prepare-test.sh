#!/usr/bin/env bash
# Builds a throwaway workspace for the AWS Quick acceptance test (quick/test/TEST-CASE.md):
#   <dir>/stories  - a PO stories repo (copy of evals/po/fixture), git initialised, for Quick "Full" access
#   <dir>/code     - a tiny fake NEOS code repo, git initialised, for Quick "Read Only" access
# Planted on purpose: decision D-004 (a planner approves every provisioning) that the test story contradicts,
# and the approval check in code/ that the code search must find.
# Usage: quick/test/prepare-test.sh [dir]   (default: ~/neos-quick-test; refuses to overwrite)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DIR="${1:-$HOME/neos-quick-test}"
if [ -e "$DIR" ]; then
  echo "$DIR exists already. Remove it first (rm -rf \"$DIR\") or pass another folder." >&2; exit 1
fi
mkdir -p "$DIR/stories" "$DIR/code"
cp -R "$ROOT/evals/po/fixture/." "$DIR/stories/"

C="$DIR/code"
mkdir -p "$C/src/main/java/com/neos/provisioning" "$C/src/main/java/com/neos/transmission" \
         "$C/src/main/webapp/app/provisioning"
cat > "$C/README.md" <<'EOF'
# Fake NEOS code - for the AWS Quick test only

Not real NEOS code. A few files so the PO kit's read-only code search has something to find.
EOF
cat > "$C/src/main/java/com/neos/provisioning/ProvisioningService.java" <<'EOF'
package com.neos.provisioning;

import com.neos.transmission.Transmission;

/** Starts SRT Connect provisioning for a transmission. */
public class ProvisioningService {

    private final ProvisioningRepository repository;
    private final CapacityChecker capacityChecker;

    public ProvisioningService(ProvisioningRepository repository, CapacityChecker capacityChecker) {
        this.repository = repository;
        this.capacityChecker = capacityChecker;
    }

    /** D-004: nothing is provisioned before a planner (role PLAN) approves it. */
    public Provisioning start(Transmission transmission, Approval approval) {
        if (approval == null || !approval.isApprovedByRole("PLAN")) {
            throw new IllegalStateException("Provisioning needs a planner approval");
        }
        capacityChecker.assertNoClash(transmission);
        Provisioning p = Provisioning.from(transmission, approval);
        return repository.save(p);
    }

    /** Pending requests shown to planners in the approval list. */
    public java.util.List<Provisioning> pendingApprovals() {
        return repository.findByStatus(ProvisioningStatus.WAITING_APPROVAL);
    }
}
EOF
cat > "$C/src/main/java/com/neos/provisioning/ApprovalController.java" <<'EOF'
package com.neos.provisioning;

/** REST: GET /api/provisioning/pending, POST /api/provisioning/{id}/approve (role PLAN only). */
public class ApprovalController {

    private final ProvisioningService service;

    public ApprovalController(ProvisioningService service) {
        this.service = service;
    }

    @RolesAllowed("PLAN")
    public Object approve(long id, String plannerLogin) {
        return service.start(service.load(id), Approval.by(plannerLogin, "PLAN"));
    }
}
EOF
cat > "$C/src/main/java/com/neos/transmission/RecurringTransmission.java" <<'EOF'
package com.neos.transmission;

/** A transmission repeated on a schedule (e.g. every Saturday 20:00). Each occurrence is a Transmission. */
public class RecurringTransmission {
    private String rule;            // iCal RRULE
    private int occurrencesCreated;
    public java.util.List<Transmission> nextOccurrences(int count) { return java.util.List.of(); }
}
EOF
cat > "$C/src/main/webapp/app/provisioning/approval-list.component.ts" <<'EOF'
// Planner's list of provisionings waiting for approval (journey J3). One "Approve" button per row.
export class ApprovalListComponent {
  pending: Array<{ id: number; transmission: string; requestedAt: string }> = [];
  approve(id: number): void { /* POST /api/provisioning/{id}/approve */ }
}
EOF

for r in stories code; do
  ( cd "$DIR/$r" && git init -q -b main 2>/dev/null || git init -q
    cd "$DIR/$r" && git add -A && git -c user.email=test@local -c user.name=test commit -qm "quick test fixture" )
done

cat <<EOF
Test workspace ready:
  $DIR/stories   -> Quick: Customize > Knowledge, access Full
  $DIR/code      -> Quick: Customize > Knowledge, access Read Only
Next: follow quick/test/TEST-CASE.md from step 1.
EOF
