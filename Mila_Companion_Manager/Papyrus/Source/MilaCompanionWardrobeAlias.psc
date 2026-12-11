Scriptname MilaCompanionWardrobeAlias extends ReferenceAlias

MilaCompanionWardrobeController Property WardrobeController Auto

Event OnLoad()
    Actor followerRef = GetActorReference()

    If WardrobeController != None && followerRef != None
        WardrobeController.ReapplyLockedItems(followerRef)
    EndIf
EndEvent
