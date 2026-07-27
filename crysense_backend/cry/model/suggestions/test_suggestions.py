from suggestions.baby_suggestions import get_baby_suggestions

emotion = "hunger"
suggestions = get_baby_suggestions(emotion)

print("Baby Emotion:", emotion)
for s in suggestions:
    print("-", s)
