def get_baby_suggestions(baby_emotion):

    baby_emotion = baby_emotion.lower()

    if baby_emotion == "hunger":
        return [
            "Looks like baby might be hungry 🍼",
            "You can try feeding now.",
            "A gentle burp after feeding can help.",
            "If it’s been a while since last feed, this could be the reason."
        ]

    elif baby_emotion == "pain":
        return [
            "Baby seems uncomfortable right now 🩺",
            "Check diaper and clothing for any tightness.",
            "Feel the baby’s forehead for temperature.",
            "If crying continues, consider contacting a doctor."
        ]

    elif baby_emotion == "discomfort":
        return [
            "Baby might be feeling a little uneasy 👕",
            "Try adjusting clothes or changing position.",
            "Make sure the room temperature feels comfortable.",
            "A little cuddle might help."
        ]

    elif baby_emotion == "scared":
        return [
            "Baby may be feeling startled 🤗",
            "Hold baby close and speak softly.",
            "Reducing noise or bright lights can help.",
            "Your presence will make baby feel safe."
        ]

    elif baby_emotion == "tired":
        return [
            "Baby seems tired 😴",
            "Creating a calm and quiet space may help.",
            "Gentle rocking or soft music could relax baby.",
            "This might be a good time for sleep."
        ]

    elif baby_emotion == "laugh":
        return [
            "Baby looks happy 😊",
            "Enjoy the moment and continue gentle play.",
            "This is a good bonding time."
        ]

    else:
        return [
            "Keep observing baby calmly ❤️",
            "Check basic needs like feeding, diaper, or sleep.",
            "If crying increases, take action accordingly."
        ]
