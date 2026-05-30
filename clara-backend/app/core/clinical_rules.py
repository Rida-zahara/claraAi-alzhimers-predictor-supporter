from typing import Dict, Any


# Medically established CDR/MMSE classification ranges
_STAGES = [
    {
        "stage": "Non Demented",
        "stage_key": "NonDemented",
        "cdr": 0.0,
        "mmse_min": 26,
        "mmse_max": 30,
        "interpretation": (
            "Normal cognitive function. The patient shows no evidence of cognitive "
            "impairment. CDR score of 0.0 and MMSE in the 26–30 range are consistent "
            "with healthy cognitive aging."
        ),
    },
    {
        "stage": "Very Mild Demented",
        "stage_key": "VeryMildDemented",
        "cdr": 0.5,
        "mmse_min": 21,
        "mmse_max": 25,
        "interpretation": (
            "Early memory issues but mostly independent functioning. The patient "
            "exhibits subtle memory lapses that are noticeable to close associates but "
            "does not significantly affect daily independence."
        ),
    },
    {
        "stage": "Mild Demented",
        "stage_key": "MildDemented",
        "cdr": 1.0,
        "mmse_min": 16,
        "mmse_max": 20,
        "interpretation": (
            "Noticeable cognitive decline affecting daily activities. The patient "
            "demonstrates clear memory deficits and difficulty with complex tasks, "
            "requiring some assistance with activities of daily living."
        ),
    },
    {
        "stage": "Moderate Demented",
        "stage_key": "ModerateDemented",
        "cdr": 2.0,
        "mmse_min": 10,
        "mmse_max": 15,
        "interpretation": (
            "Significant cognitive impairment requiring assistance. The patient shows "
            "severe memory loss, disorientation, and difficulty with basic self-care "
            "tasks, requiring substantial caregiver support."
        ),
    },
]

_CONFIDENCE_NOTE = (
    "This prediction is based on MMSE and CDR clinical ranges established by the "
    "Clinical Dementia Rating scale and Mini-Mental State Examination protocols. "
    "Results should be validated by qualified medical professionals before any "
    "diagnostic or treatment decisions are made."
)


def classify_cognitive_condition(cdr: float, mmse: float) -> Dict[str, Any]:
    """
    Classify the patient's cognitive condition based on CDR and MMSE scores.

    Classification rules (medically established ranges):
    - Non Demented:       CDR == 0.0, MMSE 26–30
    - Very Mild Demented: CDR == 0.5, MMSE 21–25
    - Mild Demented:      CDR == 1.0, MMSE 16–20
    - Moderate Demented:  CDR == 2.0, MMSE 10–15

    Returns structured data for clinical decision support.
    """
    stage = "Unknown"
    stage_key = "Unknown"
    interpretation = (
        "Unable to determine cognitive stage with the provided CDR/MMSE indices. "
        "The input values may fall outside established clinical classification ranges."
    )
    matched = False

    for s in _STAGES:
        if cdr == s["cdr"] and s["mmse_min"] <= mmse <= s["mmse_max"]:
            stage = s["stage"]
            stage_key = s["stage_key"]
            interpretation = s["interpretation"]
            matched = True
            break

    # Fallback: if CDR matches exactly but MMSE is out of the typical range,
    # still classify by CDR alone with a note
    if not matched:
        for s in _STAGES:
            if cdr == s["cdr"]:
                stage = s["stage"]
                stage_key = s["stage_key"]
                interpretation = (
                    f"{s['interpretation']} (Note: MMSE score of {mmse:.0f} falls "
                    f"outside the typical {s['mmse_min']}–{s['mmse_max']} range for "
                    f"this CDR level.)"
                )
                break

    return {
        "stage": stage,
        "stage_key": stage_key,
        "interpretation": interpretation,
        "cdr_score": cdr,
        "mmse_score": mmse,
        "confidence_note": _CONFIDENCE_NOTE,
    }
