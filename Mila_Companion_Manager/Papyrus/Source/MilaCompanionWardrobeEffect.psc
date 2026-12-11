Scriptname MilaCompanionWardrobeEffect extends ActiveMagicEffect

MilaCompanionWardrobeController Property WardrobeController Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
    If akTarget == None || WardrobeController == None
        Return
    EndIf

    WardrobeController.OpenFor(akTarget)
EndEvent
