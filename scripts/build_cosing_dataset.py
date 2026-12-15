#!/usr/bin/env python3
"""
Build official SkinSight ingredient dataset from European Commission CosIng CSVs
and verified CIR / SCCS scientific evaluations.

Sources:
1. European Commission – CosIng (Inventory & Annexes II–VI)
   https://ec.europa.eu/growth/tools-databases/cosing/
2. Cosmetic Ingredient Review (CIR)
   https://www.cir-safety.org/
3. Scientific Committee on Consumer Safety (SCCS)
   https://health.ec.europa.eu/scientific-committees/scientific-committee-consumer-safety-sccs_en
"""

import csv
import json
import os
import re
from typing import Any, Dict, List, Optional

COSING_DIR = os.environ.get(
    "COSING_DIR",
    r"C:\Users\devia\.gemini\antigravity\brain\4a7eb130-9df9-4cef-93df-b58ab80c5977\scratch\cosing",
)
OUT_PATH = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "assets",
    "data",
    "ingredients_knowledge.json",
)

COSING_URL = "https://ec.europa.eu/growth/tools-databases/cosing/"
CIR_URL = "https://www.cir-safety.org/"
SCCS_URL = "https://health.ec.europa.eu/scientific-committees/scientific-committee-consumer-safety-sccs_en"

# Core skincare & cosmetic ingredients to always include from CosIng Inventory
CORE_INCI = {
    "AQUA", "NIACINAMIDE", "HYALURONIC ACID", "SODIUM HYALURONATE",
    "HYDROLYZED HYALURONIC ACID", "SODIUM ACETYLATED HYALURONATE",
    "CERAMIDE NP", "CERAMIDE AP", "CERAMIDE EOP", "PHYTOSPHINGOSINE", "CHOLESTEROL",
    "SALICYLIC ACID", "GLYCERIN", "PANTHENOL", "TOCOPHEROL", "TOCOPHERYL ACETATE",
    "ASCORBIC ACID", "ASCORBYL GLUCOSIDE", "3-O-ETHYL ASCORBIC ACID",
    "RETINOL", "GLYCOLIC ACID", "LACTIC ACID", "MANDELIC ACID", "GLUCONOLACTONE",
    "ALLANTOIN", "CENTELLA ASIATICA EXTRACT", "MADECASSOSIDE",
    "ZINC OXIDE", "TITANIUM DIOXIDE", "ETHYLHEXYL METHOXYCINNAMATE",
    "HOMOSALATE", "OCTOCRYLENE", "BUTYL METHOXYDIBENZOYLMETHANE",
    "PHENOXYETHANOL", "ALCOHOL DENAT.", "PARFUM",
    "SODIUM LAURYL SULFATE", "SODIUM LAURETH SULFATE",
    "METHYLPARABEN", "PROPYLPARABEN", "PARAFFINUM LIQUIDUM", "ISOPROPYL MYRISTATE",
    "SQUALANE", "DIMETHICONE", "CYCLOPENTASILOXANE",
    "BUTYLENE GLYCOL", "PROPYLENE GLYCOL", "DIPROPYLENE GLYCOL",
    "PENTYLENE GLYCOL", "1,2-HEXANEDIOL", "CAPRYLYL GLYCOL", "PROPANEDIOL",
    "SORBITOL", "UREA", "TREHALOSE", "BETAINE", "SODIUM PCA",
    "CETEARYL ALCOHOL", "CETYL ALCOHOL", "STEARYL ALCOHOL", "STEARIC ACID",
    "CAPRYLIC/CAPRIC TRIGLYCERIDE", "BUTYROSPERMUM PARKII BUTTER",
    "SIMMONDSIA CHINENSIS SEED OIL", "ALOE BARBADENSIS LEAF JUICE",
    "CAMELLIA SINENSIS LEAF EXTRACT", "AZELAIC ACID", "ALPHA-ARBUTIN",
    "ARBUTIN", "KOJIC ACID", "TRANEXAMIC ACID", "ADENOSINE", "CAFFEINE",
    "FERULIC ACID", "RESVERATROL", "BAKUCHIOL", "NIACIN",
    "XANTHAN GUM", "CARBOMER", "DISODIUM EDTA", "BHT", "BENZOYL PEROXIDE",
    "ETHYLHEXYLGLYCERIN", "CHLORPHENESIN", "POTASSIUM SORBATE", "SODIUM BENZOATE",
    "CITRIC ACID", "SODIUM HYDROXIDE", "POLYSORBATE 20", "POLYSORBATE 80",
    "PEG-100 STEARATE", "GLYCERYL STEARATE", "PEG-40 HYDROGENATED CASTOR OIL",
    "SILICA", "KAOLIN", "BENTONITE",
}

# Verified CIR & SCCS scientific enrichments (strictly grounded in published assessments)
VERIFIED_SCIENTIFIC: Dict[str, Dict[str, Any]] = {
    "NIACINAMIDE": {
        "displayName": "Niacinamide",
        "category": "Vitamin / Pendukung Barrier",
        "documentedBenefits": [
            "Berperan sebagai skin-conditioning agent untuk membantu menjaga kelembutan dan kehalusan kulit.",
            "Mendukung fungsi pelindung kulit (skin barrier) dan keseimbangan sebum berdasarkan literatur dermatologi & evaluasi CIR.",
        ],
        "skinCompatibility": "Umumnya ditoleransi dengan baik oleh berbagai jenis kulit (normal, berminyak, kering, kombinasi, maupun sensitif).",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Dievaluasi oleh Cosmetic Ingredient Review (CIR) Expert Panel sebagai aman digunakan dalam formulasi kosmetik pada praktik penggunaan saat ini; tidak menunjukkan iritasi atau sensitisasi kulit yang signifikan.",
        "potentialRisks": ["Kemerahan ringan pada konsentrasi tinggi (pada sebagian kulit sensitif)"],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Expert Panel Safety Assessment of Niacinamide and Niacin (Int J Toxicol, 2005; 24 Suppl 5:1-31)",
    },
    "HYALURONIC ACID": {
        "displayName": "Hyaluronic Acid",
        "category": "Humektan",
        "documentedBenefits": [
            "Berfungsi sebagai humektan dan agen pelembap (moisturising) yang membantu menarik dan mempertahankan kadar air pada lapisan epidermis kulit.",
            "Membantu menjaga elastisitas dan hidrasi permukaan kulit.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit, terutama kulit kering, dehidrasi, dan sensitif.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Dievaluasi oleh CIR Expert Panel (kelompok hyaluronates) untuk penggunaan dalam kosmetik sebagai skin-conditioning agent dan humektan.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Hyaluronates (Sodium Hyaluronate, Hyaluronic Acid)",
    },
    "SODIUM HYALURONATE": {
        "displayName": "Sodium Hyaluronate",
        "category": "Humektan",
        "documentedBenefits": [
            "Bentuk garam natrium dari asam hialuronat yang berfungsi sebagai humektan dan skin-conditioning agent.",
            "Membantu mengikat air dan menjaga hidrasi kulit.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit, termasuk kulit sensitif dan berjerawat.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Dievaluasi oleh CIR Expert Panel dalam kelompok hyaluronates sebagai aman digunakan sesuai praktik formulasi kosmetik.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Hyaluronates",
    },
    "CERAMIDE NP": {
        "displayName": "Ceramide NP",
        "category": "Pendukung Skin Barrier",
        "documentedBenefits": [
            "Berfungsi sebagai skin-conditioning agent yang membantu memelihara dan memperkuat struktur lipid pelindung kulit (skin barrier).",
            "Membantu mengurangi kehilangan air transepidermal (TEWL) pada kulit kering.",
        ],
        "skinCompatibility": "Sangat sesuai untuk kulit kering, sensitif, maupun kulit dengan skin barrier yang terganggu; umumnya cocok untuk semua jenis kulit.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan bahwa kelompok ceramides (termasuk Ceramide NP, AP, EOP) aman digunakan dalam kosmetik pada konsentrasi dan praktik penggunaan saat ini.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "Burnett CL et al., CIR Safety Assessment of Ceramides as Used in Cosmetics (Int J Toxicol, 2020; 39(3_suppl):5S-25S; PMID: 33203269)",
    },
    "CERAMIDE AP": {
        "displayName": "Ceramide AP",
        "category": "Pendukung Skin Barrier",
        "documentedBenefits": [
            "Berfungsi sebagai skin-conditioning agent untuk mendukung keutuhan skin barrier dan kelembapan kulit.",
        ],
        "skinCompatibility": "Cocok untuk kulit kering, sensitif, dan semua jenis kulit.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Dievaluasi aman oleh CIR Expert Panel dalam laporan Safety Assessment of Ceramides (2020).",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "Burnett CL et al., CIR Safety Assessment of Ceramides (Int J Toxicol, 2020; PMID: 33203269)",
    },
    "CERAMIDE EOP": {
        "displayName": "Ceramide EOP",
        "category": "Pendukung Skin Barrier",
        "documentedBenefits": [
            "Berfungsi sebagai skin-conditioning agent yang berperan dalam menjaga kohesi lapisan pelindung kulit (skin barrier).",
        ],
        "skinCompatibility": "Cocok untuk kulit kering, sensitif, dan semua jenis kulit.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Dievaluasi aman oleh CIR Expert Panel dalam laporan Safety Assessment of Ceramides (2020).",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "Burnett CL et al., CIR Safety Assessment of Ceramides (Int J Toxicol, 2020; PMID: 33203269)",
    },
    "SALICYLIC ACID": {
        "displayName": "Salicylic Acid",
        "category": "Eksfolian (BHA)",
        "documentedBenefits": [
            "Berfungsi sebagai keratolitik (eksfolian) dan skin-conditioning agent yang membantu mengangkat sel kulit mati serta membersihkan pori-pori.",
            "Juga memiliki fungsi sebagai pengawet (preservative) dan anti-ketombe sesuai daftar fungsi CosIng.",
        ],
        "skinCompatibility": "Sering digunakan untuk kulit berminyak dan kombinasi; perlu kehati-hatian pada kulit kering atau sensitif.",
        "skinTypes": ["oily", "combination"],
        "safetyInformation": "Dievaluasi oleh CIR (2003, diamendemen 2019) aman bila diformulasikan agar tidak mengiritasi/menyensitisasi. SCCS (SCCS/1644/22 & SCCS/1675/25) mengevaluasi batas aman konsentrasi serta paparan pada anak usia 3–10 tahun.",
        "potentialRisks": ["Berpotensi membuat kulit kering", "Iritasi atau over-eksfoliasi pada kulit sensitif"],
        "sourceOrg": "European Commission (CosIng), CIR & SCCS",
        "sourceUrl": SCCS_URL,
        "evidenceRef": "Regulation (EC) No 1223/2009 Annex III/98 & V/3; CIR Amended Safety Assessment (2019); SCCS/1644/22 & SCCS/1675/25",
    },
    "GLYCERIN": {
        "displayName": "Glycerin",
        "category": "Humektan",
        "documentedBenefits": [
            "Berfungsi sebagai humektan dan pelindung kulit (skin protecting) yang menarik air ke lapisan luar kulit.",
            "Membantu menjaga kelembapan dan kelembutan kulit.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit (oily, dry, combination, sensitive, normal).",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Glycerin aman digunakan dalam kosmetik pada praktik penggunaan saat ini; toksisitas rendah dan bukan iritan/sensitizer kulit yang signifikan.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Glycerin as Used in Cosmetics",
    },
    "PANTHENOL": {
        "displayName": "Panthenol",
        "category": "Humektan / Soothing",
        "documentedBenefits": [
            "Berfungsi sebagai humektan dan skin-conditioning agent (provitamin B5) yang membantu mempertahankan kelembapan dan menenangkan kulit.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit, termasuk kulit sensitif dan kering.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Panthenol dan turunannya aman digunakan dalam kosmetik (dengan catatan menghindari pembentukan senyawa N-nitroso pada formulasi).",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Panthenol, Pantothenic Acid, and Derivatives",
    },
    "TOCOPHEROL": {
        "displayName": "Tocopherol",
        "category": "Antioksidan",
        "documentedBenefits": [
            "Berfungsi sebagai antioksidan (Vitamin E) dan skin-conditioning agent yang membantu melindungi formulasi dan permukaan kulit dari stres oksidatif.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Tocopherol aman digunakan dalam kosmetik pada konsentrasi saat ini; non-iritasi dan non-sensitisasi.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Tocopherols and Tocotrienols",
    },
    "ASCORBIC ACID": {
        "displayName": "Ascorbic Acid",
        "category": "Antioksidan",
        "documentedBenefits": [
            "Berfungsi sebagai antioksidan (Vitamin C) dan skin-conditioning agent dalam formulasi kosmetik.",
        ],
        "skinCompatibility": "Dapat digunakan pada berbagai jenis kulit; pH rendah pada L-Ascorbic Acid murni dapat terasa perih pada sebagian kulit sensitif.",
        "skinTypes": ["oily", "dry", "combination", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan L-Ascorbic Acid dan garam askorbat aman digunakan dalam produk kosmetik pada praktik penggunaan saat ini.",
        "potentialRisks": ["Sensasi perih ringan pada kulit sensitif jika formulasi ber-pH rendah"],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of L-Ascorbic Acid and Ascorbates",
    },
    "RETINOL": {
        "displayName": "Retinol",
        "category": "Bahan Aktif (Vitamin A)",
        "documentedBenefits": [
            "Berfungsi sebagai skin-conditioning agent (turunan Vitamin A) dalam perawatan kulit.",
        ],
        "skinCompatibility": "Memerlukan adaptasi bertahap; kurang ideal untuk kulit sangat sensitif atau sedang iritasi.",
        "skinTypes": ["oily", "combination", "normal"],
        "safetyInformation": "SCCS (SCCS/1576/16 & SCCS/1639/21) menetapkan batas aman Vitamin A dalam kosmetik: maks. 0.05% Retinol Equivalent (RE) pada body lotion dan 0.3% RE pada produk wajah/tangan (leave-on & rinse-off) karena pertimbangan total paparan Vitamin A.",
        "potentialRisks": ["Berpotensi mengiritasi atau membuat kulit kering", "Perlu perhatian terkait batas konsentrasi Vitamin A (SCCS/1639/21)"],
        "sourceOrg": "European Commission (CosIng) & Scientific Committee on Consumer Safety (SCCS)",
        "sourceUrl": SCCS_URL,
        "evidenceRef": "SCCS/1576/16; SCCS/1639/21 (Revision of Vitamin A Opinion); Regulation (EU) 2024/996",
    },
    "GLYCOLIC ACID": {
        "displayName": "Glycolic Acid",
        "category": "Eksfolian (AHA)",
        "documentedBenefits": [
            "Berfungsi sebagai eksfolian / keratolitik (Alpha Hydroxy Acid) dan pengatur pH (buffering) untuk membantu mengangkat sel kulit mati.",
        ],
        "skinCompatibility": "Cocok untuk kulit normal, kombinasi, atau berminyak; perlu kehati-hatian pada kulit sensitif dan wajib penggunaan tabir surya.",
        "skinTypes": ["oily", "combination", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Glycolic Acid aman untuk produk konsumen pada konsentrasi <=10% dengan pH >=3.5 bila diformulasikan agar tidak meningkatkan sensitivitas matahari atau disertai anjuran tabir surya.",
        "potentialRisks": ["Berpotensi mengiritasi pada kulit sensitif", "Meningkatkan sensitivitas terhadap sinar matahari"],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Alpha Hydroxy Acids (Glycolic Acid & Lactic Acid)",
    },
    "LACTIC ACID": {
        "displayName": "Lactic Acid",
        "category": "Eksfolian (AHA) / Humektan",
        "documentedBenefits": [
            "Berfungsi sebagai humektan, skin-conditioning agent, dan eksfolian ringan (AHA) serta pengatur pH.",
        ],
        "skinCompatibility": "Umumnya lebih lembut dibanding Glycolic Acid; tetap perlu perhatian pada kulit sensitif.",
        "skinTypes": ["dry", "combination", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Lactic Acid aman untuk produk konsumen pada konsentrasi <=10% dengan pH >=3.5 bila disertai perlindungan/anjuran tabir surya.",
        "potentialRisks": ["Sensasi perih ringan pada kulit sensitif", "Sensitivitas matahari pada konsentrasi eksfoliasi"],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Alpha Hydroxy Acids (Glycolic Acid & Lactic Acid)",
    },
    "ALLANTOIN": {
        "displayName": "Allantoin",
        "category": "Soothing / Skin Conditioning",
        "documentedBenefits": [
            "Berfungsi sebagai skin-conditioning dan soothing agent yang membantu menenangkan serta melindungi kulit.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit, termasuk kulit sensitif.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "CIR Expert Panel menyimpulkan Allantoin aman digunakan dalam praktik dan konsentrasi kosmetik saat ini (dilaporkan hingga 2%).",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng) & Cosmetic Ingredient Review (CIR)",
        "sourceUrl": CIR_URL,
        "evidenceRef": "CIR Safety Assessment of Allantoin and Related Complexes",
    },
    "AQUA": {
        "displayName": "Aqua (Water)",
        "category": "Pelarut",
        "documentedBenefits": [
            "Berfungsi sebagai pelarut utama (solvent) untuk melarutkan dan mendistribusikan bahan aktif dalam formulasi kosmetik.",
        ],
        "skinCompatibility": "Umumnya cocok untuk semua jenis kulit.",
        "skinTypes": ["oily", "dry", "combination", "sensitive", "normal"],
        "safetyInformation": "Pelarut standar kosmetik yang terdaftar di CosIng.",
        "potentialRisks": [],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Ref No: 31797 (AQUA)",
    },
    "ALCOHOL DENAT.": {
        "displayName": "Alcohol Denat.",
        "category": "Pelarut / Astringent",
        "documentedBenefits": None,
        "skinCompatibility": "Kurang ideal untuk kulit kering atau sensitif; dapat terasa mengeringkan.",
        "skinTypes": ["oily"],
        "safetyInformation": "Terdaftar di CosIng dengan fungsi antifoaming, astringent, masking, dan solvent. Pada kulit kering atau sensitif, alkohol terdenaturasi dapat mengganggu kelembapan permukaan kulit.",
        "potentialRisks": ["Berpotensi mengiritasi", "Kulit kering"],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Ref No: 31336 (ALCOHOL DENAT.)",
    },
    "PARFUM": {
        "displayName": "Parfum (Fragrance)",
        "category": "Pewangi",
        "documentedBenefits": None,
        "skinCompatibility": "Berpotensi memicu iritasi atau sensitisasi kontak pada kulit sensitif.",
        "skinTypes": ["normal"],
        "safetyInformation": "Istilah INCI untuk campuran pewangi. Campuran pewangi sering menjadi pemicu alergi/sensitivitas kontak pada sebagian pengguna.",
        "potentialRisks": ["Potensi alergen", "Berpotensi mengiritasi"],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Inventory (PARFUM); Regulation (EC) No 1223/2009",
    },
    "SODIUM LAURYL SULFATE": {
        "displayName": "Sodium Lauryl Sulfate",
        "category": "Surfaktan / Pembersih",
        "documentedBenefits": None,
        "skinCompatibility": "Dapat terasa terlalu keras untuk kulit kering atau sensitif.",
        "skinTypes": ["oily"],
        "safetyInformation": "Surfaktan anionik kuat (cleansing, emulsifying, foaming). Dapat mengikis lipid alami kulit bila digunakan pada produk leave-on atau pada kulit sensitif/kering.",
        "potentialRisks": ["Berpotensi mengiritasi", "Kulit kering"],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Inventory (SODIUM LAURYL SULFATE)",
    },
    "PARAFFINUM LIQUIDUM": {
        "displayName": "Paraffinum Liquidum (Mineral Oil)",
        "category": "Emolien / Pelindung Kulit",
        "documentedBenefits": [
            "Berfungsi sebagai emolien dan pelindung kulit (skin protecting) yang membantu mengurangi penguapan air dari permukaan kulit.",
        ],
        "skinCompatibility": "Lebih cocok untuk kulit kering; dapat terasa berat bagi sebagian kulit berminyak.",
        "skinTypes": ["dry", "sensitive", "normal"],
        "safetyInformation": "Terdaftar di CosIng dengan fungsi antistatic, emollient, skin protecting, solvent.",
        "potentialRisks": ["Dapat terasa berat pada kulit berminyak"],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Inventory (PARAFFINUM LIQUIDUM)",
    },
    "ISOPROPYL MYRISTATE": {
        "displayName": "Isopropyl Myristate",
        "category": "Emolien",
        "documentedBenefits": [
            "Berfungsi sebagai emolien dan skin-conditioning agent untuk memberikan tekstur halus pada kulit.",
        ],
        "skinCompatibility": "Kurang ideal untuk kulit berminyak atau rentan berjerawat (potensi komedogenik).",
        "skinTypes": ["dry", "normal"],
        "safetyInformation": "Terdaftar di CosIng dengan fungsi binding, emollient, masking, perfuming, skin conditioning, solvent.",
        "potentialRisks": ["Potensi komedogenik pada kulit berminyak"],
        "sourceOrg": "European Commission (CosIng)",
        "sourceUrl": COSING_URL,
        "evidenceRef": "CosIng Inventory (ISOPROPYL MYRISTATE)",
    },
}


def load_annex_map(filename: str, ref_col: str) -> Dict[str, Dict[str, str]]:
    path = os.path.join(COSING_DIR, filename)
    mapping: Dict[str, Dict[str, str]] = {}
    with open(path, encoding="utf-8", errors="replace") as f:
        reader = csv.DictReader(f)
        for row in reader:
            ref = (row.get(ref_col) or "").strip()
            if ref:
                mapping[ref] = row
    return mapping


def clean_str(val: Optional[str]) -> Optional[str]:
    if not val:
        return None
    s = re.sub(r"\s+", " ", val).strip()
    if not s or s in {"-", "-,-", "n/a"}:
        return None
    return s


def title_case_inci(inci: str) -> str:
    # Keep short acronyms or clean title case
    words = inci.split()
    out = []
    for w in words:
        if w in {"NP", "AP", "EOP", "PCA", "EDTA", "BHT", "PEG-100", "PEG-40"}:
            out.append(w)
        elif w.startswith("PEG-"):
            out.append(w)
        else:
            out.append(w.capitalize())
    return " ".join(out)


def format_restriction(
    restriction_raw: str,
    annex_ii: Dict[str, Dict[str, str]],
    annex_iii: Dict[str, Dict[str, str]],
    annex_iv: Dict[str, Dict[str, str]],
    annex_v: Dict[str, Dict[str, str]],
    annex_vi: Dict[str, Dict[str, str]],
) -> tuple[Optional[str], List[str]]:
    if not restriction_raw:
        return None, []

    tokens = [t.strip() for t in re.split(r"[\s,;]+", restriction_raw) if t.strip()]
    parts: List[str] = []
    sccs_list: List[str] = []

    annex_lookup = {
        "II": ("Annex II (Zat Dilarang)", annex_ii),
        "III": ("Annex III (Zat Dibatasi)", annex_iii),
        "IV": ("Annex IV (Pewarna)", annex_iv),
        "V": ("Annex V (Pengawet)", annex_v),
        "VI": ("Annex VI (Filter UV)", annex_vi),
    }

    for tok in tokens:
        if "/" not in tok:
            parts.append(tok)
            continue
        annex_code, ref_no = tok.split("/", 1)
        annex_code = annex_code.strip().upper()
        ref_no = ref_no.strip()
        if annex_code not in annex_lookup:
            parts.append(tok)
            continue
        label, table = annex_lookup[annex_code]
        row = table.get(ref_no)
        if not row:
            parts.append(f"{label} Ref {ref_no}")
            continue

        if annex_code == "II":
            sccs = clean_str(row.get("SCCS opinions"))
            if sccs:
                sccs_list.append(sccs)
            parts.append(f"{label} Ref {ref_no}: Dilarang dalam produk kosmetik (Regulation (EC) No 1223/2009).")
        else:
            max_conc = clean_str(row.get("Maximum concentration in ready for use preparation"))
            prod_type = clean_str(row.get("Product Type, body parts"))
            cond = clean_str(row.get("Wording of conditions of use and warnings"))
            other = clean_str(row.get("Other"))
            sccs = clean_str(row.get("SCCS opinions"))
            if sccs:
                sccs_list.append(sccs)

            detail = [f"{label} Ref {ref_no}"]
            if prod_type:
                detail.append(f"Jenis produk: {prod_type}")
            if max_conc:
                detail.append(f"Konsentrasi maks: {max_conc}")
            if other:
                detail.append(f"Ketentuan lain: {other}")
            if cond:
                detail.append(f"Peringatan label: {cond}")
            parts.append(" | ".join(detail))

    return (" ; ".join(parts) if parts else None), sccs_list


def main() -> None:
    annex_ii = load_annex_map("COSING_Annex.II_v2.csv", "Reference Number")
    annex_iii = load_annex_map("COSING_Annex.III_v2.csv", "Reference number")
    annex_iv = load_annex_map("COSING_Annex.IV_v2.csv", "Reference number")
    annex_v = load_annex_map("COSING_Annex.V_v2.csv", "Reference number")
    annex_vi = load_annex_map("COSING_Annex.VI_v2.csv", "Reference number")

    inv_path = os.path.join(COSING_DIR, "COSING_Ingredients-Fragrance.Inventory_v2.csv")
    entries: List[Dict[str, Any]] = []
    seen_inci = set()

    with open(inv_path, encoding="utf-8", errors="replace") as f:
        for _ in range(6):
            next(f)
        reader = csv.DictReader(f)
        for row in reader:
            inci_raw = clean_str(row.get("INCI name"))
            if not inci_raw:
                continue
            inci_upper = inci_raw.upper()
            restriction_raw = clean_str(row.get("Restriction")) or ""

            # Include core skincare ingredients + restricted/regulated ingredients (Annex II/III/V/VI)
            is_core = inci_upper in CORE_INCI
            has_regulatory_annex = any(
                restriction_raw.startswith(p) or f"/{''}" in restriction_raw
                for p in ("II/", "III/", "V/", "VI/")
            ) and not restriction_raw.startswith("IV/")
            if not is_core and not has_regulatory_annex:
                continue

            if inci_upper in seen_inci:
                continue
            seen_inci.add(inci_upper)

            ref_no = clean_str(row.get("COSING Ref No"))
            cas_no = clean_str(row.get("CAS No"))
            desc = clean_str(row.get("Chem/IUPAC Name / Description"))
            func_raw = clean_str(row.get("Function"))
            functions = [x.strip() for x in func_raw.split(",") if x.strip()] if func_raw else []

            usage_restrictions, sccs_refs = format_restriction(
                restriction_raw, annex_ii, annex_iii, annex_iv, annex_v, annex_vi
            )

            sci = VERIFIED_SCIENTIFIC.get(inci_upper, {})
            display_name = sci.get("displayName") or title_case_inci(inci_upper)
            category = sci.get("category") or (", ".join(functions[:2]).title() if functions else None)

            # Safety info: NEVER assume CosIng listing = safe!
            if sci.get("safetyInformation"):
                safety_info = sci["safetyInformation"]
            elif restriction_raw.startswith("II/"):
                safety_info = "Tercantum dalam Annex II Regulation (EC) No 1223/2009 (substansi yang dilarang digunakan dalam produk kosmetik di Uni Eropa)."
            elif usage_restrictions:
                safety_info = "Diatur dalam Annex Regulation (EC) No 1223/2009 dengan batasan konsentrasi dan/atau ketentuan penggunaan spesifik."
            else:
                safety_info = "Terdaftar dalam inventaris CosIng Uni Eropa; pencantuman di CosIng tidak otomatis berarti disetujui atau aman tanpa evaluasi formulasi. Evaluasi keamanan CIR/SCCS belum tersedia dalam basis data lokal."

            # Evidence reference
            ev_parts = []
            if ref_no:
                ev_parts.append(f"CosIng Ref No: {ref_no}")
            if restriction_raw:
                ev_parts.append(f"Regulation (EC) No 1223/2009 ({restriction_raw.replace(chr(10), ', ')})")
            if sccs_refs:
                ev_parts.append("SCCS: " + "; ".join(sccs_refs[:2]))
            if sci.get("evidenceRef"):
                ev_parts.append(sci["evidenceRef"])
            evidence_ref = " | ".join(ev_parts) if ev_parts else "European Commission CosIng Inventory"

            source_org = sci.get("sourceOrg") or (
                "European Commission (CosIng) & SCCS" if sccs_refs else "European Commission (CosIng)"
            )
            source_url = sci.get("sourceUrl") or COSING_URL

            potential_risks = sci.get("potentialRisks")
            if potential_risks is None:
                if restriction_raw.startswith("II/"):
                    potential_risks = ["Dilarang menurut CosIng Annex II"]
                elif usage_restrictions:
                    potential_risks = ["Dibatasi konsentrasi/penggunaannya menurut regulasi EU"]
                else:
                    potential_risks = []

            doc_benefits = sci.get("documentedBenefits")
            why_it_matters = (
                doc_benefits[0]
                if doc_benefits
                else (desc if desc else (f"Fungsi kosmetik CosIng: {', '.join(functions)}." if functions else None))
            )

            entry = {
                "name": display_name,
                "normalizedName": inci_upper.lower(),
                "inciName": inci_upper,
                "cosingRefNo": ref_no,
                "casNumber": cas_no,
                "ingredientFunction": functions,
                "ingredientDescription": desc,
                "documentedBenefits": doc_benefits,
                "skinCompatibility": sci.get("skinCompatibility"),
                "safetyInformation": safety_info,
                "usageRestrictions": usage_restrictions,
                "sourceOrganization": source_org,
                "sourceUrl": source_url,
                "evidenceReference": evidence_ref,
                # Legacy / UI compatibility fields
                "category": category,
                "potentialRisks": potential_risks,
                "skinTypes": sci.get("skinTypes", []),
                "compatibility": sci.get("skinCompatibility"),
                "whyItMatters": why_it_matters,
                "source": f"{source_org} ({evidence_ref})",
            }
            entries.append(entry)

    # Sort: core ingredients with documentedBenefits first, then alphabetical
    entries.sort(key=lambda x: (0 if x["documentedBenefits"] else 1, x["inciName"]))

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        json.dump(entries, f, ensure_ascii=False, indent=2)

    print(f"Wrote {len(entries)} ingredients to {OUT_PATH} ({os.path.getsize(OUT_PATH)} bytes)")


if __name__ == "__main__":
    main()
