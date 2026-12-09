"""Build the TME-Insight defence deck (dark theme, 16:9)."""

from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.oxml.ns import qn
from lxml import etree

# ---------------------------------------------------------------- theme
BG        = RGBColor(0x14, 0x17, 0x1C)
SURFACE   = RGBColor(0x1A, 0x1E, 0x25)
SURFACE2  = RGBColor(0x21, 0x26, 0x2F)
BORDER    = RGBColor(0x2B, 0x31, 0x3C)
BORDER_HI = RGBColor(0x3A, 0x42, 0x50)
TEXT      = RGBColor(0xEC, 0xEE, 0xF2)
MUTED     = RGBColor(0xA0, 0xA8, 0xB7)
DIM       = RGBColor(0x6B, 0x73, 0x83)
VIOLET    = RGBColor(0x7B, 0x68, 0xEE)
VIOLET_L  = RGBColor(0x9D, 0x8F, 0xF5)
ROSE      = RGBColor(0xD6, 0x5A, 0x8F)
GREEN     = RGBColor(0x3F, 0xB9, 0x84)
AMBER     = RGBColor(0xE0, 0xA4, 0x3A)
RED       = RGBColor(0xE0, 0x5D, 0x6F)
BLUE      = RGBColor(0x56, 0x9C, 0xD6)

HEAD = "Segoe UI Semibold"
BODY = "Segoe UI"

W, H = 13.333, 7.5
prs = Presentation()
prs.slide_width = Inches(W)
prs.slide_height = Inches(H)
BLANK = prs.slide_layouts[6]


# ---------------------------------------------------------------- helpers
def slide():
    s = prs.slides.add_slide(BLANK)
    bg = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(W), Inches(H))
    bg.fill.solid(); bg.fill.fore_color.rgb = BG
    bg.line.fill.background(); bg.shadow.inherit = False
    return s


def track(run, spc=110):
    rPr = run.font._rPr
    rPr.set("spc", str(spc))


def textbox(s, x, y, w, h, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
    tb = s.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    tf.vertical_anchor = anchor
    tf.paragraphs[0].alignment = align
    return tb, tf


def para(tf, first=False, space_before=0, space_after=0, line=1.15, align=PP_ALIGN.LEFT):
    p = tf.paragraphs[0] if first else tf.add_paragraph()
    p.space_before = Pt(space_before)
    p.space_after = Pt(space_after)
    p.line_spacing = line
    p.alignment = align
    return p


def run(p, text, size, color, bold=False, font=BODY, spc=None, italic=False):
    r = p.add_run()
    r.text = text
    f = r.font
    f.size = Pt(size); f.bold = bold; f.italic = italic
    f.name = font; f.color.rgb = color
    if spc is not None:
        track(r, spc)
    return r


def rect(s, x, y, w, h, fill=SURFACE, line_color=BORDER, radius=0.055, lw=1.0):
    sh = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    if radius is not None:
        try:
            sh.adjustments[0] = radius
        except Exception:
            pass
    if fill is None:
        sh.fill.background()
    else:
        sh.fill.solid(); sh.fill.fore_color.rgb = fill
    if line_color is None:
        sh.line.fill.background()
    else:
        sh.line.color.rgb = line_color
        sh.line.width = Pt(lw)
    sh.shadow.inherit = False
    return sh


def hline(s, x, y, w, color=BORDER, h=0.014):
    ln = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    ln.fill.solid(); ln.fill.fore_color.rgb = color
    ln.line.fill.background(); ln.shadow.inherit = False
    return ln


def header(s, kicker, title, sub=None):
    _, tf = textbox(s, 0.85, 0.62, 11.6, 0.3)
    p = para(tf, first=True)
    run(p, kicker.upper(), 11, VIOLET_L, bold=True, font=HEAD, spc=170)

    _, tf2 = textbox(s, 0.85, 1.02, 11.6, 0.9)
    p2 = para(tf2, first=True, line=1.0)
    run(p2, title, 31, TEXT, bold=True, font=HEAD)

    if sub:
        _, tf3 = textbox(s, 0.85, 1.92, 10.6, 0.5)
        p3 = para(tf3, first=True, line=1.2)
        run(p3, sub, 15, MUTED)


def footer(s, n, label="TME-Insight  ·  FYP Defence"):
    hline(s, 0.85, 6.92, 11.63, BORDER)
    _, tf = textbox(s, 0.85, 7.02, 7.0, 0.28)
    p = para(tf, first=True)
    run(p, label, 9.5, DIM, spc=60)

    _, tf2 = textbox(s, 11.1, 7.02, 1.38, 0.28, align=PP_ALIGN.RIGHT)
    p2 = para(tf2, first=True, align=PP_ALIGN.RIGHT)
    run(p2, f"{n:02d} / 21", 9.5, DIM, spc=60)


def bullets(s, items, x=0.85, y=2.30, w=6.9, size=16.5, gap=17, line=1.3, h=4.2):
    _, tf = textbox(s, x, y, w, h)
    for i, item in enumerate(items):
        p = para(tf, first=(i == 0), space_after=gap, line=line)
        if isinstance(item, tuple):
            head, rest = item
            run(p, "▸   ", size - 2, VIOLET, bold=True)
            run(p, head, size, TEXT, bold=True)
            run(p, "  " + rest, size, MUTED)
        else:
            run(p, "▸   ", size - 2, VIOLET, bold=True)
            run(p, item, size, MUTED)


def stat(s, x, y, w, h, value, label, color=VIOLET_L, vsize=40, lsize=11):
    rect(s, x, y, w, h, SURFACE, BORDER)
    _, tf = textbox(s, x + 0.28, y + 0.24, w - 0.5, h - 0.4)
    p = para(tf, first=True, line=1.0)
    run(p, value, vsize, color, bold=True, font=HEAD)
    p2 = para(tf, space_before=5, line=1.15)
    run(p2, label, lsize, DIM, spc=40)


def notes(s, text):
    s.notes_slide.notes_text_frame.text = text


# ================================================================ 1 TITLE
s = slide()
bar = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.85), Inches(1.55), Inches(0.055), Inches(2.55))
bar.line.fill.background(); bar.shadow.inherit = False
try:
    bar.fill.gradient()
    bar.fill.gradient_angle = 90
    st = bar.fill.gradient_stops
    st[0].color.rgb = VIOLET; st[0].position = 0.0
    st[1].color.rgb = ROSE;   st[1].position = 1.0
except Exception:
    bar.fill.solid(); bar.fill.fore_color.rgb = VIOLET

_, tf = textbox(s, 1.25, 1.42, 10.9, 0.3)
p = para(tf, first=True)
run(p, "FINAL YEAR PROJECT  ·  DEFENCE", 11.5, VIOLET_L, bold=True, font=HEAD, spc=200)

_, tf = textbox(s, 1.25, 1.80, 10.9, 0.95)
p = para(tf, first=True, line=1.0)
run(p, "TME-Insight", 54, TEXT, bold=True, font=HEAD)

_, tf = textbox(s, 1.25, 2.86, 8.6, 1.1)
p = para(tf, first=True, line=1.28)
run(p, "Pathologist-assisted H&E nuclei and spatial tumour microenvironment decision support",
    19, MUTED)

hline(s, 1.25, 4.30, 6.6, BORDER_HI)

_, tf = textbox(s, 1.25, 4.52, 5.4, 1.5)
p = para(tf, first=True, space_after=4)
run(p, "Muhammad Talha Younas", 17, TEXT, bold=True, font=HEAD)
p = para(tf, space_after=16)
run(p, "01-135231-070", 12, DIM, spc=40)
p = para(tf, space_after=4)
run(p, "Muhammad Zubair", 17, TEXT, bold=True, font=HEAD)
p = para(tf)
run(p, "01-135231-096", 12, DIM, spc=40)

_, tf = textbox(s, 7.35, 4.52, 5.0, 1.5)
p = para(tf, first=True, space_after=4)
run(p, "SUPERVISOR", 10, DIM, bold=True, spc=150)
p = para(tf, space_after=18)
run(p, "Sir Abdur Rehman", 15, TEXT)
p = para(tf, space_after=4)
run(p, "DEPARTMENT OF COMPUTER SCIENCE", 10, DIM, bold=True, spc=150)
p = para(tf)
run(p, "Bahria University Islamabad", 15, TEXT)

_, tf = textbox(s, 1.25, 6.55, 9.0, 0.3)
p = para(tf, first=True)
run(p, "December 2026", 12, DIM, spc=80)

notes(s, "20 seconds. Say: 'Breast cancer diagnosis depends on a pathologist reading a slide "
         "and judging not just which cells are present, but how they are arranged. That spatial "
         "judgement is slow, subjective and rarely quantified. We built a decision-support system "
         "that finds and types nuclei, refuses to guess when physical scale is unknown, and keeps "
         "tumour confirmation in human hands.' Then hand over to Talha.")

# ================================================================ 2 PROBLEM
s = slide()
header(s, "The problem", "Reading a slide is a spatial judgement",
       "Pathologists assess nuclei type, density and arrangement — largely by eye.")
bullets(s, [
    ("Manual counting.", "Thousands of nuclei per field; counting is slow and variable between readers."),
    ("Spatial question.", "A 'hot' tumour is immune-infiltrated; a 'cold' one is not. Distance is the signal."),
    ("Existing tools.", "Most stop at segmentation and leave the spatial reasoning to the clinician."),
    ("Unreviewed output.", "A predicted label presented without confidence becomes a false certainty."),
], y=2.45, w=7.0)

rect(s, 8.25, 2.45, 4.25, 4.15, SURFACE, BORDER)
_, tf = textbox(s, 8.55, 2.70, 3.7, 0.3)
p = para(tf, first=True)
run(p, "WHAT THIS SYSTEM DOES", 9.5, GREEN, bold=True, spc=150)
_, tf = textbox(s, 8.55, 3.00, 3.7, 1.35)
for i, t in enumerate(["Finds and types nuclei", "Measures in micrometres", "Keeps review in the loop"]):
    p = para(tf, first=(i == 0), space_after=7, line=1.2)
    run(p, "✓  ", 13, GREEN, bold=True)
    run(p, t, 12.5, MUTED)

_, tf = textbox(s, 8.55, 4.52, 3.7, 0.3)
p = para(tf, first=True)
run(p, "WHAT IT DOES NOT DO", 9.5, RED, bold=True, spc=150)
_, tf = textbox(s, 8.55, 4.82, 3.7, 1.6)
for i, t in enumerate(["Diagnose disease", "Recommend treatment", "Predict response"]):
    p = para(tf, first=(i == 0), space_after=7, line=1.2)
    run(p, "✕  ", 13, RED, bold=True)
    run(p, t, 12.5, MUTED)
footer(s, 2)
notes(s, "Talha. Set the boundary early: this is decision support, not diagnosis. "
         "Saying what the system does NOT do makes the rest of the deck credible.")

# ================================================================ 3 WHY NOT ENOUGH
s = slide()
header(s, "The gap", "A nuclei map is not enough",
       "Five things must be true before a nucleus count means anything clinically.")
items = [
    ("01", "Provenance", "The original bytes and a digest must survive unknown to the model."),
    ("02", "Physical scale", "Pixels are not micrometres. Without MPP, distance is meaningless."),
    ("03", "Duplicate control", "Overlapping tiles predict the same nucleus more than once."),
    ("04", "Calibrated confidence", "Raw scores are over-confident; uncalibrated labels mislead."),
    ("05", "Human context", "Tumour presence is a clinical judgement, not a model output."),
]
cx, cy = 0.85, 2.42
for i, (num, head, body) in enumerate(items):
    if i < 3:
        x, w = cx + i * 3.92, 3.62
    else:
        x, w = cx + (i - 3) * 5.90, 5.55
    y = cy + (i // 3) * 2.16
    rect(s, x, y, w, 1.86, SURFACE, BORDER)
    _, tf = textbox(s, x + 0.30, y + 0.24, 3.0, 0.3)
    p = para(tf, first=True)
    run(p, num, 12, VIOLET_L, bold=True, font=HEAD, spc=100)
    _, tf = textbox(s, x + 0.30, y + 0.55, 3.05, 0.35)
    p = para(tf, first=True)
    run(p, head, 16, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x + 0.30, y + 0.97, w - 0.55, 0.8)
    p = para(tf, first=True, line=1.25)
    run(p, body, 11.5, MUTED)
footer(s, 3)
notes(s, "Talha. These five become the objectives on the next slide. "
         "Do not read all five — say the headers only, then land on 'tumour presence is a clinical judgement'.")

# ================================================================ 4 OBJECTIVES
s = slide()
header(s, "Objectives", "Five objectives, five verifiable outputs")
objs = [
    ("O1", "Preserve provenance", "Original bytes stored immutably with a SHA-256 digest, re-verified by the worker."),
    ("O2", "Screen inputs", "Reject non-H&E images deterministically, before any asset or run is created."),
    ("O3", "Resolve scale", "Accept scale from four trusted sources, or withhold all physical units."),
    ("O4", "Quantify nuclei", "Segment, type and calibrate five classes with explicit abstention."),
    ("O5", "Interpret spatially", "Human tumour context plus a versioned TME policy with six states."),
]
y = 2.20
for code, head, body in objs:
    rect(s, 0.85, y, 11.63, 0.79, SURFACE, BORDER, radius=0.10)
    _, tf = textbox(s, 1.08, y + 0.20, 0.7, 0.4)
    p = para(tf, first=True)
    run(p, code, 15, VIOLET_L, bold=True, font=HEAD, spc=40)
    _, tf = textbox(s, 1.85, y + 0.19, 2.55, 0.4)
    p = para(tf, first=True)
    run(p, head, 14.5, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, 4.55, y + 0.21, 7.7, 0.4)
    p = para(tf, first=True, line=1.2)
    run(p, body, 12, MUTED)
    y += 0.90
footer(s, 4)
notes(s, "Talha. One line per objective. The examiner will compare these to the thesis table, "
         "so keep the wording close to O1–O5 in the report.")

# ================================================================ 5 PRIOR WORK
s = slide()
header(s, "Prior work", "Established work, and the gap this project fills")
hline(s, 6.62, 2.35, 0.02, BORDER, h=3.55)

_, tf = textbox(s, 0.85, 2.30, 5.4, 0.32)
p = para(tf, first=True)
run(p, "ESTABLISHED", 10, GREEN, bold=True, spc=170)
_, tf = textbox(s, 0.85, 2.72, 5.4, 3.2)
for i, (h, b) in enumerate([
    ("PanNuke", "5-class nuclei dataset; ~7,900 images; standard benchmark"),
    ("HoVer-Net / Mask2Former", "Strong instance segmentation baselines"),
    ("Calibration", "Temperature scaling and selective prediction are mature"),
    ("Spatial biology", "Distance-based immune infiltration is an active field"),
]):
    p = para(tf, first=(i == 0), space_after=15, line=1.25)
    run(p, "▸  ", 11, GREEN, bold=True)
    run(p, h + "  ", 13.5, TEXT, bold=True)
    run(p, "— " + b, 12.2, MUTED)

_, tf = textbox(s, 7.05, 2.30, 5.4, 0.32)
p = para(tf, first=True)
run(p, "GAP", 10, AMBER, bold=True, spc=170)
_, tf = textbox(s, 7.05, 2.72, 5.4, 3.2)
for i, (h, b) in enumerate([
    ("No scale discipline", "Physical units reported without trusted MPP"),
    ("No review loop", "Outputs presented as final rather than provisional"),
    ("No provenance", "Model and configuration identity rarely recorded"),
    ("No refusal states", "Uncertainty collapsed into a binary answer"),
]):
    p = para(tf, first=(i == 0), space_after=15, line=1.25)
    run(p, "▸  ", 11, AMBER, bold=True)
    run(p, h + "  ", 13.5, TEXT, bold=True)
    run(p, "— " + b, 12.2, MUTED)

rect(s, 0.85, 6.05, 11.63, 0.62, SURFACE2, BORDER_HI, radius=0.12)
_, tf = textbox(s, 1.12, 6.19, 11.1, 0.36)
p = para(tf, first=True, line=1.1)
run(p, "This project integrates the four missing properties into one auditable workflow.",
    13.5, TEXT, bold=True)
footer(s, 5)
notes(s, "Talha, 60 seconds. Do not read every row. Say: 'The individual techniques are well "
         "established. What is missing is the combination — scale discipline, a review loop, "
         "provenance and explicit refusal states.'")

# ================================================================ 6 ARCHITECTURE
s = slide()
header(s, "System", "Four boundaries, four responsibilities",
       "The client never talks to the database. The API never runs the model.")

layers = [
    ("Presentation", "Flutter · Riverpod · Dio", "Shows state, collects clinician input", VIOLET),
    ("Application", "FastAPI · Pydantic", "Validates, authorises, orchestrates", VIOLET_L),
    ("Execution", "Background worker · TorchScript", "Runs inference; no HTTP, no DB logic", ROSE),
    ("Persistence", "PostgreSQL · local artifacts", "Structured records, overlays, reports", BLUE),
]
y = 2.32
for i, (name, stack, role, col) in enumerate(layers):
    rect(s, 0.85, y, 7.9, 0.92, SURFACE, BORDER)
    acc = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.85), Inches(y + 0.14), Inches(0.05), Inches(0.64))
    acc.fill.solid(); acc.fill.fore_color.rgb = col
    acc.line.fill.background(); acc.shadow.inherit = False
    _, tf = textbox(s, 1.12, y + 0.15, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, name, 13, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, 1.12, y + 0.50, 2.6, 0.3)
    p = para(tf, first=True)
    run(p, stack, 10.5, DIM, spc=20)
    _, tf = textbox(s, 3.95, y + 0.18, 4.6, 0.6, anchor=MSO_ANCHOR.MIDDLE)
    p = para(tf, first=True, line=1.15)
    run(p, role, 12, MUTED)
    if i < 3:
        _, tf = textbox(s, 4.55, y + 0.93, 0.5, 0.2)
        p = para(tf, first=True, align=PP_ALIGN.CENTER)
        run(p, "▼", 9, BORDER_HI)
    y += 1.14

rect(s, 9.05, 2.32, 3.43, 1.95, SURFACE, BORDER)
_, tf = textbox(s, 9.30, 2.52, 3.0, 0.3)
p = para(tf, first=True)
run(p, "ENQUEUED", 9.5, DIM, bold=True, spc=150)
_, tf = textbox(s, 9.30, 2.80, 2.95, 1.5)
p = para(tf, first=True, line=1.3)
run(p, "Only the analysis run ID crosses the queue boundary.", 12, TEXT)
p = para(tf, space_before=6, line=1.3)
run(p, "The worker reloads the image and re-verifies its digest.", 11, MUTED)

rect(s, 9.05, 4.45, 3.43, 1.55, SURFACE, BORDER)
_, tf = textbox(s, 9.30, 4.65, 3.0, 0.3)
p = para(tf, first=True)
run(p, "QUEUE MODES", 9.5, DIM, bold=True, spc=150)
_, tf = textbox(s, 9.30, 4.93, 2.95, 1.0)
p = para(tf, first=True, line=1.3)
run(p, "Production", 11.5, TEXT, bold=True)
run(p, "  Redis + RQ, retry policy", 11, MUTED)
p = para(tf, space_before=6, line=1.3)
run(p, "Development", 11.5, TEXT, bold=True)
run(p, "  single-thread executor", 11, MUTED)
footer(s, 6)
notes(s, "Zubair. The key sentence: 'The job payload carries only an ID — never the image or the "
         "model.' That is why a swapped file cannot be analysed.")

# ================================================================ 7 LIFECYCLE
s = slide()
header(s, "System", "Analysis is asynchronous, by design",
       "The model takes minutes. An HTTP request cannot wait that long.")

steps = [
    ("1", "Upload", "Validate, fingerprint,\nstore original"),
    ("2", "202 Accepted", "Return a run ID\nimmediately"),
    ("3", "Poll", "Client asks every\n2 seconds"),
    ("4", "Review", "Pathologist confirms\ntumour context"),
    ("5", "Report", "Deterministic PDF\nfrom stored facts"),
]
x = 0.85
bw, gap = 2.09, 0.30
for i, (n, head, body) in enumerate(steps):
    rect(s, x, 2.40, bw, 1.55, SURFACE, BORDER)
    _, tf = textbox(s, x + 0.24, 2.56, bw - 0.4, 0.3)
    p = para(tf, first=True)
    run(p, n, 11, VIOLET_L, bold=True, font=HEAD, spc=80)
    _, tf = textbox(s, x + 0.24, 2.84, bw - 0.4, 0.3)
    p = para(tf, first=True)
    run(p, head, 14, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x + 0.24, 3.22, bw - 0.42, 0.8)
    p = para(tf, first=True, line=1.25)
    run(p, body, 10.5, MUTED)
    if i < 4:
        _, tf = textbox(s, x + bw + 0.05, 3.10, 0.24, 0.3)
        p = para(tf, first=True, align=PP_ALIGN.CENTER)
        run(p, "▸", 12, VIOLET)
    x += bw + gap

rect(s, 0.85, 4.30, 5.62, 1.80, SURFACE, BORDER)
_, tf = textbox(s, 1.10, 4.52, 5.1, 0.3)
p = para(tf, first=True)
run(p, "WHY NOT RUN IT IN THE REQUEST", 9.5, AMBER, bold=True, spc=150)
_, tf = textbox(s, 1.10, 4.82, 5.1, 1.2)
for i, t in enumerate(["Requests time out; jobs do not",
                       "A dropped connection costs one poll, not the work",
                       "The worker can be retried independently"]):
    p = para(tf, first=(i == 0), space_after=7, line=1.2)
    run(p, "▸  ", 10, AMBER, bold=True)
    run(p, t, 11.5, MUTED)

rect(s, 6.85, 4.30, 5.63, 1.80, SURFACE, BORDER)
_, tf = textbox(s, 7.10, 4.52, 5.1, 0.3)
p = para(tf, first=True)
run(p, "WHAT THE CLIENT SEES", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 7.10, 4.82, 5.1, 1.2)
p = para(tf, first=True, line=1.3)
run(p, "Real stages, written by the worker:", 11.5, MUTED)
p = para(tf, space_before=5, line=1.35)
run(p, "Tiling  ·  Analyzing nuclei  ·  Stitching", 11.5, TEXT)
p = para(tf, space_before=1, line=1.35)
run(p, "Calibrating  ·  Interpreting TME", 11.5, TEXT)
footer(s, 7)
notes(s, "Zubair. This is the slide examiners remember. Say the 202 sentence once, clearly: "
         "'It returns a ticket and the client polls the ticket.'")

# ================================================================ 8 MODEL
s = slide()
header(s, "Model", "TME-Nuclei V2  ·  release 2.0.0",
       "ResNet-34 encoder, two-layer transformer bottleneck, seven simultaneous outputs.")
bullets(s, [
    ("Trained on PanNuke.", "Fold 3 held out; five biological classes."),
    ("Fixed contract.", "256 × 256 input at 0.25 µm per pixel."),
    ("Local inference.", "TorchScript on CPU; no network, no pretrained download."),
    ("Verified at boot.", "SHA-256 for every bundle file; refusal to start on mismatch."),
    ("Not a tumour gate.", "Nuclei only — human confirmation is required by design."),
], y=2.42, w=6.55, size=15.5, gap=15)

outs = [
    ("NP", "nucleus vs background", "2 ch", VIOLET),
    ("HV", "offset to centre", "2 ch", VIOLET),
    ("NT", "per-pixel cell type", "5 ch", VIOLET_L),
    ("CONTOUR", "boundary evidence", "1 ch", ROSE),
    ("SEED", "centres", "1 ch", ROSE),
    ("FEATURES", "embedding map", "32 ch", BLUE),
    ("CONTEXT", "patch summary", "64 val", BLUE),
]
y = 2.35
for name, desc, ch, col in outs:
    rect(s, 7.75, y, 4.72, 0.52, SURFACE, BORDER, radius=0.14)
    _, tf = textbox(s, 7.98, y + 0.12, 1.25, 0.3)
    p = para(tf, first=True)
    run(p, name, 10.5, col, bold=True, font=HEAD, spc=60)
    _, tf = textbox(s, 9.28, y + 0.13, 2.35, 0.3)
    p = para(tf, first=True)
    run(p, desc, 11, MUTED)
    _, tf = textbox(s, 11.62, y + 0.13, 0.75, 0.3, align=PP_ALIGN.RIGHT)
    p = para(tf, first=True, align=PP_ALIGN.RIGHT)
    run(p, ch, 9.5, DIM, spc=40)
    y += 0.61
footer(s, 8)
notes(s, "Zubair. Name them in two groups: five prediction heads, then two embeddings used to "
         "build the descriptor. Saying that distinction shows you understand the model, not just its outputs.")

# ================================================================ 9 SCALE
s = slide()
header(s, "Preprocessing", "Scale is a claim that must be earned",
       "Micrometres are only meaningful if the pixels-to-micron factor is trustworthy.")
srcs = [
    ("1", "Slide metadata", "openslide.mpp-x"),
    ("2", "Scanner metadata", "tiff.mpp-x, already in µm"),
    ("3", "Clinician input", "Typed MPP during upload"),
    ("4", "Magnification policy", "Objective power × lookup"),
]
y = 2.30
for n, name, detail in srcs:
    rect(s, 0.85, y, 5.55, 0.66, SURFACE, BORDER, radius=0.12)
    _, tf = textbox(s, 1.08, y + 0.19, 0.4, 0.3)
    p = para(tf, first=True)
    run(p, n, 11, VIOLET_L, bold=True, font=HEAD)
    _, tf = textbox(s, 1.50, y + 0.18, 2.5, 0.3)
    p = para(tf, first=True)
    run(p, name, 12.5, TEXT, bold=True)
    _, tf = textbox(s, 3.95, y + 0.19, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, detail, 10.5, DIM)
    y += 0.76

rect(s, 0.85, 5.30, 5.55, 0.92, RGBColor(0x24, 0x1F, 0x14), RGBColor(0x5C, 0x4A, 0x24), radius=0.12)
_, tf = textbox(s, 1.10, 5.48, 5.05, 0.62)
p = para(tf, first=True, line=1.25)
run(p, "No valid source  ", 12.5, AMBER, bold=True)
run(p, "→  scale untrusted", 11.5, MUTED)
p = para(tf, line=1.2)
run(p, "→  every distance and area is withheld", 11, MUTED)

_, tf = textbox(s, 7.05, 2.30, 5.4, 0.3)
p = para(tf, first=True)
run(p, "TWO THINGS THAT MATTER", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 7.05, 2.64, 5.4, 2.4)
p = para(tf, first=True, space_after=13, line=1.28)
run(p, "A coordinate can be valid in pixels while a distance in micrometres is not. "
       "We track every transform and convert only at the end.", 12.5, MUTED)
p = para(tf, space_after=13, line=1.28)
run(p, "An earlier version silently assumed 0.25 µm/px. That produced confident numbers "
       "built on a guess. We removed the fallback.", 12.5, MUTED)
p = para(tf, line=1.28)
run(p, "Resampling records its factor, so every centroid maps back exactly.", 12.5, MUTED)

rect(s, 7.05, 5.30, 5.43, 0.92, SURFACE, BORDER)
_, tf = textbox(s, 7.30, 5.48, 4.95, 0.6)
p = para(tf, first=True, line=1.25)
run(p, "scale_x = source MPP ÷ 0.25", 13, TEXT, bold=True, font=HEAD)
p = para(tf, line=1.2)
run(p, "0.5 µm/px → 2.0 → the image is enlarged, not shrunk", 10.5, DIM)
footer(s, 9)
notes(s, "Zubair. This is a differentiator. Say the 'confident numbers built on a guess' line — "
         "it shows you removed a flaw rather than inherited it.")

# ================================================================ 10 H&E GATE
s = slide()
header(s, "Preprocessing", "The H&E gate refuses bad input",
       "A deterministic check — not a model. It runs before anything is stored.")
conds = [
    ("Coloured tissue", "≥ 5%", "rejects greyscale"),
    ("Magenta hue", "≥ 20%", "rejects blue photos"),
    ("Hematoxylin", "≥ 15%", "rejects other stains"),
    ("No third stain", "≤ 0.10", "rejects trichrome"),
]
x = 0.85
for name, thr, why in conds:
    rect(s, x, 2.40, 2.72, 1.42, SURFACE, BORDER)
    _, tf = textbox(s, x + 0.24, 2.58, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, name, 12.5, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x + 0.24, 2.92, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, thr, 19, VIOLET_L, bold=True, font=HEAD)
    _, tf = textbox(s, x + 0.24, 3.38, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, why, 10, DIM)
    x += 2.94

rect(s, 0.85, 4.12, 5.62, 2.10, SURFACE, BORDER)
_, tf = textbox(s, 1.10, 4.34, 5.1, 0.3)
p = para(tf, first=True)
run(p, "WHY A HUE TEST", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 1.10, 4.64, 5.1, 1.6)
p = para(tf, first=True, line=1.3)
run(p, "Blue photographs carry plenty of optical density and would pass a "
       "hematoxylin-only test. The magenta requirement is what separates a "
       "stained slide from a picture of the sky.", 12, MUTED)

rect(s, 6.85, 4.12, 5.63, 2.10, SURFACE, BORDER)
_, tf = textbox(s, 7.10, 4.34, 5.1, 0.3)
p = para(tf, first=True)
run(p, "THE NEGATIVE TEST", 9.5, ROSE, bold=True, spc=150)
_, tf = textbox(s, 7.10, 4.64, 5.1, 0.6)
p = para(tf, first=True, line=1.25)
run(p, "A photograph of a cat must be rejected.", 14, TEXT, bold=True, font=HEAD)
_, tf = textbox(s, 7.10, 5.18, 5.1, 1.1)
p = para(tf, first=True, line=1.3)
run(p, "Upload returns 422 with no asset and no run row. The worker repeats the "
       "check, so a retried or legacy asset cannot bypass it.", 11.5, MUTED)
footer(s, 10)
notes(s, "Zubair. The cat line always lands. Then the technical reason: a segmentation network "
         "will always return something, so the refusal has to be code, not a prediction.")

# ================================================================ 11 PIXELS TO NUCLEI
s = slide()
header(s, "Inference", "From dense maps to separate nuclei",
       "Tiling, then marker-controlled watershed.")
steps = [
    ("Tile", "256 × 256, 64 px overlap, stride 192"),
    ("Skip glass", "Tiles below 5% tissue are dropped"),
    ("Foreground", "Nucleus probability ≥ 0.45"),
    ("Seeds", "Seed probability ≥ 0.60"),
    ("Watershed", "Boundary = 0.6 · HV gradient + 0.4 · contour"),
]
y = 2.32
for i, (h, b) in enumerate(steps):
    _, tf = textbox(s, 0.85, y + 0.16, 0.42, 0.3)
    p = para(tf, first=True)
    run(p, str(i + 1), 11, VIOLET_L, bold=True, font=HEAD)
    _, tf = textbox(s, 1.30, y + 0.13, 2.2, 0.3)
    p = para(tf, first=True)
    run(p, h, 13, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, 3.55, y + 0.15, 4.6, 0.3)
    p = para(tf, first=True, line=1.2)
    run(p, b, 11.5, MUTED)
    if i < 4:
        hline(s, 0.85, y + 0.62, 7.3, RGBColor(0x1F, 0x24, 0x2C))
    y += 0.66

rect(s, 8.35, 2.30, 4.13, 1.30, SURFACE, BORDER)
_, tf = textbox(s, 8.60, 2.48, 3.6, 0.3)
p = para(tf, first=True)
run(p, "WHY WATERSHED", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 8.60, 2.76, 3.6, 0.7)
p = para(tf, first=True, line=1.28)
run(p, "Two touching nuclei look like one blob. Seeds say there are two centres.", 11.5, MUTED)

rect(s, 8.35, 3.75, 4.13, 1.30, SURFACE, BORDER)
_, tf = textbox(s, 8.60, 3.93, 3.6, 0.3)
p = para(tf, first=True)
run(p, "PADDING IS EXCLUDED", 9.5, AMBER, bold=True, spc=150)
_, tf = textbox(s, 8.60, 4.21, 3.6, 0.7)
p = para(tf, first=True, line=1.28)
run(p, "Edge tiles are padded white. Padding is masked out so it cannot look like tissue.", 11.5, MUTED)

rect(s, 8.35, 5.20, 4.13, 1.28, SURFACE, BORDER)
_, tf = textbox(s, 8.60, 5.38, 3.6, 0.3)
p = para(tf, first=True)
run(p, "MEASURED", 9.5, GREEN, bold=True, spc=150)
_, tf = textbox(s, 8.60, 5.66, 3.6, 0.7)
p = para(tf, first=True, line=1.27)
run(p, "1024² → 25 tiles   ·   2048² → 121   ·   4096² → 441", 11, TEXT)
footer(s, 11)
notes(s, "Zubair. 25 for 1024² supersedes the older 16-tile figure in the original thesis. "
         "If asked, say the current tiler uses stride 192 and snaps the last tile to the edge.")

# ================================================================ 12 DESCRIPTOR
s = slide()
header(s, "Inference", "One nucleus becomes 132 numbers",
       "Interior, surroundings, tile context and shape — concatenated and validated.")
segs = [("32", "interior", 0.242, VIOLET), ("32", "ring", 0.242, ROSE),
        ("64", "global context", 0.485, BLUE), ("4", "shape", 0.031, AMBER)]
x = 0.85
bw_total = 11.63
for val, label, frac, col in segs:
    wseg = bw_total * frac
    rect(s, x, 2.52, wseg - 0.04, 0.62, col, None, radius=0.10)
    _, tf = textbox(s, x, 2.68, wseg - 0.04, 0.3, align=PP_ALIGN.CENTER)
    p = para(tf, first=True, align=PP_ALIGN.CENTER)
    run(p, val, 12.5, RGBColor(0x0B, 0x0D, 0x11), bold=True, font=HEAD)
    x += wseg

x = 0.85
for val, label, frac, col in segs:
    wseg = bw_total * frac
    _, tf = textbox(s, x, 3.22, max(wseg, 0.9), 0.3)
    p = para(tf, first=True)
    run(p, label, 10, DIM, spc=30)
    x += wseg

rows = [
    ("Interior", "Mean feature map over the nucleus mask", "32"),
    ("Ring", "Mean over a 3-px dilation minus the mask — the surroundings", "32"),
    ("Global", "The patch's context vector", "64"),
    ("Shape", "Area, bbox height, bbox width, box occupancy", "4"),
]
y = 3.72
for name, desc, n in rows:
    _, tf = textbox(s, 0.85, y + 0.10, 1.5, 0.3)
    p = para(tf, first=True)
    run(p, name, 12, TEXT, bold=True)
    _, tf = textbox(s, 2.40, y + 0.10, 7.6, 0.3)
    p = para(tf, first=True, line=1.2)
    run(p, desc, 11.5, MUTED)
    _, tf = textbox(s, 10.20, y + 0.09, 0.8, 0.3, align=PP_ALIGN.RIGHT)
    p = para(tf, first=True, align=PP_ALIGN.RIGHT)
    run(p, n, 11.5, VIOLET_L, bold=True, font=HEAD)
    hline(s, 0.85, y + 0.52, 11.2, RGBColor(0x1F, 0x24, 0x2C))
    y += 0.56

rect(s, 0.85, 6.02, 11.63, 0.66, SURFACE2, BORDER_HI, radius=0.12)
_, tf = textbox(s, 1.12, 6.17, 11.1, 0.36)
p = para(tf, first=True, line=1.1)
run(p, "Object classifier (0.7)  fused with  pixel evidence (0.3)  →  five calibrated probabilities",
    12.5, TEXT)
footer(s, 12)
notes(s, "Zubair. The ring is the interesting part: it lets the classifier see the nucleus's "
         "neighbourhood, which is why it's called contextual rather than morphometric.")

# ================================================================ 13 CALIBRATION
s = slide()
header(s, "Calibration", "Same confidence, different verdict",
       "Temperature scaling first, then a per-class acceptance bar.")
rows = [
    ("0.90 neoplastic", "NEOPLASTIC", "0.961", "ACCEPTED", GREEN),
    ("0.70 neoplastic", "NEOPLASTIC", "0.862", "UNCERTAIN", AMBER),
    ("0.93 inflammatory", "INFLAMMATORY", "0.923", "ACCEPTED", GREEN),
    ("flat distribution", "NEOPLASTIC", "0.463", "UNCERTAIN", AMBER),
]
_, tf = textbox(s, 0.85, 2.28, 3.0, 0.28)
p = para(tf, first=True)
run(p, "INPUT", 9, DIM, bold=True, spc=140)
_, tf = textbox(s, 3.35, 2.28, 2.4, 0.28)
p = para(tf, first=True)
run(p, "PREDICTED", 9, DIM, bold=True, spc=140)
_, tf = textbox(s, 5.75, 2.28, 1.5, 0.28, align=PP_ALIGN.RIGHT)
p = para(tf, first=True, align=PP_ALIGN.RIGHT)
run(p, "CONF.", 9, DIM, bold=True, spc=140)
_, tf = textbox(s, 7.55, 2.28, 2.0, 0.28)
p = para(tf, first=True)
run(p, "VERDICT", 9, DIM, bold=True, spc=140)

y = 2.60
for inp, cls, conf, verdict, vcol in rows:
    hline(s, 0.85, y, 8.62, RGBColor(0x1F, 0x24, 0x2C))
    _, tf = textbox(s, 0.85, y + 0.16, 2.4, 0.3)
    p = para(tf, first=True)
    run(p, inp, 11.5, MUTED)
    _, tf = textbox(s, 3.35, y + 0.15, 2.3, 0.3)
    p = para(tf, first=True)
    run(p, cls, 11, TEXT, bold=True)
    _, tf = textbox(s, 5.75, y + 0.14, 1.5, 0.3, align=PP_ALIGN.RIGHT)
    p = para(tf, first=True, align=PP_ALIGN.RIGHT)
    run(p, conf, 13, TEXT, bold=True, font=HEAD)
    rect(s, 7.55, y + 0.12, 1.62, 0.40, RGBColor(0x16, 0x21, 0x1C) if vcol == GREEN else RGBColor(0x24, 0x1F, 0x14),
         RGBColor(0x2C, 0x5C, 0x46) if vcol == GREEN else RGBColor(0x5C, 0x4A, 0x24), radius=0.30)
    _, tf = textbox(s, 7.55, y + 0.20, 1.62, 0.26, align=PP_ALIGN.CENTER)
    p = para(tf, first=True, align=PP_ALIGN.CENTER)
    run(p, verdict, 8.5, vcol, bold=True, spc=60)
    y += 0.60
hline(s, 0.85, y, 8.62, RGBColor(0x1F, 0x24, 0x2C))

_, tf = textbox(s, 9.75, 2.30, 2.73, 0.3)
p = para(tf, first=True)
run(p, "THRESHOLDS", 9, DIM, bold=True, spc=140)
_, tf = textbox(s, 9.75, 2.62, 2.73, 3.3)
for i, (a, b, col) in enumerate([
    ("Neoplastic", "0.95", ROSE),
    ("Other four", "0.55", VIOLET_L),
    ("Max entropy", "0.85", MUTED),
    ("Min margin", "0.05", MUTED),
]):
    p = para(tf, first=(i == 0), space_after=10, line=1.1)
    run(p, a + "  ", 11, MUTED)
    run(p, b, 14, col, bold=True, font=HEAD)

rect(s, 9.75, 5.62, 2.73, 0.74, SURFACE, BORDER)
_, tf = textbox(s, 9.97, 5.80, 2.3, 0.45)
p = para(tf, first=True, line=1.2)
run(p, "ECE  0.0364 → 0.0196", 12, GREEN, bold=True, font=HEAD)

_, tf = textbox(s, 0.85, 5.30, 8.5, 1.2)
p = para(tf, first=True, line=1.32)
run(p, "A false neoplastic label is the most damaging error, so its bar is 0.95. "
       "Only ~17% of neoplastic nuclei are accepted automatically; the rest stay "
       "uncertain for the pathologist.", 12.5, MUTED)
footer(s, 13)
notes(s, "Zubair. Read rows two and three aloud together — 0.923 inflammatory accepted, "
         "0.862 neoplastic rejected. That single comparison explains the whole policy.")

# ================================================================ 14 DUPLICATES
s = slide()
header(s, "Reconciliation", "Do not count a nucleus twice",
       "Tiles overlap by 64 pixels, so cells on a seam are predicted twice.")
bullets(s, [
    ("Duplicate test.", "Different tiles, intersecting boxes, and either IoU ≥ 0.20 or both on a border within 3 px."),
    ("Union-find.", "Group candidates, then merge each group area-weighted."),
    ("Deterministic IDs.", "Cell identity derives from its source tiles, so re-analysis is idempotent."),
    ("Known cost.", "Candidate search is pairwise — quadratic in local object count."),
], y=2.44, w=6.6, size=15.5, gap=16)

# seam diagram
rect(s, 7.55, 2.42, 4.95, 2.30, SURFACE, BORDER)
_, tf = textbox(s, 7.75, 2.58, 4.5, 0.28)
p = para(tf, first=True)
run(p, "SEAM MERGE", 9, DIM, bold=True, spc=140)
t1 = rect(s, 7.85, 3.02, 1.95, 1.42, RGBColor(0x24, 0x20, 0x30), VIOLET, radius=0.06)
t2 = rect(s, 9.15, 3.02, 1.95, 1.42, RGBColor(0x24, 0x1C, 0x24), ROSE, radius=0.06)
circ = s.shapes.add_shape(MSO_SHAPE.OVAL, Inches(9.35), Inches(3.50), Inches(0.34), Inches(0.34))
circ.fill.solid(); circ.fill.fore_color.rgb = VIOLET_L
circ.line.color.rgb = RGBColor(0x0B, 0x0D, 0x11); circ.line.width = Pt(1.5)
circ.shadow.inherit = False
_, tf = textbox(s, 7.85, 4.50, 3.3, 0.28)
p = para(tf, first=True)
run(p, "two predictions  →  one cell", 10.5, MUTED)

rect(s, 7.55, 4.92, 4.95, 1.38, RGBColor(0x24, 0x1F, 0x14), RGBColor(0x5C, 0x4A, 0x24), radius=0.10)
_, tf = textbox(s, 7.78, 5.08, 4.5, 0.28)
p = para(tf, first=True)
run(p, "SCALING LIMIT", 9, AMBER, bold=True, spc=140)
_, tf = textbox(s, 7.78, 5.36, 4.5, 0.9)
p = para(tf, first=True, line=1.28)
run(p, "Union-find merges efficiently, but finding candidates is a nested loop. "
       "Spatial indexing is the fix.", 11, MUTED)
footer(s, 14)
notes(s, "Zubair. Volunteer the quadratic limit — being the one who raises it is worth more "
         "than being caught by it.")

# ================================================================ 15 TME STATES
s = slide()
header(s, "Interpretation", "Six states, never coerced",
       "Measurements are versioned separately from the policy that interprets them.")
states = [
    ("HOT", "close immune infiltrate", ROSE),
    ("EXCLUDED", "intermediate band", RGBColor(0xC9, 0xA9, 0xE0)),
    ("COLD", "immune excluded", BLUE),
    ("INDETERMINATE", "insufficient evidence", AMBER),
    ("NOT_ASSESSABLE", "QC or scale failed", AMBER),
    ("NOT_APPLICABLE", "no confirmed tumour", DIM),
]
x, y = 0.85, 2.34
for i, (name, why, col) in enumerate(states):
    col_i, row_i = i % 3, i // 3
    bx = x + col_i * 3.92
    by = y + row_i * 1.02
    rect(s, bx, by, 3.62, 0.86, SURFACE, BORDER)
    dot = s.shapes.add_shape(MSO_SHAPE.OVAL, Inches(bx + 0.24), Inches(by + 0.35), Inches(0.16), Inches(0.16))
    dot.fill.solid(); dot.fill.fore_color.rgb = col
    dot.line.fill.background(); dot.shadow.inherit = False
    _, tf = textbox(s, bx + 0.52, by + 0.16, 2.9, 0.3)
    p = para(tf, first=True)
    run(p, name, 11.5, TEXT, bold=True, font=HEAD, spc=40)
    _, tf = textbox(s, bx + 0.52, by + 0.46, 2.9, 0.3)
    p = para(tf, first=True)
    run(p, why, 10, DIM)

_, tf = textbox(s, 0.85, 4.50, 5.75, 0.3)
p = para(tf, first=True)
run(p, "THE RULE, IN ORDER", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 0.85, 4.80, 5.75, 1.9)
for i, t in enumerate(["QC failed or scale untrusted → not assessable",
                       "No confirmed tumour → not applicable",
                       "Fewer than 3 accepted cells → indeterminate",
                       "Otherwise distance decides hot / excluded / cold"]):
    p = para(tf, first=(i == 0), space_after=7, line=1.2)
    run(p, f"{i+1}.  ", 10.5, VIOLET_L, bold=True)
    run(p, t, 11.5, MUTED)

rect(s, 7.05, 4.50, 5.43, 2.02, SURFACE, BORDER)
_, tf = textbox(s, 7.28, 4.68, 5.0, 0.3)
p = para(tf, first=True)
run(p, "DISTANCE BANDS", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 7.28, 4.96, 5.0, 1.4)
p = para(tf, first=True, space_after=6, line=1.15)
run(p, "d < 20 µm", 12, ROSE, bold=True); run(p, "   HOT", 11.5, MUTED)
p = para(tf, space_after=6, line=1.15)
run(p, "20 – 60 µm", 12, RGBColor(0xC9, 0xA9, 0xE0), bold=True); run(p, "   EXCLUDED", 11.5, MUTED)
p = para(tf, space_after=6, line=1.15)
run(p, "d > 60 µm", 12, BLUE, bold=True); run(p, "   COLD", 11.5, MUTED)
p = para(tf, line=1.15)
run(p, "Score is a policy output, not a probability.", 10, DIM, italic=True)
footer(s, 15)
notes(s, "Zubair. Say the last line before anyone asks: the score is discontinuous and unbounded, "
         "so it must never be presented as risk.")

# ================================================================ 16 HUMAN LOOP
s = slide()
header(s, "Workflow", "Tumour context is a human judgement",
       "And because it is a judgement, revising it must be cheap.")
flow = [
    ("Cells persist", "Thousands of nuclei saved\nwith probabilities", VIOLET),
    ("Clinician decides", "Present · Absent ·\nDraw a region", ROSE),
    ("Geometry only", "Distances and densities\nrecomputed", BLUE),
    ("State updated", "Policy re-evaluated\nwith reasons", GREEN),
]
x = 0.85
for i, (h, b, col) in enumerate(flow):
    rect(s, x, 2.42, 2.62, 1.55, SURFACE, BORDER)
    acc = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(2.42), Inches(2.62), Inches(0.045))
    acc.fill.solid(); acc.fill.fore_color.rgb = col
    acc.line.fill.background(); acc.shadow.inherit = False
    _, tf = textbox(s, x + 0.24, 2.66, 2.2, 0.3)
    p = para(tf, first=True)
    run(p, h, 12.5, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x + 0.24, 3.00, 2.16, 0.8)
    p = para(tf, first=True, line=1.24)
    run(p, b, 10.5, MUTED)
    if i < 3:
        _, tf = textbox(s, x + 2.64, 3.10, 0.24, 0.3)
        p = para(tf, first=True, align=PP_ALIGN.CENTER)
        run(p, "▸", 12, VIOLET)
    x += 2.94

rect(s, 0.85, 4.32, 5.62, 1.82, SURFACE, BORDER)
_, tf = textbox(s, 1.10, 4.52, 5.1, 0.3)
p = para(tf, first=True)
run(p, "NO SECOND INFERENCE", 9.5, GREEN, bold=True, spc=150)
_, tf = textbox(s, 1.10, 4.82, 5.1, 1.4)
p = para(tf, first=True, space_after=8, line=1.3)
run(p, "The model never runs twice on the same image.", 12.5, TEXT, bold=True)
p = para(tf, line=1.3)
run(p, "Revision takes seconds. The expensive part is done once and stored.", 11.5, MUTED)

rect(s, 6.85, 4.32, 5.63, 1.82, SURFACE, BORDER)
_, tf = textbox(s, 7.10, 4.52, 5.1, 0.3)
p = para(tf, first=True)
run(p, "DEFAULT IS UNCONFIRMED", 9.5, AMBER, bold=True, spc=150)
_, tf = textbox(s, 7.10, 4.82, 5.1, 1.4)
p = para(tf, first=True, space_after=8, line=1.3)
run(p, "A finished analysis does not imply a confirmed tumour.", 12.5, TEXT, bold=True)
p = para(tf, line=1.3)
run(p, "Without confirmation the state is INDETERMINATE, not a positive result.", 11.5, MUTED)
footer(s, 16)
notes(s, "Talha. This is the architectural highlight of the project. Say it plainly: "
         "'Tumour context is a human judgement, so revising it re-runs geometry, not the model.'")

# ================================================================ 17 PRODUCT
s = slide()
header(s, "Product", "What the pathologist actually uses",
       "Flutter on Android and Linux desktop — one codebase, two targets.")

tabs = [("Overview", "readiness"), ("Nuclei", "inspect"),
        ("Tumour", "confirm"), ("TME", "interpret"), ("Report", "export")]
x = 0.85
for name, sub in tabs:
    rect(s, x, 2.22, 2.16, 0.95, SURFACE, BORDER, radius=0.12)
    _, tf = textbox(s, x, 2.38, 2.16, 0.28, align=PP_ALIGN.CENTER)
    p = para(tf, first=True, align=PP_ALIGN.CENTER)
    run(p, name, 11, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x, 2.66, 2.16, 0.28, align=PP_ALIGN.CENTER)
    p = para(tf, first=True, align=PP_ALIGN.CENTER)
    run(p, sub, 9, DIM, spc=40)
    x += 2.36

bullets(s, [
    ("Upload.", "Pick the image, enter MPP, choose the analysis mode."),
    ("Live progress.", "Real stage names from the worker, not a timer."),
    ("Nuclei review.", "Zoomable overlay, class and acceptance filters, cell inspector."),
    ("Tumour context.", "Present, absent, or draw a boundary as a polygon."),
    ("Report.", "Deterministic PDF with provenance and limitations."),
], x=0.85, y=3.48, w=7.0, size=15, gap=14, h=3.20)

rect(s, 8.20, 3.48, 4.28, 2.95, SURFACE, BORDER)
_, tf = textbox(s, 8.45, 3.68, 3.8, 0.3)
p = para(tf, first=True)
run(p, "ROLE-AWARE", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 8.45, 3.98, 3.8, 2.2)
for i, (r, d) in enumerate([
    ("Clinician", "patients, sessions, analysis, reports"),
    ("Administrator", "platform volume and distribution"),
    ("Patient", "only their own linked record"),
]):
    p = para(tf, first=(i == 0), space_after=11, line=1.2)
    run(p, r + "  ", 11.5, TEXT, bold=True)
    run(p, "— " + d, 10.5, MUTED)
p = para(tf, space_before=6, line=1.22)
run(p, "Presentation only — authorisation is enforced by the API.", 9.5, DIM, italic=True)
footer(s, 17)
notes(s, "Talha. If a live demo is risky, this slide carries it. Mention the overlay zoom and "
         "the polygon because those are the two most visually convincing features.")

# ================================================================ 18 SECURITY
s = slide()
header(s, "Trust", "Where the security boundary actually sits",
       "The client holds only the public key and the user's token.")
ctrl = [
    ("Token", "Bearer JWT on every request"),
    ("Role", "Dependency guard per route"),
    ("Ownership", "Patient ownership checked before any read"),
    ("Files", "Overlay and report paths confined to the storage root"),
    ("Integrity", "SHA-256 on source and model bundle"),
]
y = 2.36
for name, detail in ctrl:
    rect(s, 0.85, y, 6.9, 0.66, SURFACE, BORDER, radius=0.12)
    _, tf = textbox(s, 1.10, y + 0.19, 1.3, 0.3)
    p = para(tf, first=True)
    run(p, name, 11, VIOLET_L, bold=True, spc=60)
    _, tf = textbox(s, 2.45, y + 0.18, 5.1, 0.3)
    p = para(tf, first=True)
    run(p, detail, 11.5, MUTED)
    y += 0.74

_, tf = textbox(s, 8.15, 2.32, 4.33, 0.3)
p = para(tf, first=True)
run(p, "DATA MODEL", 9.5, VIOLET_L, bold=True, spc=150)
_, tf = textbox(s, 8.15, 2.62, 4.33, 1.0)
p = para(tf, first=True, line=1.25)
run(p, "11 tables", 22, TEXT, bold=True, font=HEAD)
p = para(tf, line=1.25)
run(p, "3 core  +  8 additive V2 tables", 11.5, MUTED)

rect(s, 8.15, 4.02, 4.33, 2.02, RGBColor(0x24, 0x1F, 0x14), RGBColor(0x5C, 0x4A, 0x24), radius=0.10)
_, tf = textbox(s, 8.38, 4.20, 3.9, 0.28)
p = para(tf, first=True)
run(p, "STATED HONESTLY", 9, AMBER, bold=True, spc=140)
_, tf = textbox(s, 8.38, 4.48, 3.9, 1.7)
p = para(tf, first=True, line=1.3)
run(p, "The API uses the service-role client, which bypasses row-level security. "
       "Route-level ownership checks are therefore the real control.", 11, MUTED)
footer(s, 18)
notes(s, "Talha. Volunteering the service-role caveat is a strength, not a weakness. "
         "It shows you understand your own trust boundary. Keep it to one breath.")

# ================================================================ 19 RESULTS
s = slide()
header(s, "Evidence", "Held-out results and verification")
stat(s, 0.85, 2.34, 2.78, 1.55, "0.650", "panoptic quality (bPQ)", ROSE, 34, 10)
stat(s, 3.80, 2.34, 2.78, 1.55, "0.503", "mean panoptic quality", ROSE, 34, 10)
stat(s, 6.75, 2.34, 2.78, 1.55, "0.791", "detection F1", VIOLET_L, 34, 10)
stat(s, 9.70, 2.34, 2.78, 1.55, "0.835", "Dice", VIOLET_L, 34, 10)

stat(s, 0.85, 4.02, 2.78, 1.55, "0.0196", "calibration ECE", GREEN, 30, 10)
stat(s, 3.80, 4.02, 2.78, 1.55, "0.904", "accuracy among accepted", GREEN, 30, 10)
stat(s, 6.75, 4.02, 2.78, 1.55, "35", "backend tests passing", BLUE, 34, 10)
stat(s, 9.70, 4.02, 2.78, 1.55, "60", "frontend tests", BLUE, 34, 10)

_, tf = textbox(s, 0.85, 5.75, 11.6, 0.9)
p = para(tf, first=True, line=1.3)
run(p, "Evaluated on 2,722 held-out PanNuke Fold 3 patches. ", 11.5, MUTED)
run(p, "bPQ 0.650 · mPQ 0.503 · detection F1 0.791 · Dice 0.835 · AJI+ 0.695. ",
    11.5, TEXT)
run(p, "Weakest class is Dead (F1 0.359) — reported, not hidden.", 11.5, MUTED)
footer(s, 19)
notes(s, "Zubair. Lead with the honest framing: 'these are release records, not an independent "
         "clinical evaluation.' Then the Dead class admission.")

# ================================================================ 20 LIMITS
s = slide()
header(s, "Limits", "What this project does not claim",
       "Stated up front, because an examiner will find them anyway.")
lims = [
    ("Polygon membership", "Region recorded, cells not yet filtered by region"),
    ("Stitching cost", "Pairwise candidate search is quadratic"),
    ("Whole-slide support", "No pyramidal reader; rectangular images only"),
    ("Tumour gate", "No breast-specific model; human confirmation required"),
    ("External validation", "Calibration validated internally only"),
    ("Clinical status", "Research decision support, not a medical device"),
]
x, y = 0.85, 2.30
for i, (h, b) in enumerate(lims):
    col_i, row_i = i % 2, i // 2
    bx = x + col_i * 5.90
    by = y + row_i * 1.24
    rect(s, bx, by, 5.55, 1.06, SURFACE, BORDER)
    _, tf = textbox(s, bx + 0.26, by + 0.18, 5.0, 0.3)
    p = para(tf, first=True)
    run(p, h, 12.5, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, bx + 0.26, by + 0.50, 5.0, 0.5)
    p = para(tf, first=True, line=1.22)
    run(p, b, 10.5, MUTED)

rect(s, 0.85, 6.08, 11.63, 0.62, SURFACE2, BORDER_HI, radius=0.12)
_, tf = textbox(s, 1.12, 6.22, 11.1, 0.36)
p = para(tf, first=True, line=1.1)
run(p, "Each limit maps to a named item in the roadmap, not to an unstated assumption.", 12, TEXT)
footer(s, 20)
notes(s, "Either presenter. Do not read all six — name three and say the closing line. "
         "This slide buys credibility for everything before it.")

# ================================================================ 21 CONCLUSION
s = slide()
bar = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.85), Inches(1.28), Inches(0.055), Inches(1.55))
bar.line.fill.background(); bar.shadow.inherit = False
try:
    bar.fill.gradient(); bar.fill.gradient_angle = 90
    st = bar.fill.gradient_stops
    st[0].color.rgb = VIOLET; st[0].position = 0.0
    st[1].color.rgb = ROSE; st[1].position = 1.0
except Exception:
    bar.fill.solid(); bar.fill.fore_color.rgb = VIOLET

_, tf = textbox(s, 1.25, 1.22, 10.9, 0.3)
p = para(tf, first=True)
run(p, "CONCLUSION", 11, VIOLET_L, bold=True, spc=190)
_, tf = textbox(s, 1.25, 1.56, 10.4, 1.3)
p = para(tf, first=True, line=1.14)
run(p, "The value is in the refusals.", 34, TEXT, bold=True, font=HEAD)

_, tf = textbox(s, 1.25, 2.86, 10.4, 0.9)
p = para(tf, first=True, line=1.3)
run(p, "Refuse an unsupported stain.  Refuse physical units without a trusted scale.  "
       "Refuse to call an uncertain nucleus certain.", 16, MUTED)

hline(s, 1.25, 4.12, 10.6, BORDER_HI)

cols = [
    ("Searchable", "Every state carries a reason code"),
    ("Reviewable", "Uncertainty stays visible to the pathologist"),
    ("Auditable", "Model, config and source identity recorded"),
]
x = 1.25
for head, body in cols:
    _, tf = textbox(s, x, 4.42, 3.35, 0.35)
    p = para(tf, first=True)
    run(p, head, 14, TEXT, bold=True, font=HEAD)
    _, tf = textbox(s, x, 4.80, 3.35, 0.8)
    p = para(tf, first=True, line=1.25)
    run(p, body, 11.5, MUTED)
    x += 3.55

_, tf = textbox(s, 1.25, 6.10, 10.4, 0.4)
p = para(tf, first=True)
run(p, "Thank you  ·  Questions welcome", 18, VIOLET_L, bold=True, font=HEAD, spc=40)
footer(s, 21)
notes(s, "Both presenters forward. Close on the refusals line, then stop talking. "
         "Whoever owns the question topic answers first.")

prs.save("docs/TME-Insight_Defence.pptx")
print("saved docs/TME-Insight_Defence.pptx with", len(prs.slides.__iter__.__self__._sldIdLst), "slides")
