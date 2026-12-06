from pydantic import BaseModel, EmailStr, Field, validator
from typing import Optional, List
from datetime import datetime
from uuid import UUID


# ============= User Models =============
class UserBase(BaseModel):
    email: EmailStr
    full_name: str
    role: str = Field(default="clinician", pattern="^(clinician|admin|patient)$")


class UserCreate(UserBase):
    password: str


class UserResponse(UserBase):
    id: UUID
    created_at: datetime

    class Config:
        from_attributes = True


# ============= Patient Models =============
class PatientBase(BaseModel):
    full_name: str
    date_of_birth: str  # ISO format YYYY-MM-DD
    gender: str
    diagnosis: str


class PatientCreate(BaseModel):
    full_name: str
    date_of_birth: str  # ISO format YYYY-MM-DD
    gender: str
    diagnosis: str
    patient_user_id: Optional[UUID] = None  # Link to patient user account (optional)
    patient_email: Optional[EmailStr] = None
    patient_password: Optional[str] = None

    @validator("patient_password")
    def validate_patient_password(cls, v, values):
        if v and not values.get("patient_email"):
            raise ValueError("patient_email is required when patient_password is provided")
        return v


class PatientUpdate(BaseModel):
    full_name: Optional[str] = None
    gender: Optional[str] = None
    diagnosis: Optional[str] = None


class PatientResponse(PatientBase):
    id: UUID
    clinician_id: UUID
    patient_user_id: Optional[UUID] = None
    created_at: datetime

    class Config:
        from_attributes = True


class PatientDashboard(BaseModel):
    """Dashboard view for patient - shows their own medical info and sessions"""
    id: UUID
    full_name: str
    date_of_birth: str
    gender: str
    diagnosis: str
    clinician_id: UUID  # Their assigned clinician
    created_at: datetime
    # To be populated by frontend via separate queries

    class Config:
        from_attributes = True


# ============= Biopsy Session Models =============
class SessionBase(BaseModel):
    patient_id: UUID
    image_url: Optional[str] = None
    status: str = Field(default="pending", pattern="^(pending|processing|complete|completed|failed)$")


class SessionCreate(BaseModel):
    patient_id: UUID
    image_url: Optional[str] = None  # Optional at creation; can be set later


class SessionResponse(SessionBase):
    id: UUID
    session_date: datetime
    created_at: datetime

    class Config:
        from_attributes = True


class SessionStatus(BaseModel):
    id: UUID
    status: str
    image_url: Optional[str] = None
    session_date: datetime


# ============= Segmentation Result Models =============
class SegmentationResultBase(BaseModel):
    neoplastic_count: int
    inflammatory_count: int
    connective_count: int
    dead_count: int
    epithelial_count: int
    mean_neoplastic_to_inflammatory_distance: float
    median_neoplastic_to_inflammatory_distance: float
    tme_phenotype: str = Field(pattern="^(Hot|Cold|Excluded)$")
    phenotype_score: float


class SegmentationResultResponse(SegmentationResultBase):
    id: UUID
    session_id: UUID
    created_at: datetime

    class Config:
        from_attributes = True


class SegmentationResultWithSession(SegmentationResultResponse):
    session: SessionResponse


# ============= Analyze Request/Response Models =============
class AnalyzeRequest(BaseModel):
    pass


class AnalyzeResponse(BaseModel):
    session_id: UUID
    status: str = "processing"
    message: str = "Image analysis started. Please poll for results."


# ============= Report Models =============
class ReportBase(BaseModel):
    report_url: Optional[str] = None


class ReportResponse(ReportBase):
    id: UUID
    session_id: UUID
    patient_id: UUID
    generated_at: datetime

    class Config:
        from_attributes = True


class ReportGenerationResponse(BaseModel):
    session_id: UUID
    status: str = "generating"
    message: str = "Report generation started. Please poll for results."


# ============= Analytics Models =============
class PhenotypeDistribution(BaseModel):
    hot_count: int
    cold_count: int
    excluded_count: int


class AnalyticsSummary(BaseModel):
    total_sessions: int
    phenotype_distribution: PhenotypeDistribution
    active_clinicians: int
    sessions_per_month: dict  # {month: count}

# ============= Spatial Metrics Models (NEW - Production Pipeline) =============
class SpatialMetricsBase(BaseModel):
    avg_dist_um: float
    neo_count: int
    imm_count: int
    density_ratio: float
    tme_phenotype: str = Field(pattern="^(HOT|EXCLUDED|COLD|INDETERMINATE)$")
    status: str


class SpatialMetricsResponse(SpatialMetricsBase):
    id: UUID
    session_id: UUID
    created_at: datetime

    class Config:
        from_attributes = True


# ============= Clinical Report Models (NEW - Production Pipeline) =============
class ClinicalReportBase(BaseModel):
    report_text: Optional[str] = None
    pdf_path: Optional[str] = None


class ClinicalReportResponse(ClinicalReportBase):
    id: UUID
    session_id: UUID
    metrics_id: Optional[UUID] = None
    created_at: datetime

    class Config:
        from_attributes = True


class BiopsySessionWithMetadata(SessionResponse):
    """Extended session model with magnification info"""
    magnification: Optional[str] = "40x"
    mpp: Optional[float] = 0.25
    was_scaled: Optional[bool] = False

# ============= Error Models =============
class ErrorResponse(BaseModel):
    detail: str
    status_code: int
