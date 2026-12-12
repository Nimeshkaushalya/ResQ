"""
ResQ Injury Classifier Training & TFLite Export Script
Run in Google Colab (recommended, free T4 GPU) or local Python 3.10+.

Folder structure expected:
  dataset/
    train/
      abrasion_cut/
      bruises/
      burns/
      laceration_bleeding/
      normal/
      ... (any new injury classes)
    val/
      (same class folder names)

Outputs:
  - model.tflite (int8 dynamic-range quantized MobileNetV3Small, ~2-4 MB)
  - labels.txt   (matching assets/ml/labels.txt format)
"""

import os
import json
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers

DATASET_DIR = os.environ.get("RESQ_DATASET_DIR", "./dataset")
OUTPUT_DIR = os.environ.get("RESQ_OUTPUT_DIR", "./output")
IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS = 15


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    train_ds = tf.keras.utils.image_dataset_from_directory(
        os.path.join(DATASET_DIR, "train"),
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        label_mode="categorical",
        shuffle=True,
    )
    val_ds = tf.keras.utils.image_dataset_from_directory(
        os.path.join(DATASET_DIR, "val"),
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        label_mode="categorical",
        shuffle=False,
    )

    class_names = train_ds.class_names
    num_classes = len(class_names)
    print(f"Detected {num_classes} classes: {class_names}")

    AUTOTUNE = tf.data.AUTOTUNE
    train_ds = train_ds.prefetch(AUTOTUNE)
    val_ds = val_ds.prefetch(AUTOTUNE)

    data_augmentation = keras.Sequential(
        [
            layers.RandomFlip("horizontal"),
            layers.RandomRotation(0.15),
            layers.RandomZoom(0.1),
            layers.RandomContrast(0.1),
        ],
        name="augmentation",
    )

    # MobileNetV3Small expects [0..255] inputs when include_preprocessing=True,
    # matching OfflineAIService.preprocessImage in Flutter.
    base_model = tf.keras.applications.MobileNetV3Small(
        input_shape=(224, 224, 3),
        include_top=False,
        weights="imagenet",
        include_preprocessing=True,
    )
    base_model.trainable = False

    inputs = keras.Input(shape=(224, 224, 3))
    x = data_augmentation(inputs)
    x = base_model(x, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation="softmax")(x)
    model = keras.Model(inputs, outputs)

    model.compile(
        optimizer=keras.optimizers.Adam(learning_rate=1e-3),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )

    model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS)

    # Fine-tune top layers gently
    base_model.trainable = True
    for layer in base_model.layers[:-30]:
        layer.trainable = False

    model.compile(
        optimizer=keras.optimizers.Adam(learning_rate=1e-4),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    model.fit(train_ds, validation_data=val_ds, epochs=5)

    loss, acc = model.evaluate(val_ds)
    print(f"Validation Accuracy: {acc:.4f}, Loss: {loss:.4f}")

    # Export quantized TFLite model (keeps APK small)
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    tflite_path = os.path.join(OUTPUT_DIR, "model.tflite")
    with open(tflite_path, "wb") as f:
        f.write(tflite_model)

    labels_path = os.path.join(OUTPUT_DIR, "labels.txt")
    with open(labels_path, "w", encoding="utf-8") as f:
        for name in class_names:
            f.write(f"{name}\n")

    meta_path = os.path.join(OUTPUT_DIR, "metrics.json")
    with open(meta_path, "w", encoding="utf-8") as f:
        json.dump(
            {
                "classes": class_names,
                "val_accuracy": round(float(acc), 4),
                "val_loss": round(float(loss), 4),
                "tflite_bytes": len(tflite_model),
            },
            f,
            indent=2,
        )

    print(f"Saved quantized model ({len(tflite_model) / (1024*1024):.2f} MB) to {tflite_path}")


if __name__ == "__main__":
    main()
