# ResQ Offline ML Training Guide

You train the injury image classifier in **Python / Google Colab (free GPU)** and export a small quantized `.tflite` model for the Flutter app.

## 1. Prepare Your Dataset
Organize labeled images into `train/` and `val/` folders (e.g., 80% train / 20% val):

```text
dataset/
  train/
    abrasion_cut/
    bruises/
    burns/
    laceration_bleeding/
    normal/
  val/
    abrasion_cut/
    bruises/
    burns/
    laceration_bleeding/
    normal/
```

## 2. Train & Export Quantized TFLite
```bash
pip install tensorflow
python train_injury_classifier.py
```

This generates inside `output/`:
- `model.tflite` (quantized `MobileNetV3Small`, ~2–4 MB)
- `labels.txt`
- `metrics.json` (validation accuracy & size)

## 3. Update the Flutter App
Copy `output/model.tflite` and `output/labels.txt` into `assets/ml/` (or host them on Firebase Storage for on-demand download via `OfflineModelManager`) and run `flutter test`.
