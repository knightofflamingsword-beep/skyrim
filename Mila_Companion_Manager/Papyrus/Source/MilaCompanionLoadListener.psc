Scriptname MilaCompanionLoadListener extends ReferenceAlias

MilaCompanionManager Property CompanionManager Auto

Event OnPlayerLoadGame()
    If CompanionManager != None
        CompanionManager.HandlePlayerLoadGame()
    EndIf
EndEvent
