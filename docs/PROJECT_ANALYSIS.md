# TME-Insight — Independent Project Analysis

**Analysed:** 8 December 2026 · `main` @ `24f8304` (1 uncommitted file modified)
**Scope:** full repository — FastAPI backend, Flutter frontend, local ML bundle, Supabase schema, docs
**Method:** static read of all 59 backend Python files (7,152 LOC) and 54 Dart files (14,619 LOC), plus executed probes on the installed environment (forged-JWT test, import-order test, error-handler repro, bundle load, test-collection attempt).

---

## 1. Executive summary

TME-Insight is a **clinical decision-support prototype** for H&E histopathology: it segments and types nuclei in breast-tissue microscopy, lets a pathologist confirm tumour context, and derives a spatial tumour-microenvironment (TME) state (`HOT` / `COLD` / `EXCLUDED` / `INDETERMINATE` / `NOT_ASSESSABLE` / `NOT_APPLICABLE`) plus a structured PDF report.

**Verdict: strong scientific engineering wrapped in an insecure deployment posture.**

- The **ML and domain layer is genuinely good** — checksum-verified local bundle, manifest-driven preprocessing, calibrated five-class probabilities with explicit abstention, a versioned interpretation policy that never silently coerces a state, and honest published limitations. This is well above typical FYP quality.
- The **application security layer is not production-shaped**, and in the *shipped configuration* it is trivially bypassable. Two independent probes I ran show any unauthenticated attacker can mint an admin session.
- The **frontend is well-architected but only cosmetically authorized**, and two files hold ~45% of the Dart code.
- **Tests exist but cannot run as documented** (`pytest` is not installed in the venv; the Flutter SDK on this machine is a broken snap).

| Dimension | Grade | One-line basis |
|---|---|---|
| Scientific / ML design | **A−** | Calibration, abstention, policy versioning, honest model card |
| Backend architecture | **B+** | Clean layering, but duplicated auth stacks and dead columns |
| Security & authz | **D** | JWT unverified; role from user-writable metadata; open admin endpoint |
| Frontend UX architecture | **B** | Coherent providers/router; two monolith files; client-only gating |
| Testing & CI | **D+** | 35 backend tests + 60 frontend tests written, none runnable; no CI |
| Delivery & documentation | **A−** | 21 work-package records, architecture docs, model card, user manual |
| Deployment readiness | **D** | Plain HTTP, unencrypted token store, no object storage, no WSI reader |

---

## 2. What the system actually is

**Three tiers plus a local model artifact:**

```
Flutter (Riverpod + go_router + Supabase Auth)
   │  JWT + multipart original image
   ▼
FastAPI  ──►  H&E gate ──► immutable source asset (SHA-256) + analysis_run row
   │                                    │
   │                                    ▼
   │                          RQ / dev-thread queue
   │                                    │
   │                          TME-Nuclei V2 (TorchScript, CPU)
   │                          tile → predict → watershed → 132-D type →
   │                          fuse → calibrate/abstain → stitch
   ▼                                    │
Supabase (Postgres + RLS)  ◄────────────┘  cells, spatial, TME, artifacts
   │
   ▼
Deterministic PDF report (reportlab)
```

**Verified component inventory**

| Layer | Key files | Notes |
|---|---|---|
| API entry | [main.py](../Backend/main.py) | 28 application routes (+ health/root/docs); lifespan loads model + queue |
| V2 analysis API | [analysis_v2.py](../Backend/app/routers/analysis_v2.py) | 15 endpoints, the real product surface |
| Orchestration | [analysis_service.py](../Backend/app/services/analysis_service.py) | 558 LOC; the whole pipeline lives here |
| ML | `app/ml/{model_manager,tiling,predictor,postprocessing,calibration,stitching}.py` | ~1,000 LOC, separated cleanly |
| Domain | `app/domain/{analysis,cells,quality,spatial,tme,tumor,image_metadata}.py` | frozen dataclasses, validated invariants |
| Persistence | [analysis_repository.py](../Backend/app/repositories/analysis_repository.py), 2 migrations | 8 V2 tables, RLS + CHECK constraints |
| Frontend | `lib/screens`, `lib/providers`, `lib/router`, `lib/services` | 40 files under `lib/` |
| Model bundle | `app/model_weights/tme_nuclei_v2/` (114 MB) | ResNet34+Transformer, PanNuke fold 3 |

**Model card (from the bundle's own release report)** — bPQ 0.650, mPQ 0.503, detection F1 0.791, neoplastic PQ 0.600; ECE improved 0.0364 → 0.0196 by temperature scaling (T=0.947); neoplastic acceptance at p ≥ 0.95 achieves 0.904 precision at 0.717 coverage. The card explicitly states it is a *nuclei* model, not a tumour-presence model, and lists six external validations still required. **This honesty is a significant credit to the project.**

---

## 3. What is genuinely strong

1. **Explicit scientific state machine.** [tme_policy.py](../Backend/app/services/tme_policy.py) refuses to coerce states: no QC → `NOT_ASSESSABLE`; untrusted MPP → `NOT_ASSESSABLE`; no confirmed tumour → `NOT_APPLICABLE`; insufficient evidence → `INDETERMINATE`. Legacy V1's coercion of `INDETERMINATE → Excluded` is documented as fixed in [WP-00](../docs/implementation/WP-00_COMPLETION.md).
2. **Scale trust is explicit, not silent.** Unknown MPP degrades to nuclei-only with physical metrics nulled, rather than assuming 0.25 µm/px (the documented V1 bug).
3. **Checksums verified at startup.** [model_manager.py](../Backend/app/ml/model_manager.py) validates `CHECKSUMS.sha256`, manifest identity, class order, and framework before serving.
4. **Deterministic, bounded reporting.** The PDF contains facts and provenance, not diagnoses or therapy recommendations — the V1 Gemini-based "treatment recommendation" path was deliberately removed.
5. **Immutable source preservation.** Original bytes are stored with SHA-256 and re-verified by the worker; job payloads carry IDs only.
6. **Exceptional process documentation.** 21 `WP-xx_COMPLETION.md` records with *files changed / behaviour changed / remaining risks / intentional deviations*, plus architecture diagrams, a pathologist user manual, and a defence deck. The "remaining risks" sections are honest.
7. **Rate limiting and structured error middleware exist**, environment guards fail closed in production for wildcard CORS and missing JWT secret ([main.py:45-55](../Backend/main.py#L45-L55)) — the intent is right even where the wiring is not.

---

## 4. Critical defects (all verified by execution, not inference)

### C1 — JWT signature verification is disabled in the shipped configuration
[app/middleware/auth.py:59-87](../Backend/app/middleware/auth.py#L59-L87)

If `SUPABASE_JWT_SECRET` is unset, the code falls back to `jwt.get_unverified_claims(token)`; the production guard only fires when `ENV=production`. The shipped `.env` has **`ENV=development` and no `SUPABASE_JWT_SECRET`** (confirmed). Probe result:

```python
jwt.encode({"sub":"attacker-uuid","email":"a@b.com","exp":1,
            "user_metadata":{"role":"admin"}}, "attacker-secret", algorithm="HS256")
# → accepted: user_id=attacker-uuid role=admin is_admin=True
```

An expired token signed with an attacker-chosen key is accepted. **Full authentication bypass**; every tenant boundary collapses.

*Fix:* make `SUPABASE_JWT_SECRET` mandatory unconditionally (fail startup, not per-request 503), and document it in `.env.example`, which currently omits it.

### C2 — Privilege escalation through user-writable metadata
[app/middleware/auth.py:98](../Backend/app/middleware/auth.py#L98)

```python
role = app_meta.get("role") or user_meta.get("role", "clinician")
```

Supabase allows a user to write their own `user_metadata`. Registration paths — both the backend ([auth.py:206-210](../Backend/app/routers/auth.py#L206-L210)) and the Flutter client ([auth_provider.dart:68-75](../Frontend/lib/providers/auth_provider.dart#L68-L75)) — store `role` only in `user_metadata`, so `app_metadata.role` is empty for every self-registered user and the fallback always wins. Any user can set `role: "admin"` and obtain administrator authorisation. The Flutter router mirrors the same fallback ([auth_provider.dart:27](../Frontend/lib/providers/auth_provider.dart#L27)), so the admin UI also unlocks.

There are **three competing sources of truth for role**: `app_metadata.role`, `user_metadata.role`, and the `public.users.role` column. Only the first is trustworthy, and it is never populated by registration.

*Fix:* resolve role from `public.users.role` server-side (or a JWT-embedded `app_metadata.role`), never from `user_metadata`, and deny on unknown values instead of defaulting to `clinician`.

### C3 — Unauthenticated service-role endpoint that confirms emails
[app/routers/auth.py:510-530](../Backend/app/routers/auth.py#L510-L530)

`POST /auth/admin/confirm-email` has **no auth dependency**. It uses the service-role key to call `auth.admin.update_user_by_email`. In `ENV=development` the test-email restriction is bypassed entirely, so any address can be confirmed. It is rate-limited (10/min) but otherwise open.

*Fix:* add `Depends(require_admin)` and compile the endpoint out of production builds.

### C4 — Application error contract is broken
[main.py:104](../Backend/main.py#L104)

```python
app.add_exception_handler(AppError, lambda request, exc: exc)
```

Starlette invokes the handler and expects a `Response`; returning an exception raises `TypeError`. Reproduced in isolation: an `AppError`-derived 409/401 becomes a **500 "An unexpected error occurred"**. This fires on real user paths — duplicate signup (`ConflictError`, `auth.py:199`) and bad login (`AuthenticationError`, `auth.py:373`) — so the client-visible error contract silently degrades, and `ErrorHandlerMiddleware`'s correct formatting is unreachable.

*Fix:* delete line 104; let `ErrorHandlerMiddleware` do the job, or return `JSONResponse` from the handler.

### C5 — Stitching is O(N²) and will not scale past small ROIs
[app/ml/stitching.py:96-100](../Backend/app/ml/stitching.py#L96-L100)

```python
for left_index, left in enumerate(instances):
    for right_index in range(left_index + 1, len(instances)):
```

Measured ~1.4 µs per bbox-rejected pair: 4,000 nuclei ≈ 11 s; ~12,000 nuclei (≈1 mm²) ≈ 100 s; a full slide is infeasible. `_mask_iou` additionally rebuilds pixel sets per pair.

*Fix:* bucket instances by global bounding box / 256-px tile neighbourhood (or a centroid KD-tree) and run union-find only inside buckets. This is a ~10-line change with a large asymptotic win.

### C6 — The tumour annotation is scientifically cosmetic
[spatial_engine.py:55-65](../Backend/app/services/spatial_engine.py#L55-L65)

`tumor_polygon_px` is only converted to `tumor_area_mm2`. `tumor_membership` ([cells.py:53](../Backend/app/domain/cells.py#L53)) is never assigned anywhere in the codebase — only read and persisted. Consequently `intratumoral_immune_density_mm2`, `peritumoral_*`, and `boundary_infiltration_score` are **always `None`**, and the TME state depends solely on mean nearest-neighbour distance. Selecting `ANNOTATED_REGION` therefore cannot change the classification. `recompute-tme` additionally drops the polygon ([analysis_v2.py:445-451](../Backend/app/routers/analysis_v2.py#L445-L451)), silently losing tumour area.

*Fix:* rasterise the polygon, assign `tumor_membership`, compute region-scoped densities, and reload the stored polygon on recompute.

---

## 5. High-severity issues

| # | Issue | Location | Impact |
|---|---|---|---|
| H1 | Every request creates a **service-role** Supabase client, bypassing RLS; the hand-written `verify_patient_access` is the only guard | [supabase_client.py:10-41](../Backend/app/db/supabase_client.py#L10-L41), [access_control.py:28-36](../Backend/app/utils/access_control.py#L28-L36) | Docs claim RLS defence-in-depth; in reality RLS is inert. Also a new HTTP pool per request. |
| H2 | Admin RLS policy is self-referential: `USING (role = 'admin')` tests the row, not the requester | [20260826_core_schema.sql:97-99](../Backend/migrations/20260826_core_schema.sql#L97-L99) | Grants nothing and leaks admin rows if the anon key is ever used. |
| H3 | Patient-role users can reach `/patients`, `/reports`, and any `/patients/:id`, `/sessions/:id`, `/v2/analysis/:id` | [app_router.dart:159-182](../Frontend/lib/router/app_router.dart#L159-L182) | Client-side gating only; server checks are the sole real barrier. |
| H4 | `PatientDashboardScreen` renders `dashboard.patients.first` from an unscoped list | [patient_dashboard_screen.dart:31](../Frontend/lib/screens/patient_dashboard_screen.dart#L31) | Wrong-patient display risk. |
| H5 | No rate limiting on any `/v2` route, including 100 MB uploads; the configured `"analysis": "1/hour"` is dead code | [rate_limit.py:37](../Backend/app/middleware/rate_limit.py#L37) | Trivial DoS / cost amplification. |
| H6 | Client-supplied MPP is trusted with no plausibility bounds, and there is no decoded-pixel cap before `cv2.imdecode` | [preprocessing.py:98-138](../Backend/app/ml/preprocessing.py#L98-L138), [image_asset_service.py:44](../Backend/app/services/image_asset_service.py#L44) | `mpp=0.0001` yields a degenerate 1-px image that still produces a physical TME state; 100 MB compressed input is a decompression-bomb vector. |
| H7 | JWTs stored unencrypted in Hive (`supabase_flutter` default); no `flutter_secure_storage` | [main.dart:12-18](../Frontend/lib/main.dart#L12-L18) | Token theft on rooted/backed-up devices. |
| H8 | `apiBaseUrl` silently defaults to `http://127.0.0.1:8000`; the live `.env` points at `http://192.168.100.44:8000` | [app_config.dart:6](../Frontend/lib/config/app_config.dart#L6) | Plain HTTP for clinical images; release builds ship a localhost default. |
| H9 | 30 s Dio timeouts versus 100 MB accepted uploads | [api_service.py:21-22](../Frontend/lib/services/api_service.dart#L21-L22) | Large uploads deterministically fail. |
| H10 | `load_dotenv()` runs *after* module-level `os.getenv` in `auth.py`; only works because `supabase_client` happens to import first | [main.py:36](../Backend/main.py#L36) vs [auth.py:11-15](../Backend/app/middleware/auth.py#L11-L15) | Fragile import-order dependency; reordering imports silently disables auth config. |
| H11 | CORS reads `CORS_ORIGINS` but `.env` defines `ALLOWED_ORIGINS` | [main.py:109](../Backend/main.py#L109) | Config silently ignored → falls back to `localhost:3000`. |
| H12 | `POST /auth/signup` inserts into `public.users` although a trigger already creates that row | [auth.py:225](../Backend/app/routers/auth.py#L225), [schema trigger:26-47](../Backend/migrations/20260826_core_schema.sql#L26-L47) | Unique-violation → 500 on the documented signup path. |

---

## 6. Medium / design-level observations

**Duplicated auth stacks.** The client authenticates directly against Supabase Auth ([auth_provider.dart](../Frontend/lib/providers/auth_provider.dart)), while the backend exposes a parallel, largely unused `/auth/signup`, `/auth/login`, `/auth/logout`. The two disagree (backend validates password strength and role; client does not), and `/auth/logout` calls `sign_out()` on a service-role client, which cannot revoke the caller's stateless JWT while the docstring claims it does. Consolidate on one path.

**Unreachable code paths in the model contract.** `ScaleSource.WSI_METADATA` is unreachable because only `cv2.imdecode` is used (no OpenSlide, no `openslide.*` tags). `MAGNIFICATION_POLICY` is unreachable because `ScaleResolver()` is constructed without a policy ([analysis_service.py:70](../Backend/app/services/analysis_service.py#L70)). There is no whole-slide reader, so the product currently handles rectangular images only.

**Dead schema.** `analysis_runs.quality_status` is never written (zero references). Stages `INSTANCE_RECONSTRUCTION`, `CALIBRATION`, `AWAITING_TUMOR_CONTEXT` exist in the CHECK constraint but are never persisted. No audit trail for clinician tumour-context overrides — only latest state, which is a clinical-governance gap.

**QC failure is modelled as success.** A failed quality gate produces a `COMPLETE` run with zero cells rather than a distinct failure state ([analysis_service.py:194-217](../Backend/app/services/analysis_service.py#L194-L217)). Defensible, but it conflates "analysed, nothing found" with "not analysable".

**Abstention is lopsided by design.** Neoplastic acceptance at 0.95 versus 0.55 for the other four classes, with `minimum_neoplastic=3`, will push many runs to `INDETERMINATE`. That is the scientifically conservative choice — but it should be surfaced as an expected UX outcome, not treated as a bug.

**Raw exceptions reach clients** in `patients.py` and `analytics.py` (e.g. `detail=str(e)`), and a 404-before-403 ordering in `_authorize_session` leaks resource existence.

**Two monolithic frontend files.** `project_overview_screen.dart` (3,847 lines, **74 classes**) and `analysis_workspace.dart` (2,729 lines, **38 classes**) are *file-level* monoliths, not single giant `build()` methods — the decomposition into small private widgets is idiomatic. The real costs are (a) testability: private widgets force whole-workspace pumps, and (b) the landing page builds all ten sections eagerly in one `Column`, with six `findRenderObject` layout reads on every scroll tick ([project_overview_screen.dart:89-100](../Frontend/lib/screens/project_overview_screen.dart#L89-L100)). The uncommitted change is a responsive-overflow fix in the floating nav.

**Duplicated widget vocabulary.** `_Panel` vs `SectionPanel`, `_StatusPill` vs `StatusBadge`, and a family of near-identical metric boxes suggest the UI was built in parallel by different passes.

**Dependency hygiene.** `requirements.txt` lists `python-jose`, `python-multipart`, and `email-validator` twice, the last three unpinned; `pytest` is absent despite being the documented test runner. The venv has drifted (`httpx` 0.27.2 installed vs 0.25.2 pinned; torchvision 0.29.2 against torch 2.1.1). `pubspec.yaml` declares `sdk: >=3.1.0` while go_router 17.4.0 needs 3.10.

---

## 7. Testing reality

| Suite | Written | Runnable | Coverage character |
|---|---|---|---|
| Backend `tests/v2/` | 35 functions across 8 files | **No** — `ModuleNotFoundError: No module named 'pytest'` | Good unit coverage of calibration, tiling, stitching, QC, policy, bundle checksums; **zero** router/HTTP tests |
| Backend `tests/test_security.py` | constructs `AuthUser` directly | No | Never parses a token — which is precisely why C1/C2 are invisible to the suite |
| Frontend `test/` | 60 tests, 143 expectations | **No** — Flutter is a broken snap (`DBus Error.InvalidArgs`) | Widget rendering and provider success/error paths |
| Frontend integration | 1 test | No | Un-awaited `app.main()`, requires live Supabase, skips its own assertions |

Two structural test problems beyond runnability:

- **Tests assert against re-implementations.** `auth_provider_test.dart` declares a local `resolveRole` and tests that, never importing production `resolveUserRole`. `auth_guard_test.dart` builds a fake `MaterialApp` with inline conditionals instead of importing `appRouterProvider` — so the real redirect holes (H3) are untested.
- **Every persistence path is mocked.** `MemoryRepository` / `_FakeClient` mean no test exercises actual Supabase query construction, RLS SQL, tenancy, or concurrency.

There is **no CI configuration anywhere** in the repository.

---

## 8. Prioritised remediation plan

**Before any demonstration or submission (≈1 day)**

1. Add `SUPABASE_JWT_SECRET` to `Backend/.env` and `.env.example`; fail startup if absent in *any* environment (C1).
2. Change role resolution to `app_metadata.role` only, deny unknown, and remove the `user_metadata` fallback in both backend and Flutter (C2).
3. Add `Depends(require_admin)` to `/auth/admin/confirm-email` (C3).
4. Delete the broken `add_exception_handler` line (C4) — one line, restores correct 4xx codes.
5. Add `pytest`, `pytest-asyncio`, `httpx` to requirements and actually run `pytest tests/v2 -q`; record the real output in the README (C-adjacent).

**Before calling it deployable (≈1 week)**

6. Bucket the stitching union-find; add a benchmark test at 12k instances (C5).
7. Implement `tumor_membership` and region-scoped densities; persist/reload the polygon on recompute (C6).
8. Clamp MPP to a plausible range and cap decoded megapixels (H6); add `@limiter.limit` to `/v2` uploads (H5).
9. Correct the admin RLS policy to test the requester; document that the backend uses the service role and RLS is *not* the tenancy control (H1–H2).
10. Route all patient-scoped Flutter routes through role guards; replace `patients.first` with a JWT-scoped `GET /patients/me` (H3–H4).
11. Switch token storage to a secure store; require HTTPS; per-request `sendTimeout` and chunked upload (H7–H9).
12. Unify CORS on `CORS_ORIGINS`, strip and validate it, and remove the `ALLOWED_ORIGINS` duplicate (H11).

**Before clinical use (out of scope, correctly flagged by the project)**

13. A tumour-presence model trained and externally validated on breast data — the current bundle is nuclei-only, and the release report says so.
14. OpenSlide/whole-slide ingestion, GPU parity, staged RLS validation, worker kill/restart drills.
15. The six external validations listed in `model_release_report.md`.

---

## 9. Assessment against FYP criteria

- **Technical difficulty — high.** TorchScript deployment with manifest-driven preprocessing, calibrated abstention, cross-tile stitching, and a versioned clinical policy is well beyond a CRUD project.
- **Scientific rigour — high.** The unwillingness to coerce `INDETERMINATE`, explicit scale trust, and the model card's limitations section are the marks of supervised, honest work. The release report's "required external validation" list is exactly what a reviewer wants to see.
- **Software engineering — mixed.** Layering, domain modelling, and documentation are excellent; auth, config management, and test executability are weak, and the git history is squashed into three commits despite 21 documented work packages.
- **Principal risk to the defence:** an examiner asking "show me the admin view" followed by "how is admin enforced?" The answer today is *client-side metadata the user can edit*. Fixing C1–C4 turns the weakest section into a defensible one, and all four are small changes.

**The gap is not in the science. It is a thin, fixable security and operational shell around a solid scientific core.**
