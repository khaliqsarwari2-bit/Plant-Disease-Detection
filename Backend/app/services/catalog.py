import pandas as pd

from app.core.config import DISEASE_CSV, SUPPLEMENT_CSV


def load_catalogs():
    diseases = pd.read_csv(DISEASE_CSV, encoding="cp1252").fillna("")
    supplements = pd.read_csv(SUPPLEMENT_CSV, encoding="cp1252").fillna("")

    if len(diseases) != 39 or len(supplements) != 39:
        raise RuntimeError(
            "The original model expects 39 disease classes and 39 matching CSV rows."
        )

    return diseases, supplements
