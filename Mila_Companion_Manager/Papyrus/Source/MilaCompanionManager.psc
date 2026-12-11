Scriptname MilaCompanionManager extends Quest

Quest Property DialogueFollowerQuest Auto
ReferenceAlias Property EssentialFollower Auto
ReferenceAlias Property ProtectedFollower Auto
ReferenceAlias Property EssentialAnimal Auto
ReferenceAlias Property ProtectedAnimal Auto
Spell Property WardrobePower Auto

Bool Property ImmortalityEnabled = True Auto

Event OnInit()
    EnsureWardrobePower()
    RefreshCompanionProtection()
    RegisterForSingleUpdate(2.0)
EndEvent

Function HandlePlayerLoadGame()
    EnsureWardrobePower()
    RefreshCompanionProtection()
    RegisterForSingleUpdate(2.0)
EndFunction

Event OnUpdate()
    RefreshCompanionProtection()
    RegisterForSingleUpdate(2.0)
EndEvent

Bool Function IsImmortalityEnabled()
    Return ImmortalityEnabled
EndFunction

Function SetImmortalityEnabled(Bool abEnabled)
    ImmortalityEnabled = abEnabled
    RefreshCompanionProtection()
EndFunction

Function EnsureWardrobePower()
    If WardrobePower == None
        Return
    EndIf

    Actor playerRef = Game.GetPlayer()
    If playerRef != None && !playerRef.HasSpell(WardrobePower)
        playerRef.AddSpell(WardrobePower, False)
    EndIf
EndFunction

Function RefreshCompanionProtection()
    If DialogueFollowerQuest == None
        Debug.Trace("[MilaCompanionManager] DialogueFollowerQuest property is not assigned.")
        Return
    EndIf

    ReferenceAlias sourceFollower = DialogueFollowerQuest.GetAliasByName("Follower") as ReferenceAlias
    ReferenceAlias sourceAnimal = DialogueFollowerQuest.GetAliasByName("Animal") as ReferenceAlias

    Actor followerRef = None
    Actor animalRef = None

    If sourceFollower != None
        followerRef = sourceFollower.GetActorReference()
    EndIf

    If sourceAnimal != None
        animalRef = sourceAnimal.GetActorReference()
    EndIf

    If ImmortalityEnabled
        SyncAlias(ProtectedFollower, None)
        SyncAlias(ProtectedAnimal, None)
        SyncAlias(EssentialFollower, followerRef)
        SyncAlias(EssentialAnimal, animalRef)
    Else
        SyncAlias(EssentialFollower, None)
        SyncAlias(EssentialAnimal, None)
        SyncAlias(ProtectedFollower, followerRef)
        SyncAlias(ProtectedAnimal, animalRef)
    EndIf
EndFunction

Function SyncAlias(ReferenceAlias targetAlias, Actor desiredActor)
    If targetAlias == None
        Debug.Trace("[MilaCompanionManager] One of the protection aliases is not assigned.")
        Return
    EndIf

    Actor assignedActor = targetAlias.GetActorReference()
    If assignedActor == desiredActor
        Return
    EndIf

    targetAlias.Clear()

    If desiredActor != None
        targetAlias.ForceRefTo(desiredActor)
    EndIf
EndFunction
