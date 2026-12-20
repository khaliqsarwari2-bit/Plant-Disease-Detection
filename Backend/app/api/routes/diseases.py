from fastapi import APIRouter, HTTPException, Request

from app.schemas.prediction import DiseaseSummary

router = APIRouter(prefix="/diseases", tags=["Diseases"])


@router.get("", response_model=list[DiseaseSummary], summary="List supported disease classes")
def list_diseases(request: Request):
    diseases = request.app.state.diseases
    from app.models.cnn import idx_to_classes

    return [
        {
            "id": index,
            "name": str(row["disease_name"]),
            "model_class": idx_to_classes[index],
        }
        for index, row in diseases.iterrows()
    ]


@router.get("/{disease_id}", summary="Get disease information by model class ID")
def get_disease(disease_id: int, request: Request):
    diseases = request.app.state.diseases
    supplements = request.app.state.supplements

    if disease_id < 0 or disease_id >= len(diseases):
        raise HTTPException(status_code=404, detail="Disease class not found.")

    disease = diseases.iloc[disease_id]
    supplement = supplements.iloc[disease_id]

    return {
        "id": disease_id,
        "disease_name": str(disease["disease_name"]),
        "description": str(disease["description"]),
        "prevention_steps": str(disease["Possible Steps"]),
        "reference_image_url": str(disease["image_url"]) or None,
        "supplement": {
            "name": str(supplement["supplement name"]),
            "image_url": str(supplement["supplement image"]) or None,
            "buy_url": str(supplement["buy link"]) or None,
        },
        "note": "Catalog information is supplied by the original project dataset; verify treatment advice with a qualified agronomist.",
    }
