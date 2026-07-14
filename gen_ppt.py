from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

prs = Presentation()
prs.slide_width = Inches(13.33)
prs.slide_height = Inches(7.5)

TEAL = RGBColor(0x00, 0x80, 0x80)
DARK_TEAL = RGBColor(0x00, 0x5A, 0x5A)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
LIGHT_TEAL = RGBColor(0xE0, 0xF2, 0xF1)
GRAY = RGBColor(0x66, 0x66, 0x66)
DARK = RGBColor(0x21, 0x21, 0x21)
ACCENT_GREEN = RGBColor(0x2E, 0x7D, 0x32)
ACCENT_RED = RGBColor(0xC6, 0x28, 0x28)
ACCENT_ORANGE = RGBColor(0xE6, 0x51, 0x00)

def add_bg(slide, color=TEAL):
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color

def add_shape_bg(slide, color=LIGHT_TEAL):
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color

def rect(slide, left, top, width, height, color):
    shape = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, left, top, width, height)
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape

def textbox(slide, left, top, width, height, text, size=18, bold=False, color=DARK, align=PP_ALIGN.LEFT, font_name='Calibri'):
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = text
    p.font.size = Pt(size)
    p.font.bold = bold
    p.font.color.rgb = color
    p.font.name = font_name
    p.alignment = align
    return txBox

def multi_text(slide, left, top, width, height, items, size=16, color=DARK, spacing=Pt(6)):
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    for i, item in enumerate(items):
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()
        p.text = item
        p.font.size = Pt(size)
        p.font.color.rgb = color
        p.font.name = 'Calibri'
        p.space_after = spacing
    return txBox

# ============================================================
# SLIDE 1 — COVER
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, TEAL)

rect(slide, Inches(0), Inches(2.2), Inches(13.33), Inches(0.06), WHITE)
rect(slide, Inches(0), Inches(4.8), Inches(13.33), Inches(0.06), WHITE)

textbox(slide, Inches(1), Inches(2.5), Inches(11.33), Inches(1.2),
        'SiWarga', size=60, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

textbox(slide, Inches(1), Inches(3.5), Inches(11.33), Inches(0.8),
        'Aplikasi Manajemen RT/RW Digital\nBerbasis Flutter & SQLite', size=24, color=WHITE, align=PP_ALIGN.CENTER)

textbox(slide, Inches(1), Inches(5.2), Inches(11.33), Inches(0.6),
        'Tugas Project Aplikasi Mobile', size=18, color=LIGHT_TEAL, align=PP_ALIGN.CENTER)

textbox(slide, Inches(1), Inches(6.2), Inches(11.33), Inches(0.5),
        '2026', size=16, color=WHITE, align=PP_ALIGN.CENTER)

# ============================================================
# SLIDE 2 — LATAR BELAKANG
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_shape_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Latar Belakang', size=36, bold=True, color=WHITE)

items = [
    'Administrasi di tingkat RT/RW masih dilakukan secara manual —\n  buku catatan, grup WhatsApp, dan pengumuman ditempel di papan.',
    'Warga kesulitan mengakses informasi penting seperti:\n  • Tagihan iuran & riwayat pembayaran',
    '  • Pengumuman resmi dari pengurus RT/RW',
    '  • Status pengaduan & pengajuan surat',
    '  · Jadwal kegiatan & agenda lingkungan',
    'Belum ada sistem terpusat untuk manajemen data warga,',
    '  iuran, pengaduan, dan surat menyurat.',
]
multi_text(slide, Inches(0.8), Inches(1.6), Inches(11.5), Inches(5),
           items, size=18, color=DARK)

# Bottom accent
rect(slide, Inches(0), Inches(7.2), Inches(13.33), Inches(0.3), LIGHT_TEAL)

# ============================================================
# SLIDE 3 — FITUR UNGGULAN
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Fitur Unggulan', size=36, bold=True, color=WHITE)

features = [
    ('📊  Manajemen Iuran', 'Generate tagihan per bulan, toggle\nlunas/belum, batch edit, ringkasan\ntotal dengan animasi.'),
    ('📬  Pengaduan & Surat', 'Warga laporkan masalah & ajukan\n8 jenis surat. Admin proses dengan\nstatus + auto-generate PDF.'),
    ('📅  Agenda & Kalender', 'Jadwal kegiatan dengan tampilan\nTableCalendar + dot marker.\n3 agenda terdekat di homepage.'),
    ('👥  Komunitas', 'Forum diskusi per kelompok,\nbuat utas & komentar, ketua\ndipilih dari warga terverifikasi.'),
    ('👤  Manajemen User', '3 role (Warga/Admin/Superadmin),\nverifikasi KTP+KK 16 digit, status\npending/approved/rejected.'),
    ('🏠  Info RT/RW', 'Data RT, RW, ketua RT/RW, total\nwarga & KK, statistik per blok.\nFoto ketua ditampilkan.'),
]

for i, (title, desc) in enumerate(features):
    col = i % 3
    row = i // 3
    x = Inches(0.6 + col * 4.1)
    y = Inches(1.6 + row * 2.7)

    card = rect(slide, x, y, Inches(3.8), Inches(2.4), LIGHT_TEAL)
    card.shadow.inherit = False

    textbox(slide, x + Inches(0.3), y + Inches(0.2), Inches(3.2), Inches(0.5),
            title, size=18, bold=True, color=DARK_TEAL)
    textbox(slide, x + Inches(0.3), y + Inches(0.7), Inches(3.2), Inches(1.5),
            desc, size=14, color=DARK)

# ============================================================
# SLIDE 4 — ROLE SYSTEM
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Sistem Role Pengguna', size=36, bold=True, color=WHITE)

roles = [
    ('Warga', '• Lihat pengumuman & info RT (read-only)\n• Submit pengaduan\n• Tambah lapak & jualan\n• Lihat iuran sendiri\n• Edit profil sendiri\n• Join/leave komunitas, buat utas & komentar\n• Ajukan surat', ACCENT_GREEN),
    ('Admin (RT/RW)', '• Tambah pengumuman\n• Edit info RT\n• Kelola iuran (toggle/generate/batch/CRUD)\n• Approve/reject registrasi warga\n• Kelola pengaduan & surat\n• Atur agenda\n• Create/edit/delete komunitas', ACCENT_ORANGE),
    ('Superadmin', '• Semua hak Admin\n• Manajemen user (ganti role, hapus, add)\n• Bebas iuran\n• Edit info RW (foto + teks)', ACCENT_RED),
]

for i, (role, desc, color) in enumerate(roles):
    x = Inches(0.6 + i * 4.2)
    y = Inches(1.6)

    rect(slide, x, y, Inches(3.9), Inches(0.6), color)
    textbox(slide, x + Inches(0.2), y + Inches(0.05), Inches(3.5), Inches(0.5),
            role, size=22, bold=True, color=WHITE)

    card = rect(slide, x, y + Inches(0.6), Inches(3.9), Inches(4.5), LIGHT_TEAL)
    textbox(slide, x + Inches(0.25), y + Inches(0.8), Inches(3.4), Inches(4.0),
            desc, size=14, color=DARK)

# ============================================================
# SLIDE 5 — ARSITEKTUR
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Arsitektur Teknis', size=36, bold=True, color=WHITE)

# Stack boxes
stacks = [
    ('Frontend', 'Flutter + Dart\nMaterial Design 3\nTheme: Teal', Inches(0.6)),
    ('State Management', 'Provider\n(ChangeNotifier)\nMultiProvider', Inches(3.9)),
    ('Database', 'SQLite (sqflite)\nDatabaseHelper\n14 tables | v9', Inches(7.2)),
    ('Auth & Security', 'SHA-256 (crypto)\nSession table\n3 user roles', Inches(10.5)),
]

for label, desc, x in stacks:
    rect(slide, x, Inches(1.5), Inches(2.5), Inches(0.5), DARK_TEAL)
    textbox(slide, x, Inches(1.5), Inches(2.5), Inches(0.5),
            label, size=16, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

    card = rect(slide, x, Inches(2.0), Inches(2.5), Inches(1.8), LIGHT_TEAL)
    textbox(slide, x + Inches(0.2), Inches(2.1), Inches(2.1), Inches(1.6),
            desc, size=13, color=DARK)

# Data flow
rect(slide, Inches(0.6), Inches(4.3), Inches(12.1), Inches(0.06), TEAL)
textbox(slide, Inches(0.6), Inches(4.6), Inches(12.1), Inches(0.5),
        'Data Flow:  models/  →  providers/  →  screens/', size=18, bold=True, color=DARK_TEAL, align=PP_ALIGN.CENTER)

items = [
    '• Single-package Flutter app — zero server, zero API, semua data di SQLite lokal',
    '• Data dimuat di frame pertama via addPostFrameCallback → Future.wait (semua provider)',
    '• Singleton DatabaseHelper dengan Completer untuk akses konkuren',
    '• Migrasi database dari v1 hingga v9 dengan _onCreate / _onUpgrade',
    '• Navigasi pakai Navigator.push/pop — tidak ada routing package',
    '• PDF auto-generate via package pdf + printing untuk surat yang disetujui',
    '• image_picker untuk kamera/gallery — file path disimpan di DB (tanpa upload)',
]
multi_text(slide, Inches(0.8), Inches(5.2), Inches(11.5), Inches(2.0),
           items, size=15, color=DARK)

# ============================================================
# SLIDE 6 — DATABASE & MIGRASI
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Database & Migrasi', size=36, bold=True, color=WHITE)

textbox(slide, Inches(0.8), Inches(1.5), Inches(11.5), Inches(0.5),
        '14 Tabel — Tanpa API Server, Semua Data di Perangkat', size=20, bold=True, color=DARK_TEAL)

tables = [
    'users', 'complaints', 'announcements', 'lapaks',
    'lapak_items', 'iuran', 'rw_info', 'session',
    'communities', 'community_members', 'community_threads',
    'community_comments', 'agenda', 'letters'
]

for i, t in enumerate(tables):
    col = i % 4
    row = i // 4
    x = Inches(0.6 + col * 3.1)
    y = Inches(2.3 + row * 0.5)
    shape = rect(slide, x, y, Inches(2.8), Inches(0.4), TEAL if row % 2 == 0 else DARK_TEAL)
    textbox(slide, x + Inches(0.1), y + Inches(0.02), Inches(2.6), Inches(0.36),
            t, size=13, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

textbox(slide, Inches(0.8), Inches(5.5), Inches(11.5), Inches(0.5),
        'Riwayat Migrasi', size=20, bold=True, color=DARK_TEAL)

textbox(slide, Inches(0.8), Inches(6.0), Inches(11.5), Inches(1.0),
        'v1 → v2 → v3 → v4 → v5 (iuran recreate) → v6 (communities) → v7 (agenda + letters) → v8 (lapak_items) → v9 (rw_info photos + iuran.nama)',
        size=15, color=DARK)

# ============================================================
# SLIDE 7 — DEMO
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, TEAL)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), DARK_TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Demo Aplikasi', size=36, bold=True, color=WHITE)

textbox(slide, Inches(1), Inches(2.0), Inches(11.33), Inches(0.8),
        'SiWarga — Aplikasi Manajemen RT/RW Digital', size=32, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

textbox(slide, Inches(1), Inches(3.0), Inches(11.33), Inches(1.0),
        'Silakan install APK dan ikuti demo langsung\n\n'
        'Login Superadmin:  superadmin / admin123\n\n'
        'Fitur yang akan didemokan:\n'
        '  • Generate iuran + toggle pembayaran\n'
        '  • Tambah agenda & lihat kalender\n'
        '  • Verifikasi pendaftaran warga\n'
        '  • Tambah pengumuman\n'
        '  • Proses pengaduan & surat',
        size=18, color=LIGHT_TEAL, align=PP_ALIGN.CENTER)

# ============================================================
# SLIDE 8 — TANTANGAN & SOLUSI
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, WHITE)

rect(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.2), TEAL)
textbox(slide, Inches(0.8), Inches(0.2), Inches(11), Inches(0.8),
        'Tantangan & Solusi', size=36, bold=True, color=WHITE)

challenges = [
    ('Deprecated Flutter API', 'DropdownButtonFormField (value→initialValue),\nRadioListTile (toggleable), withOpacity→withValues(alpha:)'),
    ('Windows Build Error', 'Spasi di path project merusak Kotlin daemon.\nSolusi: workaround di android/gradle.properties'),
    ('Iuran Nominal Double', 'Regex \\d+ di _StatItem memisah angka format ribuan\n"5.000" → "5" + "000" → output "Rp 5000.5000".\nSolusi: pakai [\\d.]+ agar match satu grup.'),
    ('Calendar Marker', 'Marker builder tidak konsisten render dot.\nSolusi: event map pakai string key ("YYYY-MM-DD"),\nfallback ke defaultDayBuilder jika perlu.'),
]

for i, (title, desc) in enumerate(challenges):
    col = i % 2
    row = i // 2
    x = Inches(0.6 + col * 6.2)
    y = Inches(1.6 + row * 2.7)

    rect(slide, x, y, Inches(5.9), Inches(2.4), LIGHT_TEAL)
    rect(slide, x, y, Inches(0.08), Inches(2.4), ACCENT_ORANGE)
    textbox(slide, x + Inches(0.3), y + Inches(0.15), Inches(5.3), Inches(0.4),
            title, size=18, bold=True, color=DARK_TEAL)
    textbox(slide, x + Inches(0.3), y + Inches(0.6), Inches(5.3), Inches(1.6),
            desc, size=14, color=DARK)

# ============================================================
# SLIDE 9 — TERIMA KASIH
# ============================================================
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, TEAL)

rect(slide, Inches(0), Inches(2.8), Inches(13.33), Inches(0.06), WHITE)
rect(slide, Inches(0), Inches(4.6), Inches(13.33), Inches(0.06), WHITE)

textbox(slide, Inches(1), Inches(3.0), Inches(11.33), Inches(1.0),
        'Terima Kasih', size=54, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

textbox(slide, Inches(1), Inches(4.9), Inches(11.33), Inches(0.6),
        'Dibangun dengan Flutter & SQLite  ·  SiWarga v1.0', size=20, color=LIGHT_TEAL, align=PP_ALIGN.CENTER)

# ---- SAVE ----
prs.save('SiWarga_Presentasi.pptx')
print('OK: SiWarga_Presentasi.pptx')
