import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv2D, MaxPooling2D, Dense, Dropout, Flatten
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.optimizers import Adam
from sklearn.utils.class_weight import compute_class_weight
import numpy as np
import pickle

# =====================================
# BASIC SETTINGS
# =====================================
IMG_SIZE = 48
BATCH_SIZE = 32
EPOCHS = 15
NUM_CLASSES = 7

TRAIN_DIR = "face_emotion_model/dataset/train"
TEST_DIR = "face_emotion_model/dataset/test"

print("🚀 Starting Baby Emotion Model Training...")

# =====================================
# DATA GENERATORS
# =====================================
train_datagen = ImageDataGenerator(
    rescale=1.0 / 255,
    rotation_range=10,
    zoom_range=0.1,
    horizontal_flip=True
)

test_datagen = ImageDataGenerator(rescale=1.0 / 255)

train_generator = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    color_mode="grayscale",
    batch_size=BATCH_SIZE,
    class_mode="categorical",
    shuffle=True
)

test_generator = test_datagen.flow_from_directory(
    TEST_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    color_mode="grayscale",
    batch_size=BATCH_SIZE,
    class_mode="categorical",
    shuffle=False
)

# =====================================
# CLASS WEIGHT (DATA IMBALANCE FIX)
# =====================================
class_weights = compute_class_weight(
    class_weight="balanced",
    classes=np.unique(train_generator.classes),
    y=train_generator.classes
)

class_weights = dict(enumerate(class_weights))
print("🔥 Computed Class Weights:", class_weights)

# =====================================
# CNN MODEL ARCHITECTURE
# =====================================
model = Sequential([
    Conv2D(32, (3, 3), activation='relu', input_shape=(IMG_SIZE, IMG_SIZE, 1)),
    MaxPooling2D(2, 2),

    Conv2D(64, (3, 3), activation='relu'),
    MaxPooling2D(2, 2),

    Conv2D(128, (3, 3), activation='relu'),
    MaxPooling2D(2, 2),

    Flatten(),

    Dense(128, activation='relu'),
    Dropout(0.5),

    Dense(NUM_CLASSES, activation='softmax')
])

# =====================================
# COMPILE MODEL
# =====================================
model.compile(
    optimizer=Adam(learning_rate=0.0001),
    loss='categorical_crossentropy',
    metrics=['accuracy']
)

model.summary()

# =====================================
# TRAIN MODEL
# =====================================
history = model.fit(
    train_generator,
    epochs=EPOCHS,
    validation_data=test_generator,
    class_weight=class_weights
)

# =====================================
# SAVE MODEL
# =====================================
model.save("baby_emotion_model.keras")

# =====================================
# SAVE LABELS
# =====================================
with open("emotion_labels.pkl", "wb") as f:
    pickle.dump(train_generator.class_indices, f)

print("\n✅ Model training complete")
print("✅ Model saved as baby_emotion_model.keras")
print("✅ Emotion labels saved as emotion_labels.pkl")
